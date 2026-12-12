# Internal palette registry -------------------------------------------------
# Journal entries are curated to match each journal's figure style and its
# accessibility guidance (e.g. Nature and Cell Press: avoid red/green,
# colourblind-safe colours, RGB). They are not official journal palettes,
# because most journals do not publish one.

.journal_palettes <- list(
  # -- Colourblind-friendly collection -------------------------------------
  okabe_ito = list(
    type = "qualitative", colourblind = TRUE,
    source = "Okabe & Ito; Wong, Nature Methods 2011",
    colours = c("#E69F00", "#56B4E9", "#009E73", "#F0E442",
                "#0072B2", "#D55E00", "#CC79A7", "#000000")
  ),
  tol_bright = list(
    type = "qualitative", colourblind = TRUE,
    source = "Paul Tol, SRON technical note",
    colours = c("#4477AA", "#EE6677", "#228833", "#CCBB44",
                "#66CCEE", "#AA3377", "#BBBBBB")
  ),
  tol_muted = list(
    type = "qualitative", colourblind = TRUE,
    source = "Paul Tol, SRON technical note",
    colours = c("#332288", "#88CCEE", "#44AA99", "#117733",
                "#999933", "#DDCC77", "#CC6677", "#882255", "#AA4499")
  ),
  tol_vibrant = list(
    type = "qualitative", colourblind = TRUE,
    source = "Paul Tol, SRON technical note",
    colours = c("#EE7733", "#0077BB", "#33BBEE", "#EE3377",
                "#CC3311", "#009988", "#BBBBBB")
  ),
  blue_orange = list(
    type = "qualitative", colourblind = TRUE,
    source = "Safest two-group pairing for all CVD types",
    colours = c("#0072B2", "#E69F00")
  ),
  fluorescence = list(
    type = "qualitative", colourblind = TRUE,
    source = "Magenta/green replaces red/green for microscopy channels",
    colours = c("#FF00FF", "#00C853", "#0072B2", "#FFC000")
  ),

  # -- Journal styles -------------------------------------------------------
  nature = list(
    type = "qualitative", colourblind = TRUE,
    source = "Nature Portfolio guidance: colourblind-safe, no red/green",
    colours = c("#0072B2", "#E69F00", "#009E73", "#D55E00",
                "#CC79A7", "#56B4E9", "#F0E442", "#000000")
  ),
  science = list(
    type = "qualitative", colourblind = FALSE,
    source = "Science (AAAS) style: strong blue/orange/teal contrast",
    colours = c("#00539F", "#E87722", "#009B9B", "#7A1FA2",
                "#C1272D", "#4D7C0F", "#000000")
  ),
  cell = list(
    type = "qualitative", colourblind = TRUE,
    source = "Cell Press guidance: RGB, never red with green",
    colours = c("#0072B2", "#E69F00", "#009E73", "#CC79A7",
                "#D55E00", "#56B4E9", "#332288", "#000000")
  ),
  lancet = list(
    type = "qualitative", colourblind = FALSE,
    source = "The Lancet journal style",
    colours = c("#00468B", "#ED0000", "#42B540", "#0099B4",
                "#925E9F", "#FDAF91", "#AD002A", "#ADB6B6", "#1B1919")
  ),
  nejm = list(
    type = "qualitative", colourblind = FALSE,
    source = "New England Journal of Medicine style",
    colours = c("#BC3C29", "#0072B5", "#E18727", "#20854E",
                "#7876B1", "#6F99AD", "#FFDC91", "#EE4C97")
  ),
  jama = list(
    type = "qualitative", colourblind = FALSE,
    source = "JAMA journal style",
    colours = c("#374E55", "#DF8F44", "#00A1D5", "#B24745",
                "#79AF97", "#6A6599", "#80796B")
  ),
  bmj = list(
    type = "qualitative", colourblind = FALSE,
    source = "BMJ journal style",
    colours = c("#2A6EBB", "#E31B23", "#009444", "#F7941D",
                "#92278F", "#00AEEF", "#808285")
  ),
  pnas = list(
    type = "qualitative", colourblind = TRUE,
    source = "PNAS style, colourblind-checked ordering",
    colours = c("#00539F", "#E69F00", "#009E73", "#CC79A7",
                "#56B4E9", "#D55E00", "#000000")
  ),
  plos = list(
    type = "qualitative", colourblind = TRUE,
    source = "PLOS style, colourblind-checked ordering",
    colours = c("#0072B2", "#E69F00", "#009E73", "#D55E00",
                "#CC79A7", "#56B4E9", "#000000")
  ),
  elife = list(
    type = "qualitative", colourblind = TRUE,
    source = "eLife style, colourblind-checked ordering",
    colours = c("#0072B2", "#E87722", "#009E73", "#7A1FA2",
                "#56B4E9", "#D55E00", "#000000")
  ),

  # -- Sequential (continuous) ---------------------------------------------
  viridis = list(
    type = "sequential", colourblind = TRUE,
    source = "Perceptually uniform; heatmaps, expression, intensity",
    colours = c("#440154", "#414487", "#2A788E", "#22A884",
                "#7AD151", "#FDE725")
  ),
  cividis = list(
    type = "sequential", colourblind = TRUE,
    source = "Optimised for colour-vision deficiency",
    colours = c("#00224E", "#39486B", "#5D6C7B", "#8A8B7A",
                "#B9A96B", "#FEE838")
  ),
  magma = list(
    type = "sequential", colourblind = TRUE,
    source = "Perceptually uniform, dark to bright",
    colours = c("#000004", "#3B0F4F", "#8C2981", "#DE4968",
                "#FE9F6D", "#FCFDBF")
  ),
  plasma = list(
    type = "sequential", colourblind = TRUE,
    source = "Perceptually uniform",
    colours = c("#0D0887", "#6A00A8", "#B12A90", "#E16462",
                "#FCA636", "#F0F921")
  ),
  blues = list(
    type = "sequential", colourblind = TRUE,
    source = "Single-hue blue, print-safe",
    colours = c("#F7FBFF", "#C6DBEF", "#6BAED6", "#2171B5", "#08306B")
  ),
  teals = list(
    type = "sequential", colourblind = TRUE,
    source = "Single-hue teal, print-safe",
    colours = c("#F5F5F5", "#B2DFDB", "#4DB6AC", "#00897B", "#004D40")
  ),

  # -- Diverging -------------------------------------------------------------
  blue_white_orange = list(
    type = "diverging", colourblind = TRUE,
    source = "Fold-change / log2FC; white at zero",
    colours = c("#0072B2", "#56B4E9", "#F7F7F7", "#FDBF6F", "#E69F00")
  ),
  blue_white_red = list(
    type = "diverging", colourblind = TRUE,
    source = "Classic heatmap diverging, colourblind-checked",
    colours = c("#2166AC", "#92C5DE", "#F7F7F7", "#F4A582", "#B2182B")
  ),
  purple_white_orange = list(
    type = "diverging", colourblind = TRUE,
    source = "Diverging alternative to red/green",
    colours = c("#5E3C99", "#B2ABD2", "#F7F7F7", "#FDB863", "#E66101")
  ),

  # -- Greyscale -------------------------------------------------------------
  greyscale = list(
    type = "qualitative", colourblind = TRUE,
    source = "Print-safe greys, at least 20% apart (Cell Press guidance)",
    colours = c("#000000", "#4D4D4D", "#808080", "#B3B3B3", "#D9D9D9")
  )
)


