SidebarUI <- function(id) {
  ns <- NS(id)
  sidebarMenu(
    id = ns("sidebar"),
    menuItem("Observations", tabName = "observations", icon = icon("eye")),
    menuItem("Invoicing", tabName = "invoicing", icon = icon("file-invoice")),
    menuItem("Clinics",       tabName = "clinics",      icon = icon("hospital"))
   
  )
}
