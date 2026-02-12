InvoicingUI <- function(id) {
  ns <- NS(id)
  
  tabItem(
    tabName = id,
    fluidRow(
        box(
          width = 12,
          title = span("Invoicing & Payment Management", style = "font-size: 22px; font-weight: bold;"),
          br(),
          br(),

          batchInvUI(ns("batchInv")),
          downloadInvoicesInvUI(ns("downloadInv")),
          markPaidUI(ns("MarkPaid")),
          rem1InvUI(ns("Reminder1")),
          rem2InvUI(ns("Reminder2")),
          
          br(),
          
          DT::dataTableOutput(ns("payDF"))
        )
      )
    )
  
}


