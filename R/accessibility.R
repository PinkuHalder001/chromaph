# Colour-vision-deficiency simulation matrices (Machado et al. 2009,
# severity 1.0), applied in linear RGB.
.cvd_matrices <- list(
  protanopia = matrix(c(
    0.152286, 1.052583, -0.204868,
    0.114503, 0.786281,  0.099216,
   -0.003882, -0.048116, 1.051998), nrow = 3, byrow = TRUE),
  deuteranopia = matrix(c(
    0.367322, 0.860646, -0.227968,
    0.280085, 0.672501,  0.047413,
   -0.011820, 0.042940,  0.968881), nrow = 3, byrow = TRUE),
  tritanopia = matrix(c(
    1.255528, -0.076749, -0.178779,
   -0.078411,  0.930809,  0.147602,
    0.004733,  0.691367,  0.303900), nrow = 3, byrow = TRUE)
)

#' Simulate colour-vision deficiency
#'
#' Shows how hex colours appear to readers with protanopia (no red cones),
#' deuteranopia (no green cones, most common) or tritanopia (no blue
#' cones).
#'
#' @param colours Character vector of hex colours.
#' @param type One of `"deuteranopia"`, `"protanopia"`, `"tritanopia"`,
#'   or `"greyscale"`.
#' @return Character vector of simulated hex colours.
#' @export
#' @examples
#' simulate_cvd(journal_palette("nature", 4), "deuteranopia")
simulate_cvd <- function(colours,
                         type = c("deuteranopia", "protanopia",
                                  "tritanopia", "greyscale")) {
  type <- match.arg(type)
  rgb <- grDevices::col2rgb(colours) / 255
  if (type == "greyscale") {
    grey <- 0.299 * rgb[1, ] + 0.587 * rgb[2, ] + 0.114 * rgb[3, ]
    return(grDevices::rgb(grey, grey, grey))
  }
  linear <- rgb^2.2
  simulated <- .cvd_matrices[[type]] %*% linear
  simulated <- pmin(pmax(simulated, 0), 1)^(1 / 2.2)
  grDevices::rgb(simulated[1, ], simulated[2, ], simulated[3, ])
}

#' Check how distinguishable a palette is
#'
#' Computes the smallest pairwise colour distance (in RGB space) under
#' normal vision and each colour-vision deficiency. Small values mean two
#' groups may be confused. As a rough guide, minimum distances above 0.25
#' are comfortable; below 0.15 is risky.
#'
#' @param name Palette name, or a character vector of hex colours.
#' @param n Number of colours to check (qualitative palettes).
#' @return A data frame of minimum distances by vision type.
#' @export
#' @examples
#' check_palette("okabe_ito")
#' check_palette(c("#FF0000", "#00FF00"))
check_palette <- function(name = "okabe_ito", n = NULL) {
  colours <- if (length(name) == 1 && name %in% names(.journal_palettes)) {
    journal_palette(name, n)
  } else {
    name
  }
  if (length(colours) < 2) {
    stop("Need at least 2 colours to check distinguishability.",
         call. = FALSE)
  }
  vision_types <- c("normal", "deuteranopia", "protanopia",
                    "tritanopia", "greyscale")
  rows <- lapply(vision_types, function(v) {
    cols <- if (v == "normal") colours else simulate_cvd(colours, v)
    rgb <- t(grDevices::col2rgb(cols) / 255)
    d <- as.matrix(stats::dist(rgb))
    diag(d) <- NA
    data.frame(vision = v,
               min_distance = min(d, na.rm = TRUE),
               mean_distance = mean(d, na.rm = TRUE),
               stringsAsFactors = FALSE)
  })
  do.call(rbind, rows)
}

#' Preview a palette, including colourblind simulation
#'
#' @param name Palette name.
#' @param n Number of colours to show.
#' @param cvd If `TRUE`, also show deuteranopia, protanopia, tritanopia
#'   and greyscale rows.
#' @return A ggplot object.
#' @export
#' @examples
#' preview_palette("nature", cvd = TRUE)
preview_palette <- function(name = "okabe_ito", n = NULL, cvd = TRUE) {
  colours <- if (length(name) == 1 && name %in% names(.journal_palettes)) {
    journal_palette(name, n)
  } else {
    if (!is.null(n)) name <- name[seq_len(min(n, length(name)))]
    name
  }
  title_name <- if (length(name) == 1) name else "selected colours"
  rows <- list(normal = colours)
  if (cvd) {
    rows$deuteranopia <- simulate_cvd(colours, "deuteranopia")
    rows$protanopia <- simulate_cvd(colours, "protanopia")
    rows$tritanopia <- simulate_cvd(colours, "tritanopia")
    rows$greyscale <- simulate_cvd(colours, "greyscale")
  }
  df <- do.call(rbind, lapply(names(rows), function(v) {
    data.frame(vision = v, position = seq_along(rows[[v]]),
               hex = rows[[v]], stringsAsFactors = FALSE)
  }))
  df$vision <- factor(df$vision, levels = rev(names(rows)))
  rgb <- grDevices::col2rgb(df$hex) / 255
  luminance <- 0.299 * rgb[1, ] + 0.587 * rgb[2, ] + 0.114 * rgb[3, ]
  df$label_colour <- ifelse(luminance > 0.55, "black", "white")
  ggplot2::ggplot(df, ggplot2::aes(x = position, y = vision, fill = hex)) +
    ggplot2::geom_tile(colour = "white", linewidth = 0.8) +
    ggplot2::geom_text(ggplot2::aes(label = hex, colour = label_colour),
                       size = 2.5) +
    ggplot2::scale_colour_identity() +
    ggplot2::scale_fill_identity() +
    ggplot2::labs(title = paste("Palette:", title_name), x = NULL, y = NULL) +
    ggplot2::theme_minimal(base_size = 9) +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
                   axis.text.x = ggplot2::element_blank())
}
