
readXLCustReg <- function(){

  readxl::read_excel("data/Bedömda 2024-2025.xlsx",
                                   sheet = "Kundregister") %>% 
    mutate(Clinic = Klinik, Adress = Adress, email = email) %>% 
    select(-Klinik)
    
}

