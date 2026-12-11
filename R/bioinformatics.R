#' Recommend a palette for a plot type
#'
#' @param plot_type One of `"groups"`, `"umap"`, `"heatmap"`,
#'   `"fold_change"`, `"volcano"`, `"survival"`, `"microbiome"`,
#'   `"spatial"`, `"fluorescence"`, `"continuous"`, `"nature"`.
#' @param n_groups Number of groups, if known.
#' @param colourblind Only recommend colourblind-friendly palettes.
#' @return A data frame of recommended palettes, best first.
#' @export
#' @examples
#' recommend_palette("umap", n_groups = 18)
#' recommend_palette("volcano")
recommend_palette <- function(plot_type = "groups", n_groups = NULL,
                              colourblind = TRUE) {
  suggestions <- list(
    groups = c("okabe_ito", "tol_bright", "nature", "cell", "tol_muted"),
    umap = c("scrna_clusters", "spatial_domains", "tol_muted", "okabe_ito"),
    heatmap = c("viridis", "cividis", "expression", "ocean_depths"),
    fold_change = c("blue_white_orange", "blue_white_red",
                    "purple_white_orange"),
    volcano = c("volcano_groups", "blue_orange"),
    survival = c("blue_orange", "okabe_ito", "tol_bright", "nature"),
    microbiome = c("microbiome", "rainforest", "earth_tones", "botanical",
                   "tol_muted", "okabe_ito"),
    spatial = c("spatial_domains", "scrna_clusters", "coral_reef",
                "tol_muted", "okabe_ito"),
    fluorescence = c("fluorescence", "okabe_ito"),
    continuous = c("viridis", "cividis", "magma", "ocean_depths", "aurora"),
    nature = c("coral_reef", "rainforest", "autumn_leaves", "cherry_blossom",
               "lavender_field", "peacock", "botanical", "ocean_depths",
               "tide_pool")
  )
  picks <- suggestions[[plot_type]]
  if (is.null(picks)) {
    stop("Unknown plot_type '", plot_type, "'. Choose from: ",
         paste(names(suggestions), collapse = ", "), call. = FALSE)
  }
  all <- list_palettes()
  out <- all[match(picks, all$name), , drop = FALSE]
  if (colourblind) {
    # `colourblind = TRUE` means only colourblind-friendly palettes,
    # never a non-friendly palette quietly included at the end.
    out <- out[out$colourblind_friendly, , drop = FALSE]
  }
  if (!is.null(n_groups)) {
    out$enough_colours <- out$n_colours >= n_groups |
      out$type != "qualitative"
    out <- out[order(!out$enough_colours), , drop = FALSE]
  }
  rownames(out) <- NULL
  out
}

#' Gallery of all palettes
#'
#' @param type Optional filter, see [list_palettes()].
#' @param colourblind Only colourblind-friendly palettes.
#' @return A ggplot object with one row per palette.
#' @export
#' @examples
#' palette_gallery(colourblind = TRUE)
palette_gallery <- function(type = NULL, colourblind = FALSE) {
  info <- list_palettes(type = type, colourblind = colourblind)
  df <- do.call(rbind, lapply(info$name, function(nm) {
    cols <- journal_palette(nm)
    if (.journal_palettes[[nm]]$type != "qualitative") {
      cols <- journal_palette(nm, 12)
    }
    data.frame(palette = nm, position = seq_along(cols),
               hex = unname(cols), stringsAsFactors = FALSE)
  }))
  df$palette <- factor(df$palette, levels = rev(info$name))
  ggplot2::ggplot(df, ggplot2::aes(x = position, y = palette, fill = hex)) +
    ggplot2::geom_tile(colour = "white", linewidth = 0.5) +
    ggplot2::scale_fill_identity() +
    ggplot2::labs(x = NULL, y = NULL, title = "ChromapH palettes") +
    ggplot2::theme_minimal(base_size = 9) +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
                   axis.text.x = ggplot2::element_blank())
}

