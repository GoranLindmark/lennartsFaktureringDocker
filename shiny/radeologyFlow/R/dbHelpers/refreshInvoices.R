refreshInvoices <- function(dbPtr) {
  
# TODO Hur ska refresh funka? Är det en länsning ur databasen. 
# 
 print("refreshInvoices")
  DBI::dbGetQuery(dbPtr, "SELECT * FROM invoices")
}
