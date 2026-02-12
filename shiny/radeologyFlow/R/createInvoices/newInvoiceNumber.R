newInvoiceNumber <- function(invNr, antal) {
  
#   antal = antal nummer som ska genereras
#   
  tuple <- as.numeric(str_split_fixed(invNr, "-", 2))
  res <- rep("", antal)
  
  for (i in 1:antal) {
    if ( year(today(tzone = "Europe/Stockholm")) %% 100 == tuple[1] ) {
      tuple[[2]] <- tuple[2] + 1
      
    } else {
      tuple[[2]] <- 1
      tuple[[1]] <- tuple[1] + 1
    }
    numberChars <- nchar(as.character(tuple[2]))
    
    res[i] <- paste(as.character(tuple[1]), sprintf( "%03d", tuple[2]), sep = "-")
  }
  res
}
