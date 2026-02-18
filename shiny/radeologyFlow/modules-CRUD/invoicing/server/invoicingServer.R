InvoicingServer <- function(id, dbPtr, rv) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    print("InvoicingServer init")
    
    
    observations <- reactive({ rv$observations })
    invoices     <- reactive({ rv$invoices })
    clinics      <- reactive({ rv$clinics })
    
    
    # ------------------------------------------------------------
    # 1. Local reactiveVal triggers
    # ------------------------------------------------------------
    reload <- reactiveVal(0)
    
    jobRunning <- reactiveVal(FALSE)
    
    
    # ------------------------------------------------------------
    # 2. Always returns a DATA.FRAME 
    # ------------------------------------------------------------
    invoices <- reactive({
      reload()   # dependency
      
      df <- DBI::dbGetQuery(dbPtr, "
        SELECT *
        FROM invoices
      ")
      
      # Stable sorting
      df <- df[order(tolower(df$FakturaNr)), ]
      
      df
    })
    
    # ------------------------------------------------------------
    # 3. Publish to rv (same as Clinics)
    # ------------------------------------------------------------
    observe({
      rv$invoices <- invoices()   # always a data.frame
    })
    
    # ------------------------------------------------------------
    # 4. UI-only: sorted table for display
    # ------------------------------------------------------------
    invoicesTable <- reactive({
      df <- invoices()
      if (is.null(df) || !is.data.frame(df) || nrow(df) == 0) {
        return(data.frame())
      }
      
      df[order(df$FakturaNr, decreasing = TRUE), ]
    })
    
    # ------------------------------------------------------------
    # 5. Render DT (filters + hidden columns)
    # ------------------------------------------------------------
    output$payDF <- DT::renderDT({
      df <- invoicesTable()
      # df$FakturaDatum <- as.Date(df$FakturaDatum, origin = "1899-12-30")
      # df$FörfalloDatum <- as.Date(df$FörfalloDatum, origin = "1899-12-30")
      # 
      if (nrow(df) == 0) return(NULL)
      
      DT::datatable(
        df,
        rownames  = FALSE,
        selection = "single",
        options   = list(
          scrollX = TRUE,
          scrollY = TRUE,
          paging  = FALSE,
          destroy = TRUE,
          columnDefs = list(
            list(visible = FALSE, targets = c(
              which(names(df) == "invoiceId")   - 1,
              which(names(df) == "moms")        - 1,
              which(names(df) == "email")       - 1,
              which(names(df) == "Avläsningar") - 1,
              which(names(df) == "Delsumma")    - 1,
              which(names(df) == "Klinik")      - 1
            ))
          )
        ),
        class = "display nowrap"
      )
    })
    
    # ------------------------------------------------------------
    # 6. Selected invoice (same pattern as Clinics edit)
    # ------------------------------------------------------------
    selectedInv <- reactive({
      idx <- input$payDF_rows_selected
      if (length(idx) == 0) return(NULL)
      
      df <- invoicesTable()
      df[idx, , drop = FALSE]
    })
    
    # ------------------------------------------------------------
    # 7. START BUTTON SERVERS
    # ------------------------------------------------------------
   
    rem1InvServerxx("Reminder1", selectedInv, dbPtr, reload)
    rem2InvServerxx("Reminder2", selectedInv, dbPtr, reload)
    markPaidServerxx("MarkPaid", selectedInv, dbPtr, reload)
    batchInvoicesInvServer("batchInv", dbPtr, observations, invoices,
                           clinics, jobRunning, reload)
    
    downloadInvoicesInvServer("downloadInv")
    
    
    
    
    
    
  })
}