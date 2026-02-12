batchInvoicesInvServer <- function(
      id,
      dbPtr,
      observations,
      invoices,
      clinics,
      jobRunning,
      reload
) {
   moduleServer(id, function(input, output, session) {
      ns <- session$ns
      print("batchInvoicesInvServ initialized")
      
      # 1. Open modal
      observeEvent(input$batchInv, {
         showModal(modalDialog(
            title = "Skapa nya fakturor",
            dateInput(
               ns("addDueDate"),
               "Förfallodatum",
               value = Sys.Date() + 30,
               format = "yyyy-mm-dd",
               autoclose = TRUE
            ),
            footer = tagList(
               modalButton("Avbryt"),
               actionButton(ns("renderBatchInvoiceInv"), "Skapa fakturor")
            )
         ))
      })
      
      # 2. Confirm → 3‑phase pipeline
      observeEvent(input$renderBatchInvoiceInv, {
         print("input$renderBatchInvoiceInv")
         
         if (jobRunning()) {
            removeModal()
            showNotification("Jobb körs redan", type = "error")
            return()
         }
         
         jobRunning(TRUE)
         dueDate <- input$addDueDate
         removeModal()
         
         # --- CLEANUP OLD PDF INVOICES ---------------------------------
         invoices_dir <- file.path(APP_ROOT, "Data", "invoicesPdf")
         
         if (dir.exists(invoices_dir)) {
            old_pdfs <- list.files(
               invoices_dir,
               pattern = "\\.pdf$",
               full.names = TRUE
            )
            
            if (length(old_pdfs) > 0) {
               file.remove(old_pdfs)
            }
         }
         
         # PHASE 1 — READ
         wrangled <- invoiceDataWrangling(
            obs     = observations(),
            inv     = invoices(),
            cust    = clinics(),
            dueDate = dueDate
         )
         
         # PHASE 2 — PROCESS (future)
         future({
            processBatchInvoices(
               invoice     = wrangled$invoice,
               invoicedObs = wrangled$invoicedObs
            )
         }) %...>% (function(processed) {
            
            # PHASE 3 — WRITE
            dbPtr2 <- openDB()
            
            committed <- commitBatchInvoices(
               dbPtr       = dbPtr2,
               invoice     = processed$invoice,
               invoicedObs = processed$invoicedObs
            )
            
            closeDB(dbPtr2)
            
            # Refresh parent reactives
            reload(reload() + 1)
            
            jobRunning(FALSE)
            showNotification("Alla fakturor skapade!", type = "message")
            
         }) %...!% (function(e) {
            
            jobRunning(FALSE)
            
            showNotification(
               paste("Batch-jobb misslyckades:", conditionMessage(e)),
               type = "error"
            )
         })
         
         showNotification("Batch startat: Skapar fakturor...", type = "message")
      })
   })
}