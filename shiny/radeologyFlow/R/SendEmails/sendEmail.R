
#  TODO special care needs to be taken to handle email... crach warning

# sendEmail <- function(userEmail, message ="Test") {
#   smtp <- server(
#     host = userEmail$host,
#     port = userEmail$port,
#     username = userEmail$username,
#     password = userEmail$password
#   )
#   
#   email <- envelope() %>%
#     from("your_email@example.com") %>%
#     to("vet@example.com") %>%
#     subject("Order received for analysis") %>%
#     text("msg")
# 
# print(smtp(email))
# }
# 
