refreshClinics <- function(dbPtr) {
  
# TODO Hur ska refresh funka? Är det en länsning ur databasen. 
# 
  message("refreshClinics")
  DBI::dbGetQuery(dbPtr, "SELECT clinicId, Adress, email FROM custReg")
}
