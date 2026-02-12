ClinicsServer <- function(id, dbPtr, rv) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    
    reload <- reactiveVal(0)
    
    # Always returns a DATA.FRAME
    Sys.setlocale("LC_COLLATE", "sv_SE.UTF-8")
    
    clinics <- reactive({
      reload()
      df <- DBI::dbGetQuery(dbPtr, "
        SELECT clinicId, Adress, email
        FROM custReg
      ")
      
      # Case-insensitive, stable alphabetical sorting
      df <- df[order(tolower(df$Adress)), ]
      
      df
    })
    
    
    
    # UI-only: named vector for dropdowns
    clinicChoices <- reactive({
      df <- clinics()
      setNames(df$clinicId, paste0(df$Adress, " — ", df$email))
    })

    
    observe({
      rv$clinics <- clinics()   # always a data.frame
    })
    
    # If you need the choices globally:
    observe({
      rv$clinicChoices <- clinicChoices()   # safe: plain vector
    })
    
    # Render table
    # observe({
    #   cat("\n=== clinics() BEFORE DT ===\n")
    #   print(clinics())
    # })
    
    output$clinicsTable <- DT::renderDT({
      clinics()
    }, 
    selection = "single", 
    server = TRUE, 
    options = list(
      scrollY = "400px",
      ordering = FALSE,
      paging = FALSE,
      scrollCollapse = TRUE,
      autoWidth = TRUE,
      columnDefs = list(list(visible = FALSE, targets = 1)
      )
    ))
    
    # ADD  ==============================================
    observeEvent(input$addBtn, {
      showModal(ClinicsModal$add(ns))
    })
    
    observeEvent(input$confirmAdd, {
      params <- ClinicsWorker$buildParams(input, mode = "add")
      ClinicsWorker$create(dbPtr, params)
      reload(reload() + 1)
      removeModal()
    })
    
    # EDIT ==============================================
    observeEvent(input$editBtn, {
      selected <- input$clinicsTable_rows_selected
      if (length(selected) == 0) return()
      row <- clinics()[selected, ]
      showModal(ClinicsModal$edit(session$ns, row))
    })
    
    observeEvent(input$confirmEdit, {
      params <- list(
        clinicId = as.integer(input[["clinicId"]]),
        Adress   = input$Adress,
        email    = input$email
      )
      ClinicsWorker$update(dbPtr, params)
      reload(reload() + 1)
      removeModal()
    })
    
    # DELETE  ===========================================
    observeEvent(input$deleteBtn, {
      selected <- input$clinicsTable_rows_selected
      if (length(selected) == 0) return()
      id <- clinics()[selected, "clinicId"]
      ClinicsWorker$delete(dbPtr, id)
      reload(reload() + 1)
    })
  })
}
