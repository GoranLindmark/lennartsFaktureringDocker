ClinicsModal <- list(
  
  hiddenInput = function(id, value) {
    tags$input(id = id, type = "hidden", value = value)
  },
  
  add = function(ns) {
    modalDialog(
      title = "Add Clinic",
      textInput(ns("Adress"), "Address"),
      textInput(ns("email"), "Email"),
      footer = tagList(
        modalButton("Cancel"),
        actionButton(ns("confirmAdd"), "Add")
      )
    )
  },
  
  edit = function(ns, row) {
    
    modalDialog(
      title = paste("Edit Clinic — ID:", row$clinicId),
      div(
        tags$input(
          id    = ns("clinicId"),
          name  = ns("clinicId"),  # ← this is essential
          type  = "text",
          value = as.character(row$clinicId),
          style = "display:none;" ),
        
        
        textInput(ns("Adress"), "Address", value = row$Adress),
        textInput(ns("email"), "Email", value = row$email)
      ),
      footer = tagList(
        modalButton("Cancel"),
        actionButton(ns("confirmEdit"), "Save")
      )
    )
  }
  
  
  
)
