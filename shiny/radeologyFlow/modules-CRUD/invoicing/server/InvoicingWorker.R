# ============================================================
# INVOICE WORKER
# Centralized DB operations for invoicing
# ============================================================

# ------------------------------------------------------------
# 1. PAID
# ------------------------------------------------------------
setPaid <- function(dbPtr, FakturaNr) {
   DBI::dbExecute(
      dbPtr,
      "UPDATE invoices SET Betalat = ? WHERE FakturaNr = ?",
      params = list(
         as.character(Sys.Date()),
         FakturaNr
      )
   )
}

# ------------------------------------------------------------
# 2. REMINDER 1
# ------------------------------------------------------------
setReminder1 <- function(dbPtr, FakturaNr) {
   DBI::dbExecute(
      dbPtr,
      "UPDATE invoices SET Påminnelse1 = ? WHERE FakturaNr = ?",
      params = list(
         as.character(Sys.Date()),
         FakturaNr
      )
   )
}

# ------------------------------------------------------------
# 3. REMINDER 2
# ------------------------------------------------------------
setReminder2 <- function(dbPtr, fakturaNr) {
   DBI::dbExecute(
      dbPtr,
      "UPDATE invoices SET Påminnelse2 = ? WHERE FakturaNr = ?",
      params = list(
         as.character(Sys.Date()),
         fakturaNr
      )
   )
}

# ------------------------------------------------------------
# 4. REFRESH FUNCTIONS
# ------------------------------------------------------------
refreshInvoices <- function(dbPtr) {
   DBI::dbGetQuery(dbPtr, "SELECT * FROM invoices") |>
      invoiceDataFormat()
}

refreshObservations <- function(dbPtr) {
   DBI::dbGetQuery(dbPtr, "SELECT * FROM observations")
}

# ============================================================
# BATCH INVOICING WORKERS (3‑phase pipeline)
# ============================================================

# ------------------------------------------------------------
# 5. PHASE 1 — READ (pure, deterministic)
# ------------------------------------------------------------
invoiceDataWrangling <- function(obs, inv, cust, dueDate) {
   
   
   
   invoice <-
      obs %>%
      dplyr::filter(!is.na(AnsDate) & InvoiceCreated == 0) %>%
      
      
      # Rename for SQL
      dplyr::rename(
         Veterinär = Vet,
         Djurägare = PetOwner,
         Patientnamn = Patient,
         Besvarad = AnsDate,
         Antal = NoPics,
         Pris = Price) %>%
      
      # Join clinic registry
      select(-Adress) %>% 
      dplyr::left_join(cust, by = "clinicId") %>%
      
      # Aggregate cost per observation
      dplyr::group_by(
         Adress, observationId, clinicId, email,
         Besvarad, Veterinär, Djurägare, Patientnamn, Antal, InvoiceCreated, Pris) %>%
      
      dplyr::mutate(
         Delsumma = sum(Pris, na.rm = TRUE),
         moms = Delsumma * 0.25,
         Att_Betala = Delsumma + moms) %>%
      dplyr::ungroup()
   
   # Assign invoice numbers
   new_numbers <- newInvoiceNumber(findLastInvoice(inv), nrow(invoice))
   
   invoice <- invoice %>%
      dplyr::mutate(
         FakturaNr     = new_numbers,
         FakturaDatum  = as.character(Sys.Date()),
         FörfalloDatum = as.character(dueDate),   # <-- passed from modal
         Betalat       = NA_character_,
         Klinik        = Adress,
         Påminnelse1   = NA_character_,
         Påminnelse2   = NA_character_) %>%
      dplyr::arrange(Besvarad) %>%
      tidyr::nest(Avläsningar = c(Veterinär, Djurägare, Patientnamn, Besvarad, Antal, Pris)) %>%
      dplyr::mutate( Avläsningar = purrr::map( Avläsningar,
                                               ~ dplyr::mutate(.x, Besvarad = as.character(Besvarad))
                                               )
                     )
   
   # Observations to mark invoiced
   invoicedObs <- obs %>%
      dplyr::filter(!is.na(AnsDate) & InvoiceCreated == 0) %>%
      dplyr::mutate(InvoiceCreated = 1) %>%
      dplyr::select(observationId, InvoiceCreated)
   
   list(
      invoice     = invoice,
      invoicedObs = invoicedObs
   )
}

# ------------------------------------------------------------
# 6. PHASE 2 — PROCESS (PDF generation, no DB writes)
# ------------------------------------------------------------
processBatchInvoices <- function(invoice, invoicedObs) {
   print("processBatchInvoices")
   
   purrr::pwalk(
      list(
         invoice$email,
         invoice$Adress,
         invoice$Delsumma,
         invoice$moms,
         invoice$Att_Betala,
         invoice$FakturaNr,
         invoice$FakturaDatum,
         invoice$FörfalloDatum,
         invoice$Avläsningar
      ),
      function(email, Adress, Summa, moms, Att_Betala,
               FakturaNr, FakturaDatum, FörfalloDatum, data) {
         
         rmarkdown::render(
            input = "templates/ditrivi_invoice_Prod_v0.2.Rmd",
            params = list(
               email         = email,
               Clinic        = Adress,
               Summa         = Summa,
               moms          = moms,
               Att_Betala    = Att_Betala,
               FakturaNr     = FakturaNr,
               FakturaDatum  = FakturaDatum,
               FörfalloDatum = FörfalloDatum,
               data          = data
            ),
            output_file = paste0("Faktura_", FakturaNr, ".pdf"),
            output_dir  = "Data/invoicesPdf"
         )
      }
   )
   
   # Convert nested Avläsningar to text
   invoice <- invoice %>%
      dplyr::mutate( Avläsningar = purrr::map_chr( Avläsningar,
                                                   ~ paste(capture.output(print(.x)), collapse = "\n")
                                                   )
                     )
   
   list(
      invoice     = invoice,
      invoicedObs = invoicedObs
   )
}

# ------------------------------------------------------------
# 7. PHASE 3 — WRITE (atomic DB commit)
# ------------------------------------------------------------
commitBatchInvoices <- function(dbPtr, invoice, invoicedObs) {
   print("commitBatchInvoices")
   
   # Mark observations invoiced
   stmt1 <- DBI::dbSendStatement(
      dbPtr,
      "UPDATE observations SET InvoiceCreated = ? WHERE observationId = ?"
   )
   
   DBI::dbBind(
      stmt1,
      list(
         invoicedObs$InvoiceCreated,
         invoicedObs$observationId
      )
   )
   DBI::dbClearResult(stmt1)
   
   # Insert invoices
   stmt <- DBI::dbSendStatement(
      dbPtr,
      "INSERT OR REPLACE INTO invoices (
         FakturaNr, Klinik, email, Adress, FakturaDatum, FörfalloDatum,
         Betalat, moms, Att_Betala, Avläsningar, Påminnelse1, Påminnelse2
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
   )
   
   for (i in seq_len(nrow(invoice))) {
      DBI::dbBind(
         stmt,
         list(
            invoice$FakturaNr[i],
            invoice$Klinik[i],
            invoice$email[i],
            invoice$Adress[i],
            invoice$FakturaDatum[i],
            invoice$FörfalloDatum[i],
            invoice$Betalat[i],
            invoice$moms[i],
            invoice$Att_Betala[i],
            invoice$Avläsningar[i],
            invoice$Påminnelse1[i],
            invoice$Påminnelse2[i]
         )
      )
   }
   
   DBI::dbClearResult(stmt)
   
   list(
      invoices     = refreshInvoices(dbPtr),
      observations = refreshObservations(dbPtr)
   )
}