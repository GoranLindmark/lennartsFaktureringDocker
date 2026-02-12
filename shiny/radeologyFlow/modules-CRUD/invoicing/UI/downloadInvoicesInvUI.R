downloadInvoicesInvUI <- function(id) {
  ns <- NS(id)
  tagList(
    downloadButton(ns("downloadInvoices"), "Ladda ner fakturor")
  )
}
