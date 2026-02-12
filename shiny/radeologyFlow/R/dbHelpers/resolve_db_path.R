resolve_db_path <- function() {
  db_path <- file.path(Sys.getenv("APP_ROOT"), "Data", "invoicing.sqlite")
  
  if (!file.exists(db_path)) {
    stop(
      "Database file not found at: ", db_path,
      "\n\nExpected location:",
      "\n  <APP_ROOT>/Data/invoicing.sqlite",
      "\n\nFix by:",
      "\n  • mounting Data directory",
      "\n  • or seeding the database",
      call. = FALSE
    )
  }
  
  db_path
}