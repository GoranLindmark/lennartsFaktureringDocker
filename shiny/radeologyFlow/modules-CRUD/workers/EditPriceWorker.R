EditPriceWorker <- list(
  
  # --- Read current pricing model (single-row table) -------------------------
  read = function(dbPtr) {
    sql <- "
      SELECT * 
      FROM appSettings 
      LIMIT 1
    "
    dbGetQuery(dbPtr, sql)
  },
  
  # --- Update pricing model --------------------------------------------------
  updateModel = function(dbPtr, params) {
    sql <- "
      UPDATE appSettings
      SET 
        grundPris = :grundPris,
        brytPunkt = :brytPunkt,
        påslag    = :påslag
    "
    dbExecute(dbPtr, sql, params)
  },
  
  # --- Recalculate all non-invoiced observations ----------------------------
  reCalculate = function(dbPtr) {
    sql <- "
      UPDATE observations
      SET Price =
        CASE
          WHEN NoPics <= (SELECT brytPunkt FROM appSettings)
            THEN (SELECT grundPris FROM appSettings)
          ELSE (SELECT grundPris FROM appSettings) + (SELECT påslag FROM appSettings)
        END
      WHERE InvoiceCreated = 0
    "
    dbExecute(dbPtr, sql)
  },
  
  # --- Build params from modal input ----------------------------------------
  buildParams = function(input) {
    list(
      grundPris = input$newGrundPris,
      brytPunkt = input$newBrytpunkt,
      påslag    = input$newPåslag
    )
  }
)

