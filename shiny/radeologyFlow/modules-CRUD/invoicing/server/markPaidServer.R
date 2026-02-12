markPaidServerxx <- function(id, invoices, dbPtr, selectedInv) {
  moduleServer(id, function(input, output, session) {
    
    observeEvent(input$markPaid, {
      inv <- selectedInv()
      if (is.null(inv)) return()
      
      markInvoicePaid(dbPtr, inv$FakturaNr)
      
      invoices(refreshInvoices(dbPtr))
    })
    
  })
}
