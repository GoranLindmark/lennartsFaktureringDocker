ClinicsWorker <- list(
  
  buildParams = function(input, mode = c("add", "edit")) {
    mode <- match.arg(mode)
    
    base <- list(
      Adress = input$Adress,
      email  = input$email
    )
    
    if (mode == "add") {
      base$clinicId <- as.integer(Sys.time())  # crude unique ID
    }
    
    if (mode == "edit") {
      base$clinicId <- as.integer(input$clinicId)
    }
    
    base
  },
  
  validate = function(params) {
    # Add real validation logic here if needed
    TRUE
  },
  
  create = function(dbPtr, params) {
    sql <- "
      INSERT INTO custReg (clinicId, Adress, email)
      VALUES (:clinicId, :Adress, :email)
    "
    DBI::dbExecute(dbPtr, sql, params)
  },
  
  update = function(dbPtr, params) {
   
    sql <- "
      UPDATE custReg
      SET Adress = :Adress, email = :email
      WHERE clinicId = :clinicId"
    DBI::dbExecute(dbPtr, sql, params)
  },
  
  delete = function(dbPtr, id) {
    sql <- "DELETE FROM custReg WHERE clinicId = :id"
    DBI::dbExecute(dbPtr, sql, list(id = id))
  }
)
