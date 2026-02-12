downloadInvoicesInvServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    
    output$downloadInvoices <- downloadHandler(
      filename = function() {
        paste0("invoices_", Sys.Date(), ".zip")
      },
      
      content = function(file) {
        
        # Absolute path to invoices directory
        invoices_dir <- file.path(APP_ROOT, "Data", "invoicesPdf")
        
        if (!dir.exists(invoices_dir))
          stop("Directory does not exist: ", invoices_dir)
        
        # Absolute paths to PDFs
        pdfs <- list.files(
          invoices_dir,
          pattern = "\\.pdf$",
          full.names = TRUE
        )
        
        if (length(pdfs) == 0)
          stop("No PDF files found in: ", invoices_dir)
        
        # Relative paths inside the ZIP
        rel_paths <- file.path("invoicesPdf", basename(pdfs))
        
        # Create ZIP
        zip::zipr(
          zipfile = file,
          files   = setNames(pdfs, rel_paths),
          root    = file.path(APP_ROOT, "Data")
        )
      }
    )
  })
}
