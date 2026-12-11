test_that("scale_fill_chromaph is a fill scale, not a colour scale", {
  df <- data.frame(x = c("a", "b"), y = 1:2)
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, fill = x)) +
    ggplot2::geom_col() + scale_fill_chromaph("nature")
  fills <- ggplot2::ggplot_build(p)$data[[1]]$fill
  expect_true(all(fills %in% journal_palette("nature")))
})

test_that("semantic palettes map by name, not factor order", {
  df <- data.frame(base = factor(c("T", "A", "G", "C")), y = 1:4)
  p <- ggplot2::ggplot(df, ggplot2::aes(base, y, fill = base)) +
    ggplot2::geom_col() + scale_fill_chromaph("dna_bases")
  built <- ggplot2::ggplot_build(p)$data[[1]]
  # x positions follow factor levels A,C,G,T
  expect_equal(built$fill[order(built$x)],
               unname(journal_palette("dna_bases")[c("A", "C", "G", "T")]))
  expect_equal(assign_colours(c("T", "A"), "dna_bases"),
               c(T = "#D55E00", A = "#009E73"))
})

test_that("plot_gallery does not disturb the user's RNG", {
  set.seed(42); expected <- runif(1)
  set.seed(42); invisible(plot_gallery("nature", plots = "boxplot"))
  expect_equal(runif(1), expected)
})

test_that("recommend_palette(colourblind = TRUE) returns only friendly palettes", {
  for (pt in c("microbiome", "spatial", "nature", "umap")) {
    rec <- recommend_palette(pt, n_groups = 6)
    expect_true(all(rec$colourblind_friendly), info = pt)
  }
})

test_that("figure_checklist warns when palette has too few colours", {
  out <- figure_checklist("blue_orange", n_groups = 5)
  expect_true(any(out$check == "Number of groups" & out$status == "WARN"))
})

test_that("best_subset refuses more colours than the palette holds", {
  expect_error(best_subset("blue_orange", 5), "only 2 colours")
  expect_error(best_subset("okabe_ito", 2.5), "whole number")
})

test_that("assign_colours drops NA/blank groups", {
  expect_named(assign_colours(c("A cells", NA, "", "B cells")),
               c("A cells", "B cells"))
})

test_that("plot_volcano drops NA padj with a warning and labels only hits", {
  df <- data.frame(log2FoldChange = c(3, -3, 0.1),
                   padj = c(NA, 0.001, 0.9), gene = c("A", "B", "C"))
  expect_warning(p <- plot_volcano(df, label = "gene"), "dropped")
  expect_s3_class(ggplot2::ggplot_build(p), "ggplot_built")
  expect_error(plot_volcano(df[, 1:2], label = "gene"), "not in")
})

test_that("unknown journal/type inputs error instead of silently passing", {
  expect_error(theme_journal("not_a_journal"), "Unknown journal")
  expect_error(list_palettes(type = "nonsense"), "must be")
  expect_error(optimise_palette(5, lightness_range = c(90, 10)),
               "lightness_range")
})

test_that("science palette is not claimed colourblind-friendly (red+green)", {
  lp <- list_palettes()
  expect_false(lp$colourblind_friendly[lp$name == "science"])
})
