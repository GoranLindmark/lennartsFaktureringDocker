LoginServer <- function(id, rv) {
  moduleServer(id, function(input, output, session) {
    
    observeEvent(input$loginBtn, {
      
      username <- input$user
      password <- input$pass
      
      # Validate credentials (your logic here)
      if (username == "goran" && password == "123") {
        rv$user <- username
        rv$activeModule <- "observations"   # optional: set default module
      } else {
        showNotification("Invalid login", type = "error")
      }
    })
  })
}
