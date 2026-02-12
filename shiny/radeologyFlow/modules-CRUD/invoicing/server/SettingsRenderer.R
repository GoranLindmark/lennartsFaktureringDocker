SettingsRenderer <- list(
   refresh = function(dbPtr) {
      settings <- downloadDataSQL(dbPtr, "appSettings")
      if (nrow(settings) != 1) stop("appSettings must have exactly one row")
      
      list(
         grundPris = settings$grundPris,
         brytPunkt = settings$brytPunkt,
         påslag    = settings$påslag,
         moms      = settings$moms
      )
   }
)
