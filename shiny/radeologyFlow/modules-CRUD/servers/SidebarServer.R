SidebarServer <- function(id, state) {
  moduleServer(id, function(input, output, session) {
    
    observeEvent(input$sidebar, {
      if (input$sidebar == "observations") state(USER_STATES$OBSERVATION)
      if (input$sidebar == "clinics")      state(USER_STATES$CLINICS)
      if (input$sidebar == "settings")     state(USER_STATES$SETTINGS)
    })
    
  })
}
