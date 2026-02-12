buildClinicChoices <- function(clinics) {
   setNames(
      clinics$clinicId,
      paste0(clinics$Adress, " (", clinics$email, ")")
   )
}
