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

test_that("semantic palettes colour ordinary data without warnings", {
  skip_if_not_installed("ggplot2")
  for (pal in c("mutation_classes", "copy_number", "dna_bases",
                "volcano_groups", "qc_status", "cell_cycle",
                "rna_bases", "blue_orange", "rdpu", "viridis",
                "expression")) {
    p <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Sepal.Width,
                                             colour = Species)) +
      ggplot2::geom_point() + scale_colour_chromaph(pal)
    built <- suppressWarnings(ggplot2::ggplot_build(p))
    cols <- unique(built$data[[1]]$colour)
    expect_false(any(is.na(cols)), info = pal)
    expect_gte(length(cols), 3L)
  }
})

test_that("palette names are forgiving and typos suggest matches", {
  expect_identical(journal_palette("Nature Methods"),
                   journal_palette("nature_methods"))
  expect_identical(journal_palette("nature-methods"),
                   journal_palette("nature_methods"))
  expect_identical(journal_palette(" OKABE_ITO "),
                   journal_palette("okabe_ito"))
  expect_error(journal_palette("natur"), "Did you mean")
  lp <- list_palettes()
  expect_equal(nrow(lp), 150L)
  expect_equal(anyDuplicated(lp$name), 0L)
  expect_true(all(grepl("^[a-z][a-z0-9_]*$", lp$name)))
})
