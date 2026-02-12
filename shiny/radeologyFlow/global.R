## ----- App Root -----------------------
# Determine APP_ROOT robustly
library(rprojroot)

APP_ROOT <- tryCatch(
  rprojroot::find_root(rprojroot::has_file(".Rproj")),
  error = function(e) normalizePath(".", winslash = "/", mustWork = FALSE)
)



## ----- Bootstrap DB -------------------

source(file.path(APP_ROOT, "R/dbHelpers/bootstrap_db_if_missing.R"))
source(file.path(APP_ROOT, "R/dbHelpers/openDb.R"))

bootstrap_db_if_missing(APP_ROOT)

print("bootstrap")

## ----- Safety checks ------------------
stopifnot(basename(getwd()) == "radeologyFlow")

## ----- Invoice directory --------------
invoice_dir <- file.path("Data", "invoices")
dir.create(invoice_dir, recursive = TRUE, showWarnings = FALSE)
stopifnot(dir.exists(invoice_dir), file.access(invoice_dir, 2) == 0)

## ----- TinyTeX ------------------------
Sys.setenv(PATH = paste(Sys.getenv("HOME"), ".TinyTeX/bin/x86_64-linux", Sys.getenv("PATH"), sep=":"))
if (!tinytex::is_tinytex()) tinytex::install_tinytex(force = TRUE)

## ----- Libraries -----------------------
library(shiny)
library(shinydashboard)
library(DT)
library(DBI)
library(RSQLite)
library(dplyr)
library(purrr)
library(lubridate)
library(stringr)
library(shinyjs)
library(promises)
library(future)
plan(multisession)





## ----- Source modules ------------------
source_files <- function(path) {
  files <- list.files(path, pattern="\\.R$", full.names=TRUE, recursive=TRUE)
  invisible(lapply(files, source))
}
source_files <- function(path) {
  files <- list.files(path, pattern = "\\.R$", full.names = TRUE, recursive = TRUE)
  for (f in files) {
    message("SOURCING: ", f)
    tryCatch(
      source(f),
      error = function(e) {
        message("ERROR IN FILE: ", f)
        message("→ ", conditionMessage(e))
      }
    )
  }
}
source_files(file.path( "shiny/radeologyFlow/modules-CRUD/invoicing"))

source_files(file.path(APP_ROOT, "modules-CRUD/UI"))
source_files(file.path(APP_ROOT, "modules-CRUD/invoicing"))
source_files(file.path(APP_ROOT, "modules-CRUD/servers"))
source_files(file.path(APP_ROOT, "modules-CRUD/workers"))
source_files(file.path(APP_ROOT, "modules-CRUD/render"))
source_files(file.path(APP_ROOT, "R/dbHelpers"))
source_files(file.path(APP_ROOT, "R/createInvoices"))

# source_files(file.path(APP_ROOT, "shiny/radeologyFlow/modules-CRUD/UI"))
# source_files(file.path(APP_ROOT, "shiny/radeologyFlow/modules-CRUD/servers"))
# source_files(file.path(APP_ROOT, "shiny/radeologyFlow/modules-CRUD/workers"))
# source_files(file.path(APP_ROOT, "shiny/radeologyFlow/modules-CRUD/render"))
# source_files(file.path(APP_ROOT, "shiny/radeologyFlow/R/dbHelpers"))