#' Volcano plot with colourblind-safe up/down colours
#'
#' @param data Data frame of differential-expression results.
#' @param log2fc Column name with log2 fold-changes.
#' @param pvalue Column name with p-values (raw or adjusted).
#' @param fc_threshold Absolute log2FC threshold.
#' @param p_threshold P-value threshold.
#' @param label Column name with gene labels, or `NULL`. Top genes by
#'   significance are labelled with plain text.
#' @param n_label Number of genes to label.
#' @return A ggplot object.
#' @export
plot_volcano <- function(data, log2fc = "log2FoldChange", pvalue = "padj",
                         fc_threshold = 1, p_threshold = 0.05,
                         label = NULL, n_label = 10) {
  missing_cols <- setdiff(c(log2fc, pvalue, label), names(data))
  if (length(missing_cols)) {
    stop("Column(s) not in `data`: ", paste(missing_cols, collapse = ", "),
         call. = FALSE)
  }
  if (fc_threshold < 0 || p_threshold <= 0 || p_threshold > 1) {
    stop("`fc_threshold` must be >= 0 and `p_threshold` in (0, 1].",
         call. = FALSE)
  }
  keep <- stats::complete.cases(data[, c(log2fc, pvalue), drop = FALSE])
  if (any(!keep)) {
    warning(sum(!keep), " row(s) dropped: missing fold-change or p-value ",
            "(common for filtered DESeq2 results).", call. = FALSE)
    data <- data[keep, , drop = FALSE]
  }
  if (any(data[[pvalue]] < 0 | data[[pvalue]] > 1)) {
    stop("P-values must be between 0 and 1.", call. = FALSE)
  }
  df <- data.frame(
    fc = data[[log2fc]],
    neglog10p = -log10(pmax(data[[pvalue]], 1e-300)),
    stringsAsFactors = FALSE
  )
  df$group <- ifelse(data[[pvalue]] < p_threshold & df$fc > fc_threshold,
                     "Up",
                     ifelse(data[[pvalue]] < p_threshold &
                              df$fc < -fc_threshold, "Down", "NS"))
  df$group <- factor(df$group, levels = c("Up", "Down", "NS"))
  p <- ggplot2::ggplot(df, ggplot2::aes(x = fc, y = neglog10p,
                                        colour = group)) +
    ggplot2::geom_point(size = 1.2, alpha = 0.8) +
    ggplot2::geom_vline(xintercept = c(-fc_threshold, fc_threshold),
                        linetype = "dashed", colour = "grey50") +
    ggplot2::geom_hline(yintercept = -log10(p_threshold),
                        linetype = "dashed", colour = "grey50") +
    ggplot2::scale_colour_manual(
      values = journal_palette("volcano_groups")) +
    ggplot2::labs(x = expression(log[2]~"fold change"),
                  y = expression(-log[10]~"p-value"), colour = NULL) +
    theme_journal()
  if (!is.null(label) && n_label > 0) {
    df$label <- data[[label]]
    sig <- df[df$group != "NS", , drop = FALSE]
    top <- utils::head(sig[order(-sig$neglog10p), ], n_label)
    p <- p + ggplot2::geom_text(data = top,
                                ggplot2::aes(label = label),
                                size = 2.5, vjust = -0.6,
                                show.legend = FALSE)
  }
  p
}

#' PCA / UMAP / t-SNE embedding plot
#'
#' @param data Data frame with embedding coordinates.
#' @param x,y Column names for the two dimensions.
#' @param group Column name for cluster/group colouring, or `NULL`.
#' @param palette Palette name; defaults to the 32-colour single-cell set.
#' @param point_size Point size.
#' @return A ggplot object.
#' @export
plot_embedding <- function(data, x = "UMAP_1", y = "UMAP_2", group = NULL,
                           palette = "scrna_clusters", point_size = 0.6) {
  df <- data.frame(x = data[[x]], y = data[[y]], stringsAsFactors = FALSE)
  if (!is.null(group)) df$group <- factor(data[[group]])
  p <- ggplot2::ggplot(df, ggplot2::aes(x = x, y = y))
  if (!is.null(group)) {
    p <- p + ggplot2::geom_point(ggplot2::aes(colour = group),
                                 size = point_size, alpha = 0.85) +
      scale_colour_journal(palette) +
      ggplot2::guides(colour = ggplot2::guide_legend(
        override.aes = list(size = 2.5)))
  } else {
    p <- p + ggplot2::geom_point(size = point_size, alpha = 0.85,
                                 colour = "#0072B2")
  }
  p + ggplot2::labs(x = x, y = y, colour = group) + theme_journal() +
    ggplot2::theme(axis.text = ggplot2::element_blank(),
                   axis.ticks = ggplot2::element_blank())
}

#' Heatmap colours for ComplexHeatmap / pheatmap
#'
#' Returns interpolated colours ready for `pheatmap::pheatmap(color = ...)`
#' or, with `breaks`, for `circlize::colorRamp2()`.
#'
#' @param palette Palette name.
#' @param n Number of colours.
#' @param breaks Optional numeric breaks; returns a list with `breaks`
#'   and `colours` for `circlize::colorRamp2(breaks, colours)`.
#' @return Character vector of hex colours, or a list if `breaks` given.
#' @export
#' @examples
#' heatmap_colours("expression", 100)
#' heatmap_colours("blue_white_orange", breaks = c(-2, 0, 2))
heatmap_colours <- function(palette = "expression", n = 100, breaks = NULL) {
  if (!is.null(breaks)) {
    return(list(breaks = breaks,
                colours = journal_palette(palette, length(breaks))))
  }
  journal_palette(palette, n)
}

#' Export a palette for other tools
#'
#' @param name Palette name.
#' @param format `"hex"`, `"python"` (matplotlib list), `"css"`
#'   (custom properties) or `"r"` (R vector code).
#' @return A character string, printed and returned invisibly.
#' @export
#' @examples
#' export_palette("nature", "python")
export_palette <- function(name = "okabe_ito",
                           format = c("hex", "python", "css", "r")) {
  format <- match.arg(format)
  cols <- unname(journal_palette(name))
  out <- switch(format,
    hex = paste(cols, collapse = "\n"),
    python = paste0(name, " = [",
                    paste(sprintf("'%s'", cols), collapse = ", "), "]"),
    css = paste(sprintf("--%s-%d: %s;", name, seq_along(cols), cols),
                collapse = "\n"),
    r = paste0(name, " <- c(",
               paste(sprintf('"%s"', cols), collapse = ", "), ")")
  )
  cat(out, "\n")
  invisible(out)
}
