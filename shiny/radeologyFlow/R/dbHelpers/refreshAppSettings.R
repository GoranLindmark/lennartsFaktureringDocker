refreshAppSettings <- function(dbPtr) {
  
# TODO Hur ska refresh funka? Är det en länsning ur databasen. 
# 
  message("refreshAppSettings")
  DBI::dbReadTable(dbPtr, "appSettings")
}

