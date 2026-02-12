LoginUI <- function(id) {
  ns <- NS(id)
  tagList(
    textInput(ns("user"), "User"),
    passwordInput(ns("pass"), "Password"),
    actionButton(ns("loginBtn"), "Login")
  )
}
