

downloadInvoicesInvServer <- function(id) {
  
  
  moduleServer(id, function(input, output, session) {
    
    output$downloadInvoices <- downloadHandler(
      
      filename = function() {
        paste0("invoices_", Sys.Date(), ".zip")
      },
      
      content = function(file) {
        invoices_dir <- "Data/invoicesPdf"
        
        # Safety checks
        if (!dir.exists(invoices_dir))
          stop("Directory does not exist: ", invoices_dir)
        
        pdfs <- list.files(invoices_dir, pattern = "\\.pdf$", full.names = FALSE)
        
        if (length(pdfs) == 0)
          stop("No PDF files found in: ", invoices_dir)
        
        # Create ZIP with invoicesPdf/ as top-level folder
        zip::zipr(
          zipfile = file,
          files   = file.path("invoicesPdf", pdfs),
          root    = "Data"
        )
      }
    )
  })
}
