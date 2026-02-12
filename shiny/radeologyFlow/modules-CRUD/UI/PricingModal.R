pricingModal <- function(ns, model) {
   modalDialog(
      title = "Update Pricing Model",
      
      numericInput(
         ns("newGrundPris"),
         "Grundpris",
         value = model$grundPris
      ),
      
      numericInput(
         ns("newBrytpunkt"),
         "Brytpunkt",
         value = model$brytPunkt
      ),
      
      numericInput(
         ns("newPåslag"),
         "Påslag",
         value = model$påslag
      ),
      
      footer = tagList(
         modalButton("Cancel"),
         actionButton(ns("confirmPricingUpdateBtn"), "Update Pricing")
      )
   )
}
