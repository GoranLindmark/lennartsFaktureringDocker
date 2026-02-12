downloadDataSQL <- function(sqlPtr, dbstring){
  DBI::dbReadTable(sqlPtr, dbstring)
}
