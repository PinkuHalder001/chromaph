# Solving expert colour problems ---------------------------------------------
# 1. Too many categories for any fixed palette -> generate maximally
#    distinguishable colours, checked under colour-vision deficiency.
# 2. Taking the first n colours of a palette is often sub-optimal ->
#    choose the best subset of size n.
# 3. Colours must stay identical across every figure in a paper ->
#    assign_colours() creates a fixed, savable group->colour mapping.
# 4. Colours must survive print, greyscale and dark slides ->
#    check_contrast() and figure_checklist().

# Convert hex to CIE Lab (via grDevices::convertColor).
.hex_to_lab <- function(colours) {
  rgb <- t(grDevices::col2rgb(colours) / 255)
  grDevices::convertColor(rgb, from = "sRGB", to = "Lab")
}

.min_pairwise_lab <- function(colours) {
  if (length(colours) < 2) return(Inf)
  d <- as.matrix(stats::dist(.hex_to_lab(colours)))
  diag(d) <- NA
  min(d, na.rm = TRUE)
}

#' Choose the best subset of a palette
#'
#' Taking the first `n` colours of a palette is often not the most
#' distinguishable combination. This searches (greedily) for the subset of
#' size `n` whose colours stay furthest apart, including under
#' deuteranopia simulation.
#'
#' @param palette Palette name or character vector of hex colours.
#' @param n Number of colours needed.
#' @param colourblind Optimise also for deuteranopia.
#' @return Character vector of `n` hex colours.
#' @export
#' @examples
#' best_subset("okabe_ito", 4)
best_subset <- function(palette = "okabe_ito", n = 4, colourblind = TRUE) {
  pool <- if (length(palette) == 1 &&
              palette %in% names(.journal_palettes)) {
    unname(journal_palette(palette))
  } else {
    palette
  }
  if (length(n) != 1 || is.na(n) || n < 1 || n != round(n)) {
    stop("`n` must be a single positive whole number.", call. = FALSE)
  }
  if (n > length(pool)) {
    stop("Palette has only ", length(pool), " colours; you asked for ", n,
         ". Use optimise_palette(", n, ") for that many groups.",
         call. = FALSE)
  }
  if (n == 1) return(pool[1])
  if (n == length(pool)) return(pool)
  score <- function(cols) {
    s <- .min_pairwise_lab(cols)
    if (colourblind) {
      s <- min(s, .min_pairwise_lab(simulate_cvd(cols, "deuteranopia")))
    }
    s
  }
  # Start from the pair furthest apart, then greedily add.
  best_pair <- NULL
  best_score <- -Inf
  for (i in seq_len(length(pool) - 1)) {
    for (j in (i + 1):length(pool)) {
      s <- score(pool[c(i, j)])
      if (s > best_score) {
        best_score <- s
        best_pair <- c(i, j)
      }
    }
  }
  chosen <- best_pair
  while (length(chosen) < n) {
    candidates <- setdiff(seq_along(pool), chosen)
    scores <- vapply(candidates,
                     function(k) score(pool[c(chosen, k)]), numeric(1))
    chosen <- c(chosen, candidates[which.max(scores)])
  }
  pool[sort(chosen)]
}

