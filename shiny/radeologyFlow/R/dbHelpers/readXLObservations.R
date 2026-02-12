# TODO Belopp bör inte vara med i resultatet. 
readXLObservations <- function(){
  
  
    readxl::read_excel(
      "data/Bedömda 2024-2025.xlsx",
      sheet = "Avläsningar",
      skip = 5
    ) %>%
     dplyr::filter(!is.na(Veterinär)) %>%
      dplyr::mutate(
        Clinic = Klinik,
        Vet = Veterinär,
        PetOwner = Djurägare,
        Patient = `Pat namn`,
        NoPics = as.numeric(Antal),
        AnsDate = as.character(as.Date(Besvarad))
      ) %>%
      dplyr::select(
        -Klinik,
        -Veterinär,
        -Djurägare,
        -'Pat namn',
        -Antal,
        -Besvarad,
        -Belopp
      )
}

