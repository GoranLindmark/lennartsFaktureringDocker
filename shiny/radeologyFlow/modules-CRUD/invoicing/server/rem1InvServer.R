rem1InvServerxx <- function(id, selectedInv, dbPtr, reload) {
  moduleServer(id, function(input, output, session) {
    
    observeEvent(input$reminder1, {
      inv <- selectedInv()
      if (is.null(inv)) return()
      
      # 1. Write to DB
      setReminder1(dbPtr, inv$FakturaNr)
      
      # 2. Trigger refresh (Clinics pattern)
      reload(reload() + 1)
    })
    
  })
}
