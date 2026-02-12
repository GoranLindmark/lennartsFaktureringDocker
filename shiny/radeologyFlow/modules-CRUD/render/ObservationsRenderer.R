ObservationsRenderer <- list(
  
  refresh = function(dbPtr) {
    DBI::dbGetQuery(dbPtr, "
      SELECT 
        o.observationId,
        o.clinicId,
        c.Adress,
        o.Vet,
        o.PetOwner,
        o.Patient,
        o.NoPics,
        o.AnsDate,
        o.InvoiceCreated,
        o.Price
      FROM observations o
      LEFT JOIN custReg c ON o.clinicId = c.clinicId
      WHERE o.InvoiceCreated != 1
      ORDER BY o.AnsDate
    ")
   
    
  },
  
  table = function(df) {
    datatable(
      df,
      selection = 'single',
      rownames = FALSE,
      options = list(
        DOM = 'tip',
        paging = FALSE,
        scrollX = TRUE,
        searching = FALSE,
        columnDefs = list(
          list(visible = FALSE, targets = c(0,1,8))
        )
      )
    )
  }
  
)