#' Generate a maximally distinguishable palette for many groups
#'
#' For 15-50 clusters, cell types or taxa, no fixed palette is enough.
#' This greedily selects colours from a large candidate pool to maximise
#' the minimum perceptual (Lab) distance, optionally also under
#' deuteranopia, so groups stay separable in print and for colourblind
#' readers.
#'
#' @param n Number of groups.
#' @param colourblind Also optimise under deuteranopia simulation.
#' @param lightness_range Allowed Lab lightness range (avoids near-white
#'   and near-black colours that vanish on white/black backgrounds).
#' @return Character vector of `n` hex colours, ordered for use.
#' @export
#' @examples
#' optimise_palette(20)
optimise_palette <- function(n = 20, colourblind = TRUE,
                             lightness_range = c(35, 80)) {
  if (length(n) != 1 || is.na(n) || n < 1 || n != round(n)) {
    stop("`n` must be a single positive whole number.", call. = FALSE)
  }
  if (length(lightness_range) != 2 || anyNA(lightness_range) ||
      lightness_range[1] < 0 || lightness_range[2] > 100 ||
      lightness_range[1] >= lightness_range[2]) {
    stop("`lightness_range` must be c(min, max) within 0-100, min < max.",
         call. = FALSE)
  }
  # Candidate pool: grid over hue x saturation x value.
  hues <- seq(0, 1, length.out = 73)[-73]
  pool <- unique(c(
    grDevices::hsv(rep(hues, each = 4),
                   rep(c(0.55, 0.75, 0.9, 1), length(hues)),
                   rep(c(0.55, 0.7, 0.85, 1), length(hues))),
    unname(journal_palette("scrna_clusters")),
    unname(journal_palette("tol_muted"))
  ))
  lab <- .hex_to_lab(pool)
  keep <- lab[, 1] >= lightness_range[1] & lab[, 1] <= lightness_range[2]
  pool <- pool[keep]
  if (n > length(pool)) {
    stop("Only ", length(pool), " candidate colours in that lightness ",
         "range; cannot make ", n, " distinct colours.", call. = FALSE)
  }
  lab <- lab[keep, , drop = FALSE]
  lab_cvd <- if (colourblind) {
    .hex_to_lab(simulate_cvd(pool, "deuteranopia"))
  } else {
    lab
  }
  # Start with a strong blue, then maximin selection.
  chosen <- which.min(abs(lab[, 2]) + abs(lab[, 3] + 40))
  min_dist <- rep(Inf, length(pool))
  while (length(chosen) < n) {
    last <- chosen[length(chosen)]
    d1 <- sqrt(rowSums((lab - matrix(lab[last, ], nrow(lab), 3,
                                     byrow = TRUE))^2))
    d2 <- sqrt(rowSums((lab_cvd - matrix(lab_cvd[last, ], nrow(lab_cvd), 3,
                                         byrow = TRUE))^2))
    min_dist <- pmin(min_dist, d1, d2)
    min_dist[chosen] <- -Inf
    chosen <- c(chosen, which.max(min_dist))
  }
  pool[chosen]
}

#' Assign fixed colours to groups, consistent across all figures
#'
#' The same cell type must be the same colour in every panel of a paper.
#' Create the mapping once, save it, and reuse it everywhere with
#' `ggplot2::scale_fill_manual(values = mapping)`.
#'
#' @param groups Character vector of group names.
#' @param palette Palette name; if there are more groups than colours, an
#'   optimised palette is generated.
#' @param file Optional CSV file to save the mapping for reproducibility.
#' @return Named character vector of hex colours.
#' @export
#' @examples
#' assign_colours(c("T cells", "B cells", "NK cells", "Monocytes"))
assign_colours <- function(groups, palette = "scrna_clusters",
                           file = NULL) {
  palette <- .resolve_palette(palette)
  groups <- unique(trimws(as.character(groups)))
  groups <- groups[!is.na(groups) & nzchar(groups)]
  if (length(groups) == 0) {
    stop("`groups` must contain at least one group name.", call. = FALSE)
  }
  available <- journal_palette(palette)
  cols <- if (!is.null(names(available)) &&
              all(groups %in% names(available))) {
    unname(available[groups])  # semantic palette: keep A=A, Up=Up, ...
  } else if (.journal_palettes[[palette]]$type != "qualitative") {
    unname(journal_palette(palette, length(groups)))
  } else if (length(groups) <= length(available)) {
    best_subset(palette, length(groups))
  } else {
    optimise_palette(length(groups))
  }
  mapping <- stats::setNames(cols, groups)
  if (!is.null(file)) {
    utils::write.csv(data.frame(group = groups, hex = cols),
                     file, row.names = FALSE)
  }
  mapping
}

