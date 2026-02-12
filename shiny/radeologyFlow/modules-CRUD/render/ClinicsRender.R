
ClinicsRenderer <- list(
  refresh = function(dbPtr) {
    DBI::dbGetQuery(
      dbPtr,
      "SELECT clinicId, Adress, email
       FROM custReg
       "
    )
  }
)
