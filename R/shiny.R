#' Launch the interactive palette explorer
#'
#' Opens a Shiny app to browse all palettes by collection (journal styles,
#' nature-inspired, bioinformatics, colourblind-friendly), preview them
#' with colour-vision-deficiency simulation, see example boxplots, UMAP,
#' heatmap and volcano plots, copy hex codes, and download palettes as
#' CSV or R/Python code.
#'
#' @param ... Passed to [shiny::runApp()].
#' @return Runs the app; returns invisibly when it closes.
#' @export
#' @examples
#' \dontrun{
#' run_chromaph_app()
#' }
run_chromaph_app <- function(...) {
  if (!requireNamespace("shiny", quietly = TRUE)) {
    stop("Please install the 'shiny' package first: ",
         "install.packages('shiny')", call. = FALSE)
  }
  app_dir <- system.file("shiny", "chromaph", package = "chromaph")
  if (app_dir == "") {
    stop("Shiny app not found. Is chromaph installed?", call. = FALSE)
  }
  shiny::runApp(app_dir, ...)
}

#' @rdname run_chromaph_app
#' @export
run_journalpal_app <- run_chromaph_app
