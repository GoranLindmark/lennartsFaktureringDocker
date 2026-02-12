markPaidServerxx <- function(id, selectedInv, dbPtr, reload) {
   moduleServer(id, function(input, output, session) {
      
      observeEvent(input$markPaid, {
         inv <- selectedInv()
         if (is.null(inv)) return()
         
         # 1. Write to DB
         setPaid(dbPtr, inv$FakturaNr)
         
         # 2. Trigger refresh (Clinics pattern)
         reload(reload() + 1)
      })
      
   })
}
