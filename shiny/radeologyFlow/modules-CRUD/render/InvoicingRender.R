InvoicingRender <- list(
  
  # --- Refresh (read all) ---------------------------------------------------
  refresh = function(dbPtr) {
    dbGetQuery(dbPtr, "SELECT * FROM observations")
  },
  
  # --- Create ---------------------------------------------------------------
  create = function(dbPtr, params) {
    # INSERT INTO observations ...
  },
  
  # --- Update ---------------------------------------------------------------
  update = function(dbPtr, id, params) {
    # UPDATE observations SET ...
  },
  
  # --- Delete ---------------------------------------------------------------
  delete = function(dbPtr, id) {
    # DELETE FROM observations WHERE id = ?
  },
  
  # --- Helpers (optional) ---------------------------------------------------
  validate = function(params) {
    # domain-specific validation
  },
  
  buildParams = function(input) {
    # convert UI input to params list
  }
)

# 
# Contains:
#   - table(df)
# - column formatting
# - scroll settings
# - selection mode
# This keeps UI formatting out of the server.
