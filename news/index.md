# Changelog

## chromaph 0.6.4

- CRAN resubmission fixes requested by the CRAN team: single-quoted
  ‘ggplot2’ as a software name in the DESCRIPTION, and replaced relative
  file links in the README (CONTRIBUTING.md, CODE_OF_CONDUCT.md,
  LICENSE.md) with full URLs so no invalid file URIs remain.

## chromaph 0.6.3

- Fixed a regression in the forgiving-name code: the pattern `"[\\s-]+"`
  matches a literal “s” in R’s default regex engine, so every palette
  whose name contains “s” (e.g. `fluorescence`, `scrna_clusters`,
  `nature_methods`) errored as unknown. Now uses `"[[:space:]-]+"`, with
  a regression test that every listed palette name resolves to itself.

- Fixed semantic palettes (`mutation_classes`, `copy_number`,
  `dna_bases`, …) warning “No shared levels found” and dropping colours
  when used with ordinary data whose levels do not match the palette
  names.
  [`scale_colour_chromaph()`](https://PinkuHalder001.github.io/chromaph/reference/scale_colour_journal.md)
  /
  [`scale_fill_chromaph()`](https://PinkuHalder001.github.io/chromaph/reference/scale_colour_journal.md)
  now colour groups in order by default; use `named = TRUE` for exact
  name matching.

- Palette names are forgiving everywhere: case, spaces and hyphens are
  normalised (`"Nature Methods"` = `"nature-methods"` =
  `"nature_methods"`), and typos error with closest matches suggested.

- Sequential/diverging palettes (e.g. `rdpu`, `viridis`) no longer error
  with “Discrete value supplied to a continuous scale” on group data:
  every palette now works discretely by default (sampled evenly), and
  `discrete = FALSE` gives the continuous gradient for heatmaps.

## chromaph 0.6.0

- Palette collection expanded to 150 palettes, 83 of them
  colourblind-friendly, 31 with a full 10 colours: ColorBrewer sets,
  more journals (Nature Methods, Cell Reports, Immunity, Genome Biology,
  Nucleic Acids Research, Bioinformatics, Nature Genetics, Nature
  Medicine, Science Advances, Lancet Oncology, JAMA Oncology),
  nature-inspired and bioinformatics collections.
- New
  [`chromaph_alpha()`](https://PinkuHalder001.github.io/chromaph/reference/chromaph_alpha.md)
  and
  [`add_alpha()`](https://PinkuHalder001.github.io/chromaph/reference/add_alpha.md)
  for colour opacity.
- New
  [`chromaph_cmyk()`](https://PinkuHalder001.github.io/chromaph/reference/chromaph_cmyk.md)
  for CMYK print values.
- Standalone HTML preview: Journal/Palette/Plot sections, colourblind
  and strict no-red-plus-green filters, plot categories, deuteranopia
  plot preview, opacity slider, click-to-copy hex/R/ Python/ggplot2
  codes, CMYK section, build-your-own palette with live colourblind
  checking and plot preview, Adobe .ase and GIMP .gpl export, search by
  contained colour, palette of the day, dark mode, user guide and
  disclaimer.

## chromaph 0.4.3

- Plot gallery extended to 24 types: UpSet and circos/chord added, in
  the package, the Shiny app and the standalone HTML preview.

## chromaph 0.4.2

- Plot gallery extended to 22 types: alluvial, Sankey and Venn added
  (lollipop was already included), in both the package and the
  standalone HTML preview.

- Palette audit against published sources: Okabe-Ito and Paul Tol
  bright/vibrant verified exact; Tol muted verified as the same colour
  set.

- Fixed `fluorescence` (cyan too close to magenta under deuteranopia)
  and `pnas` (two blues too close) after CVD simulation audit.

- Beautiful README with palette preview image; MIT licence throughout.

## chromaph 0.4.1

Expert bug-check, step 2 (adversarial audit):

- Fixed
  [`scale_fill_chromaph()`](https://PinkuHalder001.github.io/chromaph/reference/scale_colour_journal.md)
  /
  [`scale_fill_phue()`](https://PinkuHalder001.github.io/chromaph/reference/scale_colour_journal.md)
  silently acting as colour scales, so fill plots used ggplot2 default
  colours.
- Semantic palettes (`dna_bases`, `volcano_groups`, …) now map by name
  in scales and
  [`assign_colours()`](https://PinkuHalder001.github.io/chromaph/reference/assign_colours.md),
  not by factor order.
- [`plot_gallery()`](https://PinkuHalder001.github.io/chromaph/reference/plot_gallery.md)
  no longer disturbs the user’s RNG, and its volcano / heatmap demos now
  use the selected palette instead of fixed colours.
- `recommend_palette(colourblind = TRUE)` returns only colourblind-
  friendly palettes; `science` is no longer claimed friendly
  (red+green).
- [`figure_checklist()`](https://PinkuHalder001.github.io/chromaph/reference/figure_checklist.md)
  warns when a palette has fewer colours than groups;
  [`best_subset()`](https://PinkuHalder001.github.io/chromaph/reference/best_subset.md)
  errors instead of returning too few colours.
- [`plot_volcano()`](https://PinkuHalder001.github.io/chromaph/reference/plot_volcano.md)
  drops NA p-values (filtered DESeq2 rows) with a warning and labels
  only significant genes.
- Shiny: accessibility preview shows exactly the selected/exported
  colours; the optimised fallback for too many groups is now labelled.

## chromaph 0.4.0

- Renamed to ChromapH (*chroma* + pH).
- Expert tools:
  [`optimise_palette()`](https://PinkuHalder001.github.io/chromaph/reference/optimise_palette.md),
  [`best_subset()`](https://PinkuHalder001.github.io/chromaph/reference/best_subset.md),
  [`assign_colours()`](https://PinkuHalder001.github.io/chromaph/reference/assign_colours.md),
  [`check_contrast()`](https://PinkuHalder001.github.io/chromaph/reference/check_contrast.md)
  and
  [`figure_checklist()`](https://PinkuHalder001.github.io/chromaph/reference/figure_checklist.md).
- [`plot_gallery()`](https://PinkuHalder001.github.io/chromaph/reference/plot_gallery.md)
  with 19 high-impact journal plot types.
- Redesigned Shiny app:
  [`run_chromaph_app()`](https://PinkuHalder001.github.io/chromaph/reference/run_chromaph_app.md).

## chromaph 0.3.0

- Interactive Shiny palette explorer.

## chromaph 0.2.0

- Nature-inspired and bioinformatics palette collections (63 palettes).

## chromaph 0.1.0

- First release: journal-style and colourblind-friendly palettes,
  ggplot2 scales, themes, CVD simulation and journal-sized export.