# Resolve a user-supplied palette name forgivingly: case, spaces and
# hyphens are normalised ("Nature Methods", "nature-methods" and
# "nature_methods" all work). Unknown names error with the closest
# matches suggested, so a typo is easy to fix.
.resolve_palette <- function(name) {
  if (!is.character(name) || length(name) != 1 || is.na(name)) {
    stop("Palette name must be a single string. See list_palettes().",
         call. = FALSE)
  }
  key <- gsub("[[:space:]-]+", "_", tolower(trimws(name)))
  key <- gsub("_+", "_", key)
  if (key %in% names(.journal_palettes)) return(key)
  d <- utils::adist(key, names(.journal_palettes))[1, ]
  close <- names(.journal_palettes)[order(d)][seq_len(3)]
  stop("Unknown palette '", name, "'. Did you mean: ",
       paste0("'", close, "'", collapse = ", "),
       "? See list_palettes() for all 150.", call. = FALSE)
}

#' List available palettes
#'
#' @param type Optional filter: `"qualitative"`, `"sequential"` or
#'   `"diverging"`.
#' @param colourblind If `TRUE`, only colourblind-friendly palettes.
#' @return A data frame with one row per palette.
#' @export
#' @examples
#' list_palettes(colourblind = TRUE)
list_palettes <- function(type = NULL, colourblind = FALSE) {
  if (!is.null(type) &&
      !type %in% c("qualitative", "sequential", "diverging")) {
    stop("`type` must be \"qualitative\", \"sequential\" or \"diverging\".",
         call. = FALSE)
  }
  rows <- lapply(names(.journal_palettes), function(nm) {
    p <- .journal_palettes[[nm]]
    data.frame(name = nm, type = p$type, n_colours = length(p$colours),
               colourblind_friendly = p$colourblind, source = p$source,
               stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  if (!is.null(type)) out <- out[out$type == type, , drop = FALSE]
  if (colourblind) out <- out[out$colourblind_friendly, , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' Get colours from a journal palette
#'
#' @param name Palette name, see [list_palettes()].
#' @param n Number of colours. For qualitative palettes, defaults to all
#'   colours and errors if `n` exceeds the palette size. For sequential and
#'   diverging palettes, colours are interpolated to any `n`.
#' @param direction `1` for normal order, `-1` to reverse.
#' @return A character vector of hex colours.
#' @export
#' @examples
#' journal_palette("nature", 4)
#' journal_palette("viridis", 100)
journal_palette <- function(name = "okabe_ito", n = NULL, direction = 1) {
  name <- .resolve_palette(name)
  p <- .journal_palettes[[name]]
  if (!direction %in% c(1, -1)) {
    stop("`direction` must be 1 or -1.", call. = FALSE)
  }
  if (!is.null(n) && (length(n) != 1 || is.na(n) || n < 1 || n != round(n))) {
    stop("`n` must be a single positive whole number.", call. = FALSE)
  }
  cols <- p$colours
  if (direction == -1) cols <- rev(cols)
  if (is.null(n)) return(cols)
  if (p$type == "qualitative") {
    if (n > length(cols)) {
      stop("Palette '", name, "' has only ", length(cols),
           " colours; you asked for ", n,
           ". Use a sequential palette or fewer groups.", call. = FALSE)
    }
    return(cols[seq_len(n)])
  }
  grDevices::colorRampPalette(cols)(n)
}
