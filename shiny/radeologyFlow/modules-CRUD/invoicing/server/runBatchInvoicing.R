runBatchInvoicing <- function(dbPtr, dueDate, appSettings) {
  
  # 1. Read all required tables
  obs  <- downloadDataSQL(dbPtr, "observations")
  inv  <- downloadDataSQL(dbPtr, "invoices")
  cust <- downloadDataSQL(dbPtr, "custReg")
  
  # 2. Wrangle
  res <- invoiceDataWrangling(
    obs      = obs,
    inv      = inv,
    cust     = cust,
    dueDate  = dueDate,
    appSettings = appSettings
  )
  
  # 3. Generate PDFs + write DB
  backgroundProdInv(dbPtr, res)
  
  TRUE
}