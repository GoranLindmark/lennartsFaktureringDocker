ClinicsUI <- function(id) {
  ns <- NS(id)
  
 
    fluidRow(
      box(
        widt = 12,
        title = span("Clinics Management", style = "font-size: 22px; font-weight: bold;"),
        br(),
        br(),
             actionButton(ns("addBtn"), "Add"),
             actionButton(ns("editBtn"), "Edit"),
             actionButton(ns("deleteBtn"), "Delete")),
    br(),
    DTOutput(ns("clinicsTable"))
  )
}