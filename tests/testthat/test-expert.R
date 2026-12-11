test_that("best_subset returns n colours from the palette", {
  cols <- best_subset("okabe_ito", 4)
  expect_length(cols, 4)
  expect_true(all(cols %in% journal_palette("okabe_ito")))
})

test_that("optimise_palette handles many groups", {
  cols <- optimise_palette(24)
  expect_length(cols, 24)
  expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", cols)))
})

test_that("assign_colours gives a named, stable mapping", {
  mapping <- assign_colours(c("T cells", "B cells", "NK cells"))
  expect_named(mapping, c("T cells", "B cells", "NK cells"))
})

test_that("check_contrast flags yellow on white as risky", {
  out <- check_contrast(c("#F0E442", "#000000"))
  expect_true(out$contrast[2] > out$contrast[1])
})

test_that("figure_checklist warns on red/green", {
  out <- figure_checklist(c("#FF0000", "#00AA00"), n_groups = 2)
  expect_true(any(out$status == "WARN"))
})

test_that("plot gallery builds all plot types", {
  gallery <- plot_gallery("nature", plots = c("boxplot", "umap", "manhattan",
                                              "kaplan_meier", "alluvial",
                                              "sankey", "venn", "upset",
                                              "chord"))
  expect_length(gallery, 9)
  for (p in gallery) {
    expect_s3_class(ggplot2::ggplot_build(p), "ggplot_built")
  }
  expect_error(plot_gallery("nature", "nonsense"), "Unknown plots")
})
