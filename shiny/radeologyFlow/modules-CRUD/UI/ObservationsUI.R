ObservationsUI <- function(id) {
  ns <- NS(id)
  tagList(
    title = span("Observations & Pricing Management", style = "font-size: 22px; font-weight: bold;"),
    
    br(),
    br(),
    actionButton(ns("addBtn"), "Add"),
    actionButton(ns("editBtn"), "Edit"),
    actionButton(ns("deleteBtn"), "Delete"),
    actionButton(ns("editPriceBtn"), "Price"),
    br(),
    
    DTOutput(ns("obsTable")),
    
    # Red text selection (no blue highlight)
    tags$style(HTML(sprintf("
      #%s table.dataTable tbody td::selection {
        background: transparent !important;
        color: #cc0000 !important;
      }
      #%s table.dataTable tbody td::-moz-selection {
        background: transparent !important;
        color: #cc0000 !important;
      }
    ", ns("obsTable"), ns("obsTable")))),
    
    # Preserve tabs for clean copy‑paste into Word
    tags$style(HTML(sprintf("
      #%s table.dataTable tbody td,
      #%s table.dataTable tbody td * {
        white-space: pre !important;
      }
    ", ns("obsTable"), ns("obsTable")))),
        
    tags$input(
      id = ns("selectedId"),
      type = "hidden"
    )
    
    
   
  )
  
  
}



