ObservationsModal <- function(ns, mode = mode, row = NULL, clinicChoices = NULL, clinicAddress = NULL, clinicEmail = NULL){
  
  
  if (mode == "add") {
    modalDialog(
      title = "Add Observation",
      
      selectInput(
        ns("Clinic"),
        "Clinic",
        choices = clinicChoices
      ),
      
      textInput(ns("Vet"), "Vet", value = row$Vet),
      textInput(ns("PetOwner"), "PetOwner", value = row$PetOwner),
      textInput(ns("Patient"), "Patient", value = row$Patient),
      
      numericInput(
        ns("NoPics"),
        "NoPics",
        value = row$noPics
      ),
      
      footer = tagList(
        modalButton("Cancel"),
        actionButton(ns("confirmAdd"), "Save")
      )
    )
  }
  
  
  else if (mode == "edit") {
    modalDialog(
      title = "Edit Observation",
      
      tags$p(tags$b("Clinic: "), clinicAddress),
      textInput(ns("Vet"), "Vet", value = row$Vet),
      textInput(ns("PetOwner"), "PetOwner", value = row$PetOwner),
      textInput(ns("Patient"), "Patient", value = row$Patient),
      
      numericInput(
        ns("NoPics"),
        "NoPics",
        value = row$NoPics
      ),
      
      footer = tagList(
        modalButton("Cancel"),
        actionButton(ns("confirmEdit"), "Save")
      )
    )
  }
  
  
  
  
  else if (mode == "delete") {
    modalDialog(
      title = "Delete Observation",
      
      paste0(
        "Are you sure you want to delete observation ",
        row$obsId,
        "?"
      ),
      
      footer = tagList(
        modalButton("Cancel"),
        actionButton(ns("confirmDelete"), "Delete")
      )
    )
  }
}