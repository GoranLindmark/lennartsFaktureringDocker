saveDataSQL <- function(sqlPtr, dbstring, df){

  # dbBegin(sqlPtr)
  tryCatch({
    DBI::dbWriteTable(sqlPtr, "dbstring", df, overwrite = T)
    DBI::dbCommit(sqlPtr)
    message("Write okej")
  }, error = function(e) {
    DBI::dbRollback(sqlPtr)
    message("Write failed, rolled back: ", e$message)
  })



}
