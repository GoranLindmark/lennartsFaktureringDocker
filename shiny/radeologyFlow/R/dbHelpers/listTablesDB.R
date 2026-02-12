
listTablesDB <- function(mydb){
  
  DBI::dbListTables(mydb)
}

