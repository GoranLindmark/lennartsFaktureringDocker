bootstrap_db_if_missing <- function(app_root) {
  if (!nzchar(app_root)) {
    stop("APP_ROOT is not set")
  }
  
  db_path <- file.path(app_root, "Data", "invoicing.sqlite")
  
  if (!file.exists(db_path)) {
    message("Creating database at ", db_path)
    con <- DBI::dbConnect(RSQLite::SQLite(), db_path)
    on.exit(DBI::dbDisconnect(con), add = TRUE)
    # create tables here
  }
}
