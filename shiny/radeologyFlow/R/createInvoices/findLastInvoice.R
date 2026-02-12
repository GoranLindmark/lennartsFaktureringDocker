findLastInvoice <- function(df){
  # find last date and all invoices for that date. 
  # Find the highest number. 
  # 
 
  
  
  res <- 
    df %>% 
    dplyr::mutate(year = str_sub(FakturaNr, start = 1, end = 2),
           seqNr = str_sub(FakturaNr, start= 4, end = 6)) %>% 
    dplyr::filter(year == max(year) ) %>% 
    dplyr::filter(seqNr == max(seqNr) )
    
  
  
  paste(res$year, res$seqNr, sep = "-")
}
