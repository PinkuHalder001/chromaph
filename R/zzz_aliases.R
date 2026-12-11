# ChromapH-branded aliases -------------------------------------------------------
# The original journal_* names keep working; these are the same functions
# under the ChromapH name.

#' @rdname scale_colour_journal
#' @export
scale_colour_chromaph <- scale_colour_journal

#' @rdname scale_colour_journal
#' @export
scale_color_chromaph <- scale_colour_journal

#' @rdname scale_colour_journal
#' @export
scale_fill_chromaph <- scale_fill_journal

#' @rdname journal_palette
#' @export
chromaph_palette <- journal_palette

#' @rdname theme_journal
#' @export
theme_chromaph <- theme_journal

# Backwards-compatible aliases from the earlier pHue name.
#' @rdname scale_colour_journal
#' @export
scale_fill_phue <- scale_fill_journal

#' @rdname run_chromaph_app
#' @export
run_phue_app <- run_chromaph_app

# Column names used inside ggplot2::aes() across the package.
utils::globalVariables(c(
  "PC1", "PC2", "UMAP_1", "UMAP_2",
  "abundance", "baseMean", "chr", "cluster", "colour", "enrichment",
  "expression", "fc", "fpr", "gene", "genes", "group", "hex", "hi",
  "hr", "label", "label_colour", "lo", "log2FoldChange", "marker",
  "model", "neglog10p", "p", "padj", "palette", "pathway", "pct",
  "position", "sample", "sig", "signal", "study", "subject",
  "survival", "taxon", "time", "tpr", "value", "vision", "x", "y",
  "effect", "fill", "id", "size", "xmax", "xmin", "yend", "ymax", "ymin"
))
