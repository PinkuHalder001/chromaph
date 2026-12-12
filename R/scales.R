#' ggplot2 colour scales using journal palettes
#'
#' Drop-in replacements for ggplot2 scales. By default every palette
#' works for discrete (group) data: qualitative palettes use their
#' colours in order and sequential/diverging palettes are sampled
#' evenly. For continuous data (heatmaps, intensity, fold-change)
#' set `discrete = FALSE` to get a gradient scale.
#'
#' @param palette Palette name, see [list_palettes()].
#' @param discrete Logical; use a discrete (group) scale? Default
#'   `TRUE` for every palette. Set `FALSE` for continuous data to get
#'   a gradient scale.
#' @param direction `1` or `-1` to reverse the palette.
#' @param named Logical; map semantic palettes (e.g. `dna_bases`,
#'   `mutation_classes`) by colour name instead of by factor order?
#'   Only use `TRUE` when your data levels match the palette names
#'   exactly (e.g. levels are `A`, `C`, `G`, `T`); otherwise ggplot2
#'   warns that no levels are shared and points get no colour.
#'   Default `FALSE` colours groups in order for any data.
#' @param ... Passed to the underlying ggplot2 scale.
#' @return A ggplot2 scale.
#' @export
#' @examples
#' library(ggplot2)
#' ggplot(mtcars, aes(factor(cyl), mpg, colour = factor(cyl))) +
#'   geom_boxplot() +
#'   scale_colour_journal("nature")
scale_colour_journal <- function(palette = "okabe_ito", discrete = NULL,
                                 direction = 1, named = FALSE, ...) {
  .journal_scale("colour", palette, discrete, direction, named, ...)
}

#' @rdname scale_colour_journal
#' @export
scale_color_journal <- scale_colour_journal

#' @rdname scale_colour_journal
#' @export
scale_fill_journal <- function(palette = "okabe_ito", discrete = NULL,
                               direction = 1, named = FALSE, ...) {
  .journal_scale("fill", palette, discrete, direction, named, ...)
}

.journal_scale <- function(aesthetic, palette, discrete, direction,
                           named = FALSE, ...) {
  p <- .journal_palettes[[palette]]
  if (is.null(p)) {
    stop("Unknown palette '", palette, "'. See list_palettes().",
         call. = FALSE)
  }
  if (is.null(discrete)) discrete <- TRUE
  if (discrete) {
    named_cols <- journal_palette(palette, direction = direction)
    if (isTRUE(named) && !is.null(names(named_cols)) &&
        all(nzchar(names(named_cols)))) {
      # Semantic palettes (dna_bases, volcano_groups, ...) can map by
      # name so A always gets the A colour -- but only when the user
      # asks, because named manual scales warn and drop colours when
      # data levels do not match the palette names.
      if (aesthetic == "colour") {
        return(ggplot2::scale_colour_manual(values = named_cols, ...))
      }
      return(ggplot2::scale_fill_manual(values = named_cols, ...))
    }
    pal <- function(n) {
      cols <- unname(journal_palette(palette, direction = direction))
      if (p$type != "qualitative") {
        # Sequential/diverging palette used for groups: sample evenly
        # across the gradient so groups are well separated.
        return(grDevices::colorRampPalette(cols)(n))
      }
      if (n <= length(cols)) {
        return(cols[seq_len(n)])
      }
      # More groups than palette colours (e.g. a 2-colour palette with
      # 3 groups): interpolate instead of erroring, so every palette
      # works in ggplot2, but warn that colours are no longer distinct
      # palette entries.
      warning("Palette '", palette, "' has only ", length(cols),
              " colours for ", n, " groups; interpolating. ",
              "Consider a palette with more colours.", call. = FALSE)
      grDevices::colorRampPalette(cols)(n)
    }
    if (utils::packageVersion("ggplot2") >= "3.5.0") {
      ggplot2::discrete_scale(aesthetic, palette = pal, ...)
    } else {
      # ggplot2 < 3.5 requires an explicit scale_name.
      ggplot2::discrete_scale(aesthetic, scale_name = "chromaph",
                              palette = pal, ...)
    }
  } else {
    cols <- journal_palette(palette, direction = direction)
    if (aesthetic == "colour") {
      ggplot2::scale_colour_gradientn(colours = cols, ...)
    } else {
      ggplot2::scale_fill_gradientn(colours = cols, ...)
    }
  }
}

#' Publication theme for journal figures
#'
#' Clean theme with Arial/Helvetica-style fonts, no chart junk, and text
#' sized for final print size. Pair with [save_journal_figure()] so fonts
#' are not rescaled.
#'
#' @param journal Journal name, e.g. `"nature"`, `"cell"`, `"science"`.
#'   Currently adjusts base font size only.
#' @param base_size Base font size in points at final size.
#' @return A ggplot2 theme.
#' @export
#' @examples
#' library(ggplot2)
#' ggplot(mtcars, aes(wt, mpg)) + geom_point() + theme_journal("nature")
theme_journal <- function(journal = "nature", base_size = 8) {
  known <- names(.journal_widths)
  if (!journal %in% known) {
    stop("Unknown journal '", journal, "'. Known: ",
         paste(known, collapse = ", "), call. = FALSE)
  }
  ggplot2::theme_classic(base_size = base_size, base_family = "sans") +
    ggplot2::theme(
      axis.line = ggplot2::element_line(linewidth = 0.4),
      axis.ticks = ggplot2::element_line(linewidth = 0.4),
      axis.text = ggplot2::element_text(colour = "black"),
      legend.title = ggplot2::element_text(face = "bold"),
      legend.key = ggplot2::element_blank(),
      strip.background = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(face = "bold"),
      plot.title = ggplot2::element_text(face = "bold", hjust = 0)
    )
}

# Journal column widths in millimetres (single, double/full).
.journal_widths <- list(
  nature  = c(single = 89,  double = 183),
  science = c(single = 55,  double = 175),
  cell    = c(single = 85,  double = 174),
  lancet  = c(single = 85,  double = 170),
  nejm    = c(single = 85,  double = 170),
  jama    = c(single = 85,  double = 170),
  bmj     = c(single = 85,  double = 170),
  pnas    = c(single = 87,  double = 178),
  plos    = c(single = 83,  double = 173),
  elife   = c(single = 85,  double = 170)
)

#' Save a figure at journal column width
#'
#' Saves at the exact print width for the target journal so font sizes in
#' the file match font sizes on the page. PDF is recommended for graphs;
#' use `dpi = 300` or higher for raster formats.
#'
#' @param plot A ggplot object.
#' @param filename Output file, e.g. `"figure1.pdf"`.
#' @param journal Journal name, see details.
#' @param width `"single"` or `"double"` column.
#' @param height_mm Figure height in millimetres.
#' @param dpi Resolution for raster formats.
#' @return The filename, invisibly.
#' @export
save_journal_figure <- function(plot, filename, journal = "nature",
                                width = c("single", "double"),
                                height_mm = 70, dpi = 300) {
  width <- match.arg(width)
  widths <- .journal_widths[[journal]]
  if (is.null(widths)) {
    stop("Unknown journal '", journal, "'. Known: ",
         paste(names(.journal_widths), collapse = ", "), call. = FALSE)
  }
  ggplot2::ggsave(filename, plot,
                  width = widths[[width]], height = height_mm,
                  units = "mm", dpi = dpi)
  invisible(filename)
}
