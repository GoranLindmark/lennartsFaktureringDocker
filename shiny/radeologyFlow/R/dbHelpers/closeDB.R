
closeDB <- function(mydb){
  
  DBI::dbDisconnect(mydb)
  return(NA)
}