#' Check colour contrast against a background
#'
#' Colours that look fine on screen can vanish in print or on dark slides.
#' Returns WCAG contrast ratios; below 3 is risky for graphical elements,
#' below 4.5 is risky for text.
#'
#' @param colours Hex colours or a palette name.
#' @param background Background hex colour.
#' @return Data frame with contrast ratio and verdict per colour.
#' @export
#' @examples
#' check_contrast("nature")
#' check_contrast("nature", background = "#000000")
check_contrast <- function(colours = "okabe_ito", background = "#FFFFFF") {
  if (length(colours) == 1 && colours %in% names(.journal_palettes)) {
    colours <- unname(journal_palette(colours))
  }
  luminance <- function(hex) {
    rgb <- grDevices::col2rgb(hex) / 255
    linear <- ifelse(rgb <= 0.03928, rgb / 12.92,
                     ((rgb + 0.055) / 1.055)^2.4)
    0.2126 * linear[1, ] + 0.7152 * linear[2, ] + 0.0722 * linear[3, ]
  }
  bg <- luminance(background)
  fg <- luminance(colours)
  ratio <- (pmax(fg, bg) + 0.05) / (pmin(fg, bg) + 0.05)
  data.frame(
    hex = colours, background = background,
    contrast = round(ratio, 2),
    verdict = ifelse(ratio >= 4.5, "good (text-safe)",
                     ifelse(ratio >= 3, "ok for graphics",
                            "risky: may vanish")),
    stringsAsFactors = FALSE
  )
}

#' Pre-submission figure checklist
#'
#' Checks a palette against the problems reviewers and journals actually
#' flag: colourblind confusion, greyscale collapse, low contrast on white,
#' red/green pairing, and too many groups.
#'
#' @param palette Palette name or hex colours.
#' @param n_groups Number of groups in the figure.
#' @return Data frame of checks with pass/warn status and advice.
#' @export
#' @examples
#' figure_checklist("nature", n_groups = 5)
#' figure_checklist(c("#FF0000", "#00AA00"), n_groups = 2)
figure_checklist <- function(palette = "okabe_ito", n_groups = NULL) {
  if (!is.null(n_groups) && (length(n_groups) != 1 || is.na(n_groups) ||
                             n_groups < 1 || n_groups != round(n_groups))) {
    stop("`n_groups` must be a single positive whole number.", call. = FALSE)
  }
  colours <- if (length(palette) == 1 &&
                 palette %in% names(.journal_palettes)) {
    if (is.null(n_groups)) {
      unname(journal_palette(palette))
    } else {
      best_subset(palette, min(n_groups, length(journal_palette(palette))))
    }
  } else {
    palette
  }
  checks <- check_palette(colours)
  contrast <- check_contrast(colours)
  get_d <- function(v) checks$min_distance[checks$vision == v]
  rows <- list(
    c("Colourblind separation (deuteranopia)",
      if (get_d("deuteranopia") > 0.25) "PASS" else "WARN",
      sprintf("min distance %.2f; aim > 0.25, add shapes/labels if low",
              get_d("deuteranopia"))),
    c("Greyscale / print separation",
      if (get_d("greyscale") > 0.15) "PASS" else "WARN",
      sprintf("min distance %.2f; check a printed proof",
              get_d("greyscale"))),
    c("Contrast on white",
      if (all(contrast$contrast >= 3)) "PASS" else "WARN",
      paste("weakest:", colours[which.min(contrast$contrast)],
            sprintf("(%.1f:1)", min(contrast$contrast)))),
    c("Number of groups",
      if (!is.null(n_groups) && n_groups > length(colours)) "WARN"
      else if (is.null(n_groups) || n_groups <= 8) "PASS" else "WARN",
      if (!is.null(n_groups) && n_groups > length(colours))
        sprintf("only %d colours for %d groups: use optimise_palette()",
                length(colours), n_groups)
      else if (!is.null(n_groups) && n_groups > 8)
        "more than 8 groups: use optimise_palette() and direct labels"
      else "8 or fewer groups is comfortable for readers"),
    c("Red/green pairing",
      if (get_d("deuteranopia") > 0.2) "PASS" else "WARN",
      "Nature/Cell Press: never encode meaning by red vs green alone"),
    c("Redundant encoding", "ADVICE",
      "add shape, linetype or direct labels so colour is not the only cue"),
    c("Consistency across figures", "ADVICE",
      "fix group colours once with assign_colours() and reuse everywhere")
  )
  out <- as.data.frame(do.call(rbind, rows), stringsAsFactors = FALSE)
  names(out) <- c("check", "status", "advice")
  out
}
