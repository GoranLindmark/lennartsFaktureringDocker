server <- function(input, output, session) {
   
   dbPtr <- openDB()
   
   rv <- reactiveValues()
   rv$user         <- NA_character_
   rv$clinics      <- refreshClinics(dbPtr)
   rv$observations <- refreshObservations(dbPtr)
   rv$invoices     <- refreshInvoices(dbPtr)
   rv$appSettings  <- refreshAppSettings(dbPtr)
   
   observe({
      rv$clinicChoices <- setNames(
         rv$clinics$clinicId,
         paste0(rv$clinics$Adress, " — ", rv$clinics$email)
      )
   })
   
   LoginServer("login", rv)
   SidebarServer("sidebar", rv)
   
   ObservationsServer("observations", dbPtr, rv)
   ClinicsServer("clinics", dbPtr, rv)
   InvoicingServer("invoicing", dbPtr, rv)
   
   observeEvent(input$refreshInvoices, {
      rv$invoices <- refreshInvoices(dbPtr)
   })
   
   observeEvent(input$refreshObservations, {
      rv$observations <- refreshObservations(dbPtr)
   })
   
   output$mainUI <- renderUI({
      if (is.na(rv$user)) {
         LoginUI("login")
      } else {
         dashboardPage(
            dashboardHeader(title = "RadiologyFlow"),
            dashboardSidebar(SidebarUI("sidebar")),
            dashboardBody(
               tabItems(
                  tabItem("observations", ObservationsUI("observations")),
                  tabItem("clinics", ClinicsUI("clinics")),
                  tabItem("invoicing", InvoicingUI("invoicing"))
               )
            )
         )
      }
   })
   
   session$onSessionEnded(function() {
      closeDB(dbPtr)
   })
}