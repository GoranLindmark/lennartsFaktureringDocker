#' OpenDb
#'
#' @returns mydb reference to database
#' @import DBI RSQLite

openDB <- function(app_root = APP_ROOT) {
  
  if (!nzchar(app_root)) {
    stop("APP_ROOT is not set")
  }
  
  db_path <- file.path(app_root, "Data", "invoicing.sqlite")
  
  if (!file.exists(db_path)) {
    stop("Database file not found at: ", db_path)
  }
  
  DBI::dbConnect(RSQLite::SQLite(), db_path)
}
