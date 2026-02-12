PricingRenderer <- list(
   refresh = function(dbPtr) {
      df <- EditPriceWorker$read(dbPtr)
      df
   }
)
