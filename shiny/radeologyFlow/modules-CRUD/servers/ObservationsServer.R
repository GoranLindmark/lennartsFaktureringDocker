ObservationsServer <- function(id, dbPtr, rv) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    print("ObservationsServer init")
    
    # ======================================================================
    # 1. MODULE-LOCAL STATE
    # ======================================================================
    selectedId <- reactiveVal(NULL)
    
    # ======================================================================
    # 2. REFRESH LOGIC
    # ======================================================================
    refreshObservations <- function() {
      rv$observations <- ObservationsRenderer$refresh(dbPtr)
     
    }
    
    # ======================================================================
    # 3. INITIAL LOAD
    # ======================================================================
    refreshObservations()
    
    # ======================================================================
    # 4. REACT TO GLOBAL STATE
    # ======================================================================
    observeEvent(rv$clinics, {
      refreshObservations()
    })
    
    observeEvent(rv$pricing, {
      EditPriceWorker$reCalculate(dbPtr)
      refreshObservations()
    })
    
    # ======================================================================
    # 5. PRICING WORKFLOW
    # ======================================================================
    observeEvent(input$editPriceBtn, {
      model <- EditPriceWorker$read(dbPtr)
      showModal(pricingModal(ns, model))
    })
    
    observeEvent(input$confirmPricingUpdateBtn, {
      params <- EditPriceWorker$buildParams(input)
      
      EditPriceWorker$updateModel(dbPtr, params)
      EditPriceWorker$reCalculate(dbPtr)
      
      rv$pricing <- EditPriceWorker$read(dbPtr)
      refreshObservations()
      
      removeModal()
    })
    
    # ======================================================================
    # 6. INLINE CRUD LOGIC
    # ======================================================================
    
    # Row selection
    observeEvent(input$obsTable_rows_selected, {
      idx <- input$obsTable_rows_selected
      
      if (length(idx) == 1 && nrow(rv$observations) >= idx) {
        print("===== rv$observations$observationId ==== ")
        print(rv$observations$observationId)
        
        selectedId(rv$observations$observationId[idx])
        
      } else {
        selectedId(NULL)
      }
    })
    
    # ADD
    observeEvent(input$addBtn, {
     
      showModal(
        ObservationsModal(
          ns,
          mode          = "add",
          clinicChoices = rv$clinicChoices
        )
      )
    })
    
    observeEvent(input$confirmAdd, {
      print("input$confirmAdd")
      params <- ObservationsWorker$buildParams(
        input = list(
          Clinic   = input$Clinic,
          Vet      = input$Vet,
          PetOwner = input$PetOwner,
          Patient  = input$Patient,
          NoPics   = input$NoPics
        ),
        mode = "add"
      )
      
      ObservationsWorker$create(dbPtr, params)
      refreshObservations()
     
      removeModal()
    })
    
    # EDIT  --------------------------------------------------------
    observeEvent(input$editBtn, {
      id <- selectedId()
      if (is.null(id)) return()
      
      row <- ObservationsWorker$read(dbPtr, id)
      
      clinicLabel <- names(rv$clinicChoices)[rv$clinicChoices == row$clinicId]
      
      
      if (length(clinicLabel) == 0) {
        clinicAddress <- "(unknown address)"
        clinicEmail   <- "(unknown email)"
      } else {
        parts <- strsplit(clinicLabel, " — ")[[1]]
        clinicAddress <- parts[1]
        clinicEmail   <- if (length(parts) >= 2) parts[2] else "(unknown email)"
      }
      
      showModal(
        ObservationsModal(
          ns,
          mode          = "edit",
          row           = row,
          clinicAddress = clinicAddress,
          clinicEmail   = clinicEmail
        )
      )
    })
    
    observeEvent(input$confirmEdit, {
      id <- selectedId()
      if (is.null(id)) return()
      
      row <- ObservationsWorker$read(dbPtr, id)
      
      params <- list(
        observationId  = id,
        clinicId       = row$clinicId,
        Vet            = input$Vet,
        PetOwner       = input$PetOwner,
        Patient        = input$Patient,
        NoPics         = input$NoPics
      )
      
      
      
      ObservationsWorker$update(dbPtr, params)
      refreshObservations()
      removeModal()
    })
    
    # DELETE
    observeEvent(input$deleteBtn, {
      id <- selectedId()
      if (is.null(id)) return()
      
      ObservationsWorker$delete(dbPtr, id)
      refreshObservations()
    })
    
    # ======================================================================
    # 7. OUTPUT RENDERING
    # ======================================================================
    output$obsTable <- renderDT({
      ObservationsRenderer$table(rv$observations)
    })
  })
}