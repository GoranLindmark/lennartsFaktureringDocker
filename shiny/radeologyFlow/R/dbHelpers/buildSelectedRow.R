buildSelectedRow <- function(df, selected) {
   # No selection
   if (is.null(selected) || length(selected) == 0) return(NULL)
   
   # Ensure df is a data frame
   if (!is.data.frame(df)) df <- as.data.frame(df)
   
   # Out-of-bounds protection
   if (selected > nrow(df)) return(NULL)
   
   # Return the selected row
   df[selected, , drop = FALSE]
}
