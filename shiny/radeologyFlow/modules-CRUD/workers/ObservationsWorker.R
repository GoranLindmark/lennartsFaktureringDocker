ObservationsWorker <- list(
  
  # PRIMARY KEY
  key = "observationsId",
  
  # READ ONE ROW  ========================================================
  read = function(dbPtr, id) {
          DBI::dbGetQuery(
            dbPtr,
            "SELECT * FROM observations WHERE observationId = ?",
            params = list(id)
          )
  },
  
  # READ ALL ROWS =========================================================
  readAll = function(dbPtr) {
            DBI::dbGetQuery(
              dbPtr,
              "SELECT *
               FROM observations
               WHERE InvoiceCreated = 0
               ORDER BY observationId DESC"
            )
  },
  
  # CREATE  ===============================================================
  create = function(dbPtr, params) {
           
            settings <- DBI::dbGetQuery(dbPtr, "SELECT * FROM appSettings")
            
            params$AnsDate <- as.character(Sys.Date())
            params$InvoiceCreated <- 0
            params$Price <- noPictures2Price(params$NoPics, 
                                             settings$grundPris, 
                                             settings$brytPunkt, 
                                             settings$påslag)
            
            DBI::dbExecute(
              dbPtr,
              "INSERT INTO observations (clinicId, Vet, PetOwner, Patient, NoPics, AnsDate, InvoiceCreated, Price)
               VALUES (:clinicId, :Vet, :PetOwner, :Patient, :NoPics, :AnsDate, :InvoiceCreated, :Price)",
              params = params
            )
  },
  
  # UPDATE  ==============================================================
  update = function(dbPtr, params) {
    DBI::dbWithTransaction(dbPtr, {
      settings <- DBI::dbGetQuery(dbPtr, "SELECT * FROM appSettings")
      
      params$AnsDate        <- as.character(Sys.Date())
      params$InvoiceCreated <- 0
      params$Price          <- noPictures2Price(
        params$NoPics,
        settings$grundPris,
        settings$brytPunkt,
        settings$påslag
      )
      
      DBI::dbExecute(
        dbPtr,
        "UPDATE observations
       SET clinicId       = :clinicId,
           Vet            = :Vet,
           PetOwner       = :PetOwner,
           Patient        = :Patient,
           NoPics         = :NoPics,
           AnsDate        = :AnsDate,
           InvoiceCreated = :InvoiceCreated,
           Price          = :Price
       WHERE observationId = :observationId",
        params = params
      )
    })
  },
  
  # DELETE  ==============================================================
  delete = function(dbPtr, id) {
            DBI::dbExecute(
              dbPtr,
              "DELETE FROM observations WHERE observationId = ?",
              params = list(id)
            )
  },
  
  # BUILD ================================================================
  buildParams = function(self, input, mode = c("add", "edit")) {
#     TODO are we nissing price as we write to db
    
              mode <- match.arg(mode)
             
              base <- list(
                clinicId    = input$Clinic,
                Vet         = input$Vet,
                PetOwner    = input$PetOwner,
                Patient     = input$Patient,
                NoPics      = input$NoPics
              )
              
              if (mode == "edit") {
                # The primary key comes from CRUDServer, not the modal
                base$observationId <- input$selectedId
              }
              
              base
  },
  
# TODO  can this be deleted?
  
  # GET SELECTED ROW
  getSelectedRowXXX = function(input, data) {
                    selected <- input$table_rows_selected
                    if (length(selected) != 1) return(NULL)
                    as.list(data[selected, ])
                  }
)
