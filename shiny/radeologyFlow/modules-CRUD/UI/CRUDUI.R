CRUDUI <- function(id) {
   ns <- NS(id)
   tagList(
      actionButton(ns("addBtn"), "Add"),
      actionButton(ns("editBtn"), "Edit"),
      actionButton(ns("deleteBtn"), "Delete"),
      
   )
}
