test_that("journal_palette returns hex colours", {
  cols <- journal_palette("nature", 4)
  expect_length(cols, 4)
  expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", cols)))
})

test_that("qualitative palettes refuse too many colours", {
  expect_error(journal_palette("blue_orange", 5), "only 2 colours")
})

test_that("sequential palettes interpolate", {
  expect_length(journal_palette("viridis", 100), 100)
})

test_that("unknown palettes error helpfully", {
  expect_error(journal_palette("not_a_palette"), "list_palettes")
})

test_that("list_palettes filters colourblind palettes", {
  out <- list_palettes(colourblind = TRUE)
  expect_true(all(out$colourblind_friendly))
  expect_true("okabe_ito" %in% out$name)
})

test_that("simulate_cvd keeps length and returns hex", {
  out <- simulate_cvd(c("#FF0000", "#00FF00"), "deuteranopia")
  expect_length(out, 2)
  expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", out)))
})

test_that("check_palette flags red/green as risky under deuteranopia", {
  risky <- check_palette(c("#FF0000", "#00AA00"))
  safe <- check_palette("blue_orange")
  d_risky <- risky$min_distance[risky$vision == "deuteranopia"]
  d_safe <- safe$min_distance[safe$vision == "deuteranopia"]
  expect_lt(d_risky, d_safe)
})

test_that("ggplot scales build", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(factor(cyl), mpg,
                                            fill = factor(cyl))) +
    ggplot2::geom_boxplot() +
    scale_fill_journal("cell") +
    theme_journal("cell")
  expect_s3_class(p, "ggplot")
  expect_s3_class(ggplot2::ggplot_build(p), "ggplot_built")
})
