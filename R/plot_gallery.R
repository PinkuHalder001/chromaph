# Example plots as used in high-impact journal bioinformatics figures.
# Each demo takes a palette name so users can see exactly how colours look
# in that plot type before committing.

.demo_colours <- function(palette, n) {
  info <- .journal_palettes[[palette]]
  if (is.null(info)) stop("Unknown palette '", palette, "'", call. = FALSE)
  if (info$type == "qualitative" && length(info$colours) >= n) {
    unname(journal_palette(palette, n))
  } else if (info$type == "qualitative") {
    rep(unname(journal_palette(palette)), length.out = n)
  } else {
    journal_palette(palette, n)
  }
}

#' Example plot gallery for a palette
#'
#' Builds the plot types bioinformaticians publish in high-impact journals
#' -- box/violin, stacked composition, time-course lines, PCA, UMAP,
#' volcano, MA plot, heatmap, marker dot plot, enrichment dot plot,
#' Kaplan-Meier, forest plot, Manhattan plot, ROC curve, lollipop,
#' beeswarm, paired slope, genome-track, alluvial, Sankey, Venn, UpSet
#' and circos/chord plots -- all coloured
#' with the chosen palette, so you can judge it in context.
#'
#' @param palette Palette name.
#' @param plots Character vector of plot names, or `"all"`.
#' @return Named list of ggplot objects.
#' @export
#' @examples
#' gallery <- plot_gallery("nature")
#' gallery$volcano
plot_gallery <- function(palette = "okabe_ito", plots = "all") {
  # Demo data uses a fixed seed, but must not disturb the user's RNG:
  # a figure helper silently changing later simulation results is a bug.
  if (exists(".Random.seed", envir = .GlobalEnv)) {
    old_seed <- get(".Random.seed", envir = .GlobalEnv)
    on.exit(assign(".Random.seed", old_seed, envir = .GlobalEnv),
            add = TRUE)
  } else {
    on.exit(rm(".Random.seed", envir = .GlobalEnv), add = TRUE)
  }
  set.seed(7)
  cols8 <- .demo_colours(palette, 8)
  cols12 <- .demo_colours(palette, 12)
  cont <- if (.journal_palettes[[palette]]$type == "qualitative") {
    grDevices::colorRampPalette(unname(journal_palette(palette)))(100)
  } else {
    journal_palette(palette, 100)
  }
  diverging <- if (.journal_palettes[[palette]]$type == "qualitative") {
    # Judge the chosen palette itself: its first two colours either side
    # of white, not a fixed blue/orange ramp the user did not pick.
    grDevices::colorRampPalette(c(cols8[1], "#F7F7F7", cols8[2]))(100)
  } else {
    journal_palette(palette, 100)
  }
  theme <- theme_journal()

  groups <- factor(paste0("G", 1:8))
  box_df <- data.frame(
    group = rep(groups, each = 30),
    value = stats::rnorm(240, rep(seq(0, 3.5, length.out = 8), each = 30)))

  comp_df <- do.call(rbind, lapply(1:6, function(s) {
    p <- stats::runif(8); p <- p / sum(p)
    data.frame(sample = paste0("S", s), taxon = groups, abundance = p)
  }))

  line_df <- do.call(rbind, lapply(1:6, function(g) {
    data.frame(time = 0:10, group = factor(paste0("G", g)),
               value = cumsum(stats::rnorm(11, mean = g / 8, sd = 0.35)))
  }))

  pca_df <- do.call(rbind, lapply(1:6, function(g) {
    data.frame(PC1 = stats::rnorm(25, g * 2 - 6, 1.1),
               PC2 = stats::rnorm(25, sin(g) * 4, 1.1),
               group = factor(paste0("G", g)))
  }))

  umap_df <- do.call(rbind, lapply(1:12, function(g) {
    data.frame(UMAP_1 = stats::rnorm(70, stats::runif(1, -8, 8), 0.9),
               UMAP_2 = stats::rnorm(70, stats::runif(1, -8, 8), 0.9),
               cluster = factor(g))
  }))

  volcano_df <- data.frame(
    log2FoldChange = stats::rnorm(1500, sd = 1.6),
    padj = pmin(1, 10^(-abs(stats::rnorm(1500, 1.2, 1.4)))))

  ma_df <- data.frame(
    baseMean = 10^stats::runif(1200, 0, 4),
    log2FoldChange = stats::rnorm(1200, sd = 0.9))
  ma_df$sig <- abs(ma_df$log2FoldChange) > 1

  heat_df <- expand.grid(gene = paste0("Gene", 1:18),
                         sample = paste0("S", 1:12))
  heat_df$value <- sin(as.integer(heat_df$gene) / 2.5) +
    cos(as.integer(heat_df$sample) / 1.8) + stats::rnorm(nrow(heat_df), sd = 0.3)

  dot_df <- expand.grid(marker = paste0("Marker", 1:8),
                        cluster = paste0("C", 1:10))
  dot_df$expression <- stats::runif(nrow(dot_df), 0, 3)
  dot_df$pct <- stats::runif(nrow(dot_df), 5, 95)

  enrich_df <- data.frame(
    pathway = factor(paste0("Pathway ", 1:10),
                     levels = paste0("Pathway ", 10:1)),
    enrichment = sort(stats::runif(10, 1.2, 3.4)),
    padj = 10^(-sort(stats::runif(10, 2, 12))),
    genes = sample(12:180, 10))

  km_df <- do.call(rbind, lapply(1:3, function(g) {
    t <- seq(0, 60, by = 2)
    data.frame(time = t, group = factor(c("Control", "Treatment A",
                                          "Treatment B")[g]),
               survival = exp(-t / (70 - g * 14)))
  }))

  forest_df <- data.frame(
    study = factor(paste0("Study ", 1:8), levels = paste0("Study ", 8:1)),
    hr = exp(stats::rnorm(8, 0.25, 0.3)))
  forest_df$lo <- forest_df$hr * 0.72
  forest_df$hi <- forest_df$hr * 1.38

  manhattan_df <- do.call(rbind, lapply(1:12, function(chr) {
    data.frame(chr = factor(chr), pos = seq_len(160),
               p = 10^(-stats::rexp(160, rate = 0.55)))
  }))
  manhattan_df$x <- seq_len(nrow(manhattan_df))

  roc_t <- seq(0, 1, length.out = 60)
  roc_df <- do.call(rbind, lapply(1:4, function(g) {
    data.frame(fpr = roc_t, model = factor(paste0("Model ", g)),
               tpr = roc_t^(1 / (1 + g * 0.55)))
  }))

  lolli_df <- data.frame(
    gene = factor(paste0("Gene", 1:10), levels = paste0("Gene", 1:10)),
    effect = sort(stats::rnorm(10, sd = 1.4)))

  slope_df <- do.call(rbind, lapply(1:8, function(g) {
    data.frame(subject = factor(g),
               time = factor(c("Before", "After"),
                             levels = c("Before", "After")),
               value = c(stats::rnorm(1, 5, 1), stats::rnorm(1, 6.5, 1)))
  }))

  track_df <- data.frame(
    position = seq(1, 1000, by = 5),
    signal = pmax(0, sin(seq(1, 1000, by = 5) / 55) * 3 +
                    stats::rnorm(200, sd = 0.45)))


  # Alluvial / Sankey ribbons and Venn circles, drawn with polygons so no
  # extra dependencies (ggalluvial, ggvenn) are needed.
  ribbon_df <- function(x1, y1a, y1b, x2, y2a, y2b, id, fill) {
    t <- seq(0, 1, length.out = 24)
    smooth <- t * t * (3 - 2 * t)
    data.frame(
      x = c(x1 + (x2 - x1) * t, x2 - (x2 - x1) * t),
      y = c(y1a + (y2a - y1a) * smooth, y2b + (y1b - y2b) * smooth),
      id = id, fill = fill, stringsAsFactors = FALSE)
  }
  flows <- data.frame(
    from = c(1, 1, 2, 2, 3, 3, 4, 5, 4, 5),
    to = c(2, 3, 1, 3, 4, 2, 5, 4, 1, 3),
    w = c(18, 10, 12, 16, 14, 9, 15, 11, 7, 8))
  node_y <- function() {
    ys <- list(); y <- 0
    for (g in 1:5) { ys[[g]] <- c(y, y + 30); y <- y + 36 }
    ys
  }
  alluvial_ribbons <- do.call(rbind, lapply(0:1, function(stage) {
    ny <- node_y(); off1 <- rep(0, 5); off2 <- rep(0, 5)
    do.call(rbind, lapply(seq_len(nrow(flows)), function(i) {
      a <- flows$from[i]; b <- flows$to[i]; h <- flows$w[i] * 1.15
      r <- ribbon_df(stage * 2 + 1, ny[[a]][1] + off1[a],
                     ny[[a]][1] + off1[a] + h,
                     stage * 2 + 2, ny[[b]][1] + off2[b],
                     ny[[b]][1] + off2[b] + h,
                     paste(stage, i), cols8[a])
      off1[a] <<- off1[a] + h; off2[b] <<- off2[b] + h
      r
    }))
  }))
  alluvial_nodes <- do.call(rbind, lapply(0:2, function(stage) {
    ny <- node_y()
    do.call(rbind, lapply(1:5, function(g) {
      data.frame(xmin = stage * 2 + 0.82, xmax = stage * 2 + 1.18,
                 ymin = ny[[g]][1], ymax = ny[[g]][2], fill = cols8[g],
                 stringsAsFactors = FALSE)
    }))
  }))
  sankey_links <- data.frame(
    from = c(1, 1, 2, 2, 3, 3, 1, 2), to = c(1, 2, 2, 3, 3, 4, 3, 4),
    w = c(34, 20, 26, 22, 18, 24, 10, 8))
  left_nodes <- list(c(0, 50), c(58, 103), c(111, 156))
  right_nodes <- list(c(0, 40), c(48, 93), c(101, 136), c(144, 169))
  sankey_ribbons <- local({
    off1 <- rep(0, 3); off2 <- rep(0, 4)
    do.call(rbind, lapply(seq_len(nrow(sankey_links)), function(i) {
      a <- sankey_links$from[i]; b <- sankey_links$to[i]
      h <- sankey_links$w[i] * 0.95
      r <- ribbon_df(1, left_nodes[[a]][1] + off1[a],
                     left_nodes[[a]][1] + off1[a] + h,
                     2, right_nodes[[b]][1] + off2[b],
                     right_nodes[[b]][1] + off2[b] + h,
                     i, cols8[a])
      off1[a] <<- off1[a] + h; off2[b] <<- off2[b] + h
      r
    }))
  })
  circle_df <- function(cx, cy, r, fill) {
    t <- seq(0, 2 * pi, length.out = 90)
    data.frame(x = cx + r * cos(t), y = cy + r * sin(t), fill = fill,
               stringsAsFactors = FALSE)
  }
  venn_df <- rbind(circle_df(0, 0.35, 1, cols8[1]),
                   circle_df(1, 0.35, 1, cols8[2]),
                   circle_df(0.5, -0.45, 1, cols8[3]))

  # UpSet: intersection sizes (bars, top) over a set-membership dot matrix,
  # in one ggplot so no extra dependency (UpSetR / ComplexUpset) is needed.
  upset_sets <- c("RNA-seq", "ATAC-seq", "ChIP-seq", "Proteomics")
  upset_members <- list(c(1, 2), c(1), c(1, 2, 3), c(2, 3), c(1, 4),
                        c(3), c(1, 2, 4), c(4))
  upset_sizes <- c(412, 356, 238, 194, 167, 121, 98, 76)
  upset_bars <- data.frame(
    x = seq_along(upset_sizes), size = upset_sizes,
    ymin = 5, ymax = 5 + upset_sizes / 90,
    fill = cols8[seq_along(upset_sizes)], stringsAsFactors = FALSE)
  upset_dots <- do.call(rbind, lapply(seq_along(upset_members), function(i) {
    data.frame(x = i, y = 4:1,
               member = (1:4) %in% upset_members[[i]],
               fill = ifelse((1:4) %in% upset_members[[i]],
                             cols8[1], "#D9D9D9"),
               stringsAsFactors = FALSE)
  }))
  upset_links <- do.call(rbind, lapply(seq_along(upset_members), function(i) {
    ys <- 5 - upset_members[[i]]
    if (length(ys) < 2) return(NULL)
    data.frame(x = i, y = min(ys), yend = max(ys))
  }))

  # Circos / chord: sector arcs plus bezier ribbons, drawn as polygons so
  # no extra dependency (circlize) is needed.
  chord_totals <- c(30, 24, 20, 18, 14, 12)
  chord_gap <- 0.06
  chord_spans <- chord_totals / sum(chord_totals) *
    (2 * pi - length(chord_totals) * chord_gap)
  chord_starts <- cumsum(c(0, utils::head(chord_spans, -1) + chord_gap))
  arc_df <- function(a1, a2, r1, r2, fill, id) {
    t <- seq(a1, a2, length.out = 40)
    data.frame(x = c(r2 * cos(t), r1 * cos(rev(t))),
               y = c(r2 * sin(t), r1 * sin(rev(t))),
               fill = fill, id = id, stringsAsFactors = FALSE)
  }
  chord_sectors <- do.call(rbind, lapply(seq_along(chord_totals), function(g) {
    arc_df(chord_starts[g], chord_starts[g] + chord_spans[g],
           1.0, 1.13, cols8[g], paste0("sector", g))
  }))
  bezier_pts <- function(p1, p2, n = 28) {
    t <- seq(0, 1, length.out = n)
    data.frame(x = (1 - t)^2 * p1[1] + t^2 * p2[1],
               y = (1 - t)^2 * p1[2] + t^2 * p2[2])
  }
  chord_links <- data.frame(
    from = c(1, 1, 2, 2, 3, 3, 4, 5, 1, 6),
    to = c(2, 3, 4, 5, 5, 6, 6, 6, 4, 2),
    w = c(0.30, 0.22, 0.24, 0.18, 0.20, 0.16, 0.20, 0.18, 0.16, 0.14))
  chord_ribbons <- local({
    off <- rep(0.04, length(chord_totals))
    do.call(rbind, lapply(seq_len(nrow(chord_links)), function(i) {
      a <- chord_links$from[i]; b <- chord_links$to[i]
      wa <- chord_links$w[i] * chord_spans[a]
      wb <- chord_links$w[i] * chord_spans[b]
      a1 <- chord_starts[a] + off[a] * chord_spans[a]
      b1 <- chord_starts[b] + off[b] * chord_spans[b]
      off[a] <<- off[a] + chord_links$w[i] + 0.02
      off[b] <<- off[b] + chord_links$w[i] + 0.02
      ta <- seq(a1, a1 + wa, length.out = 14)
      tb <- seq(b1, b1 + wb, length.out = 14)
      pa1 <- c(cos(a1 + wa), sin(a1 + wa)); pb1 <- c(cos(b1), sin(b1))
      pb2 <- c(cos(b1 + wb), sin(b1 + wb)); pa2 <- c(cos(a1), sin(a1))
      curve1 <- bezier_pts(pa1, pb1); curve2 <- bezier_pts(pb2, pa2)
      data.frame(
        x = c(cos(ta), curve1$x, cos(tb), curve2$x),
        y = c(sin(ta), curve1$y, sin(tb), curve2$y),
        fill = cols8[a], id = paste0("ribbon", i),
        stringsAsFactors = FALSE)
    }))
  })

  all_plots <- list(
    boxplot = ggplot2::ggplot(box_df, ggplot2::aes(group, value,
                                                    fill = group)) +
      ggplot2::geom_boxplot(outlier.size = 0.7) +
      ggplot2::scale_fill_manual(values = cols8) +
      theme + ggplot2::theme(legend.position = "none") +
      ggplot2::labs(title = "Boxplot", x = NULL),

    violin = ggplot2::ggplot(box_df, ggplot2::aes(group, value,
                                                   fill = group)) +
      ggplot2::geom_violin(trim = FALSE) +
      ggplot2::geom_boxplot(width = 0.12, fill = "white") +
      ggplot2::scale_fill_manual(values = cols8) +
      theme + ggplot2::theme(legend.position = "none") +
      ggplot2::labs(title = "Violin plot", x = NULL),

    composition = ggplot2::ggplot(
      comp_df, ggplot2::aes(sample, abundance, fill = taxon)) +
      ggplot2::geom_col() +
      ggplot2::scale_fill_manual(values = cols8) +
      theme + ggplot2::labs(title = "Stacked composition (microbiome)",
                            y = "Relative abundance"),

    timecourse = ggplot2::ggplot(
      line_df, ggplot2::aes(time, value, colour = group)) +
      ggplot2::geom_line(linewidth = 0.9) +
      ggplot2::geom_point(size = 1.4) +
      ggplot2::scale_colour_manual(values = cols8) +
      theme + ggplot2::labs(title = "Time course"),

    pca = ggplot2::ggplot(pca_df, ggplot2::aes(PC1, PC2, colour = group)) +
      ggplot2::geom_point(size = 1.8, alpha = 0.85) +
      ggplot2::stat_ellipse(linewidth = 0.5) +
      ggplot2::scale_colour_manual(values = cols8) +
      theme + ggplot2::labs(title = "PCA"),

    umap = ggplot2::ggplot(umap_df, ggplot2::aes(UMAP_1, UMAP_2,
                                                 colour = cluster)) +
      ggplot2::geom_point(size = 0.7, alpha = 0.85) +
      ggplot2::scale_colour_manual(values = cols12) +
      theme + ggplot2::labs(title = "UMAP clusters") +
      ggplot2::theme(axis.text = ggplot2::element_blank(),
                     axis.ticks = ggplot2::element_blank()),

    volcano = ggplot2::ggplot(
      transform(volcano_df,
                group = factor(ifelse(padj < 0.05 & log2FoldChange > 1, "Up",
                               ifelse(padj < 0.05 & log2FoldChange < -1,
                                      "Down", "NS")),
                               levels = c("Up", "Down", "NS"))),
      ggplot2::aes(log2FoldChange, -log10(pmax(padj, 1e-300)),
                   colour = group)) +
      ggplot2::geom_point(size = 1.2, alpha = 0.8) +
      ggplot2::geom_vline(xintercept = c(-1, 1), linetype = "dashed",
                          colour = "grey50") +
      ggplot2::geom_hline(yintercept = -log10(0.05), linetype = "dashed",
                          colour = "grey50") +
      ggplot2::scale_colour_manual(
        values = c(Up = cols8[2], Down = cols8[1], NS = "#BDBDBD")) +
      theme + ggplot2::labs(title = "Volcano plot", colour = NULL),

    ma_plot = ggplot2::ggplot(
      ma_df, ggplot2::aes(baseMean, log2FoldChange, colour = sig)) +
      ggplot2::geom_point(size = 0.8, alpha = 0.7) +
      ggplot2::geom_hline(yintercept = c(-1, 1), linetype = "dashed") +
      ggplot2::scale_x_log10() +
      ggplot2::scale_colour_manual(
        values = c("TRUE" = cols8[2], "FALSE" = "#BDBDBD")) +
      theme + ggplot2::theme(legend.position = "none") +
      ggplot2::labs(title = "MA plot", x = "Mean expression"),

    heatmap = ggplot2::ggplot(heat_df, ggplot2::aes(sample, gene,
                                                    fill = value)) +
      ggplot2::geom_tile() +
      ggplot2::scale_fill_gradientn(colours = diverging) +
      theme + ggplot2::labs(title = "Heatmap (z-score)") +
      ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 45,
                                                         hjust = 1)),

    dot_plot = ggplot2::ggplot(
      dot_df, ggplot2::aes(cluster, marker, size = pct,
                           colour = expression)) +
      ggplot2::geom_point() +
      ggplot2::scale_colour_gradientn(colours = cont) +
      theme + ggplot2::labs(title = "Marker dot plot (scRNA-seq)"),

    enrichment = ggplot2::ggplot(
      enrich_df, ggplot2::aes(enrichment, pathway, size = genes,
                              colour = -log10(padj))) +
      ggplot2::geom_point() +
      ggplot2::scale_colour_gradientn(colours = cont) +
      theme + ggplot2::labs(title = "Pathway enrichment",
                            x = "Enrichment score", y = NULL),

    kaplan_meier = ggplot2::ggplot(
      km_df, ggplot2::aes(time, survival, colour = group)) +
      ggplot2::geom_step(linewidth = 0.9) +
      ggplot2::scale_colour_manual(values = cols8) +
      ggplot2::ylim(0, 1) +
      theme + ggplot2::labs(title = "Kaplan-Meier survival",
                            x = "Months", y = "Survival probability"),

    forest = ggplot2::ggplot(forest_df, ggplot2::aes(hr, study)) +
      ggplot2::geom_vline(xintercept = 1, linetype = "dashed") +
      ggplot2::geom_errorbar(ggplot2::aes(xmin = lo, xmax = hi),
                             orientation = "y", width = 0.18,
                             colour = cols8[1]) +
      ggplot2::geom_point(size = 2.4, colour = cols8[2]) +
      ggplot2::scale_x_log10() +
      theme + ggplot2::labs(title = "Forest plot",
                            x = "Hazard ratio (log scale)", y = NULL),

    manhattan = ggplot2::ggplot(
      manhattan_df, ggplot2::aes(x, -log10(p), colour = chr)) +
      ggplot2::geom_point(size = 0.7) +
      ggplot2::geom_hline(yintercept = -log10(5e-8),
                          linetype = "dashed", colour = cols8[2]) +
      ggplot2::scale_colour_manual(values = cols12) +
      theme + ggplot2::theme(legend.position = "none",
                             axis.text.x = ggplot2::element_blank()) +
      ggplot2::labs(title = "Manhattan plot (GWAS)", x = "Chromosome",
                    y = expression(-log[10]~italic(p))),

    roc = ggplot2::ggplot(roc_df, ggplot2::aes(fpr, tpr, colour = model)) +
      ggplot2::geom_line(linewidth = 0.9) +
      ggplot2::geom_abline(linetype = "dashed", colour = "grey60") +
      ggplot2::scale_colour_manual(values = cols8) +
      theme + ggplot2::labs(title = "ROC curves",
                            x = "False positive rate",
                            y = "True positive rate"),

    lollipop = ggplot2::ggplot(lolli_df, ggplot2::aes(effect, gene)) +
      ggplot2::geom_segment(ggplot2::aes(x = 0, xend = effect,
                                         yend = gene),
                            colour = cols8[1], linewidth = 0.9) +
      ggplot2::geom_point(size = 2.6, colour = cols8[2]) +
      ggplot2::geom_vline(xintercept = 0, colour = "grey60") +
      theme + ggplot2::labs(title = "Lollipop plot", y = NULL),

    beeswarm = ggplot2::ggplot(box_df, ggplot2::aes(group, value,
                                                    colour = group)) +
      ggplot2::geom_jitter(width = 0.22, size = 1.1, alpha = 0.8) +
      ggplot2::scale_colour_manual(values = cols8) +
      theme + ggplot2::theme(legend.position = "none") +
      ggplot2::labs(title = "Beeswarm / strip plot", x = NULL),

    slope = ggplot2::ggplot(
      slope_df, ggplot2::aes(time, value, group = subject,
                             colour = subject)) +
      ggplot2::geom_line(linewidth = 0.8) +
      ggplot2::geom_point(size = 2) +
      ggplot2::scale_colour_manual(values = cols8) +
      theme + ggplot2::theme(legend.position = "none") +
      ggplot2::labs(title = "Paired slope plot", x = NULL),

    genome_track = ggplot2::ggplot(
      track_df, ggplot2::aes(position, signal)) +
      ggplot2::geom_area(fill = cols8[1], alpha = 0.75) +
      ggplot2::geom_line(colour = cols8[2], linewidth = 0.5) +
      theme + ggplot2::labs(title = "Genome track (signal)",
                            x = "Genomic position (kb)", y = "Signal"),
    alluvial = ggplot2::ggplot() +
      ggplot2::geom_polygon(
        data = alluvial_ribbons,
        ggplot2::aes(x = x, y = y, group = id, fill = fill),
        alpha = 0.55) +
      ggplot2::geom_rect(
        data = alluvial_nodes,
        ggplot2::aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax,
                     fill = fill)) +
      ggplot2::scale_fill_identity() +
      ggplot2::scale_x_continuous(
        breaks = c(1, 3, 5),
        labels = c("Baseline", "Treatment", "Outcome")) +
      theme + ggplot2::labs(title = "Alluvial plot", x = NULL, y = NULL) +
      ggplot2::theme(axis.text.y = ggplot2::element_blank(),
                     axis.ticks.y = ggplot2::element_blank()),

    sankey = ggplot2::ggplot() +
      ggplot2::geom_polygon(
        data = sankey_ribbons,
        ggplot2::aes(x = x, y = y, group = id, fill = fill),
        alpha = 0.5) +
      ggplot2::scale_fill_identity() +
      theme + ggplot2::labs(title = "Sankey diagram", x = NULL, y = NULL) +
      ggplot2::theme(axis.text = ggplot2::element_blank(),
                     axis.ticks = ggplot2::element_blank()),

    venn = ggplot2::ggplot() +
      ggplot2::geom_polygon(
        data = venn_df,
        ggplot2::aes(x = x, y = y, group = fill, fill = fill),
        alpha = 0.55) +
      ggplot2::scale_fill_identity() +
      ggplot2::coord_equal() +
      theme + ggplot2::labs(title = "Venn diagram", x = NULL, y = NULL) +
      ggplot2::theme(axis.text = ggplot2::element_blank(),
                     axis.ticks = ggplot2::element_blank()),
    upset = ggplot2::ggplot() +
      ggplot2::geom_rect(
        data = upset_bars,
        ggplot2::aes(xmin = x - 0.32, xmax = x + 0.32,
                     ymin = ymin, ymax = ymax, fill = fill)) +
      ggplot2::geom_text(
        data = upset_bars,
        ggplot2::aes(x = x, y = ymax + 0.18, label = size), size = 3) +
      ggplot2::geom_segment(
        data = upset_links,
        ggplot2::aes(x = x, xend = x, y = y, yend = yend),
        colour = cols8[1], linewidth = 1) +
      ggplot2::geom_point(
        data = upset_dots,
        ggplot2::aes(x = x, y = y, fill = fill),
        shape = 21, size = 4, colour = "white") +
      ggplot2::scale_fill_identity() +
      ggplot2::scale_x_continuous(breaks = NULL) +
      ggplot2::scale_y_continuous(
        breaks = 4:1, labels = upset_sets,
        limits = c(0.4, max(upset_bars$ymax) + 0.8)) +
      theme + ggplot2::labs(title = "UpSet plot (set intersections)",
                            x = NULL, y = NULL),

    chord = ggplot2::ggplot() +
      ggplot2::geom_polygon(
        data = chord_ribbons,
        ggplot2::aes(x = x, y = y, group = id, fill = fill),
        alpha = 0.55) +
      ggplot2::geom_polygon(
        data = chord_sectors,
        ggplot2::aes(x = x, y = y, group = id, fill = fill)) +
      ggplot2::scale_fill_identity() +
      ggplot2::coord_equal() +
      theme + ggplot2::labs(title = "Circos / chord diagram",
                            x = NULL, y = NULL) +
      ggplot2::theme(axis.text = ggplot2::element_blank(),
                     axis.ticks = ggplot2::element_blank())
  )

  if (identical(plots, "all")) return(all_plots)
  unknown <- setdiff(plots, names(all_plots))
  if (length(unknown)) {
    stop("Unknown plots: ", paste(unknown, collapse = ", "),
         ". Available: ", paste(names(all_plots), collapse = ", "),
         call. = FALSE)
  }
  all_plots[plots]
}

#' Names of example plots in the gallery
#' @return Character vector of plot names.
#' @export
gallery_plot_names <- function() {
  c("boxplot", "violin", "composition", "timecourse", "pca", "umap",
    "volcano", "ma_plot", "heatmap", "dot_plot", "enrichment",
    "kaplan_meier", "forest", "manhattan", "roc", "lollipop",
    "beeswarm", "slope", "genome_track", "alluvial", "sankey",
    "venn", "upset", "chord")
}
