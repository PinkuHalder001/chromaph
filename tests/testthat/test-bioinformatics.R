test_that("nature-inspired palettes exist and return hex", {
  for (nm in c("coral_reef", "rainforest", "autumn_leaves",
               "cherry_blossom", "ocean_depths", "aurora", "sunset")) {
    cols <- journal_palette(nm)
    expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", cols)), info = nm)
  }
})

test_that("single-cell palette supports many clusters", {
  expect_length(journal_palette("scrna_clusters", 25), 25)
})

test_that("named bioinformatics palettes keep names", {
  expect_named(journal_palette("dna_bases"), c("A", "C", "G", "T"))
  expect_named(journal_palette("volcano_groups"), c("Up", "Down", "NS"))
})

test_that("recommend_palette suggests sensible palettes", {
  rec <- recommend_palette("umap", n_groups = 18, colourblind = FALSE)
  expect_true("scrna_clusters" %in% rec$name)
  expect_error(recommend_palette("nonsense"), "Unknown plot_type")
})

test_that("plot_volcano builds", {
  df <- data.frame(log2FoldChange = c(-3, 0.2, 4),
                   padj = c(0.001, 0.8, 0.0001),
                   gene = c("A", "B", "C"))
  p <- plot_volcano(df, label = "gene")
  expect_s3_class(ggplot2::ggplot_build(p), "ggplot_built")
})

test_that("plot_embedding builds", {
  df <- data.frame(UMAP_1 = rnorm(20), UMAP_2 = rnorm(20),
                   cluster = rep(1:4, each = 5))
  p <- plot_embedding(df, group = "cluster")
  expect_s3_class(ggplot2::ggplot_build(p), "ggplot_built")
})

test_that("heatmap_colours works for pheatmap and circlize", {
  expect_length(heatmap_colours("expression", 100), 100)
  ramp <- heatmap_colours("blue_white_orange", breaks = c(-2, 0, 2))
  expect_equal(ramp$breaks, c(-2, 0, 2))
  expect_length(ramp$colours, 3)
})

test_that("export_palette produces python code", {
  out <- capture.output(export_palette("nature", "python"))
  expect_true(grepl("^nature = \\['#", out))
})
