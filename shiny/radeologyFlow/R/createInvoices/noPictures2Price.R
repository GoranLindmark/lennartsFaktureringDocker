#' noPictures2Price
#'
#' @param noPics number of pictures
#'
#' @returns price price for service

noPictures2Price <- function(noPics, tariff = 600, brytPunkt = 6, påslag = 200){
    
    ifelse(noPics <= brytPunkt, tariff, tariff + påslag)
   
}
