InvoicesRenderer <- list(
   
   refresh = function(dbPtr) {
      downloadDataSQL(dbPtr, "invoices")
   }
)
