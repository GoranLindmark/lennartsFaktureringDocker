priceInvServer <- function(id, invoices_df, dbPtr, selectedInv_df) {
   moduleServer(id, function(input, output, session) {
      
      observeEvent(input$PriceInv, {
         
         inv <- selectedInv()
         if (is.null(inv)) return()
         
         # You probably already have this worker
         updateInvoicePrice(dbPtr, inv$FakturaNr, input$newPrice)
         
         # Refresh the invoice table
         invoices_df(refreshInvoices(dbPtr))
      })
   })
}
