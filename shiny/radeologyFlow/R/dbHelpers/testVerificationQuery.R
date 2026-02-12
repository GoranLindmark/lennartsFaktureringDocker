testVerificationQuery <- function(){

  dbPtr <- openDB()
  
  DBI::dbGetQuery(
    dbPtr,
    "SELECT observationId,
          clinicId,
          Vet,
          PetOwner,
          Patient,
          NoPics,
          AnsDate,
          InvoiceCreated
   FROM observations
   ORDER BY observationId DESC
   LIMIT 10"
  )
}
