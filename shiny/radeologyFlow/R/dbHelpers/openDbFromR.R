#' OpenDb
#'
#' @returns mydb reference to database
#' @import DBI RSQLite

openDBFromR <- function() {
  # Use a relative path to your project data folder
  # lennartsFaktureringDocker\shiny\radeologyFlow\Data
  db_path <- file.path( "shiny/radeologyFlow/Data", "invoicing.sqlite")
  
  # Check if the file exists before connecting
  if (!file.exists(db_path)) {
    stop("Database file not found at: ", db_path)
  }
  
  # Connect to SQLite
  mydb <- DBI::dbConnect(RSQLite::SQLite(), db_path)
  
  return(mydb)
}
