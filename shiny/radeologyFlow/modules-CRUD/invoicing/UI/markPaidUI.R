markPaidUI <- function(id) {
  ns <- NS(id)
  tagList(
    actionButton(ns("markPaid"), "Paid")
  )
}
