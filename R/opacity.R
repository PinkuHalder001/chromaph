#' Control colour opacity (alpha) of a palette
#'
#' Returns the palette colours with an alpha (opacity) channel, as
#' 8-digit hex codes (`#RRGGBBAA`) that work in ggplot2, base R and
#' most other plotting tools. Useful for overlapping points in UMAP,
#' volcano and scatter plots.
#'
#' @param palette Palette name, see [list_palettes()].
#' @param alpha Opacity between 0 (fully transparent) and 1 (fully
#'   opaque). Either a single value recycled for all colours, or one
#'   value per colour.
#' @param n Optional number of colours, as in [journal_palette()].
#' @return Character vector of 8-digit hex colours.
#' @export
#' @examples
#' chromaph_alpha("nature", 0.6)
#' chromaph_alpha("volcano_groups", c(0.9, 0.9, 0.3))
chromaph_alpha <- function(palette = "okabe_ito", alpha = 0.8, n = NULL) {
  cols <- journal_palette(palette, n = n)
  add_alpha(cols, alpha)
}

#' Add opacity to any colours
#'
#' @param colours Character vector of hex colours.
#' @param alpha Opacity between 0 and 1; single value or one per colour.
#' @return Character vector of 8-digit hex colours (`#RRGGBBAA`).
#' @export
#' @examples
#' add_alpha(c("#0072B2", "#D55E00"), 0.5)
add_alpha <- function(colours, alpha = 0.8) {
  if (!is.numeric(alpha) || any(is.na(alpha)) ||
      any(alpha < 0) || any(alpha > 1)) {
    stop("`alpha` must be numeric value(s) between 0 and 1.",
         call. = FALSE)
  }
  if (length(alpha) != 1 && length(alpha) != length(colours)) {
    stop("`alpha` must be a single value or one value per colour.",
         call. = FALSE)
  }
  rgb <- grDevices::col2rgb(colours)
  grDevices::rgb(rgb[1, ], rgb[2, ], rgb[3, ],
                 alpha = round(alpha * 255), maxColorValue = 255)
}

#' CMYK values for a palette (for print)
#'
#' Converts palette colours from RGB to CMYK for print figures in
#' Illustrator/InDesign. Some bright RGB colours cannot be reproduced
#' exactly in CMYK and will print slightly duller; always proof.
#'
#' @param palette Palette name, see [list_palettes()].
#' @return A data frame with hex, C, M, Y, K columns (percentages).
#' @export
#' @examples
#' chromaph_cmyk("nature")
chromaph_cmyk <- function(palette = "okabe_ito") {
  cols <- journal_palette(palette)
  rgb <- grDevices::col2rgb(cols) / 255
  k <- 1 - apply(rgb, 2, max)
  denom <- ifelse(k >= 1, 1, 1 - k)
  cmy <- (1 - rgb - rep(k, each = 3)) / rep(denom, each = 3)
  cmy[, k >= 1] <- 0
  data.frame(hex = cols,
             C = round(cmy[1, ] * 100), M = round(cmy[2, ] * 100),
             Y = round(cmy[3, ] * 100), K = round(k * 100),
             row.names = NULL)
}
