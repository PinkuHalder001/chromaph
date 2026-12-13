# ChromapH <img src="man/figures/logo.png" align="right" height="150" alt="ChromapH logo" />

<!-- badges: start -->
[![R-CMD-check](https://github.com/PinkuHalder001/chromaph/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/PinkuHalder001/chromaph/actions/workflows/R-CMD-check.yaml)
[![pkgdown](https://github.com/PinkuHalder001/chromaph/actions/workflows/pkgdown.yaml/badge.svg)](https://github.com/PinkuHalder001/chromaph/actions/workflows/pkgdown.yaml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

**ChromapH** (*chroma*, colour + **pH**) — publication colours for
bioinformaticians.

Choosing colours for a high-impact journal figure is harder than it looks:
reviewers include colourblind readers, journals ban red/green coding,
clusters outnumber every fixed palette, and the same cell type must keep
the same colour in every panel. ChromapH solves all of that in one R
package: **150 curated palettes** — journal styles, nature-inspired,
bioinformatics and colourblind-friendly — with drop-in ggplot2 scales,
colour-vision-deficiency simulation, palette optimisation for many groups,
a 24-plot-type gallery, and an interactive Shiny app.

![All 150 ChromapH palettes](man/figures/palettes.png)

![Sample graphs coloured with ChromapH](man/figures/sample-graphs.png)

## ✨ Features

- 🎨 **150 palettes** in four collections (see below)
- 👁️ **Colourblind-first**: Okabe–Ito, Paul Tol, viridis/cividis, CVD
  simulation (deuteranopia, protanopia, tritanopia, greyscale) and
  distinguishability scoring
- 🧬 **Bioinformatics-ready**: 32-colour single-cell clusters, spatial
  domains, microbiome, DNA/RNA bases, COSMIC-style mutation classes,
  cell cycle, copy number, volcano groups, expression, methylation,
  pseudotime
- 🌿 **Nature-inspired**: coral reef, rainforest, autumn leaves, cherry
  blossom, aurora, ocean depths, peacock, botanical and more
- 📰 **Journal styles**: Nature, Science, Cell, The Lancet, NEJM, JAMA,
  BMJ, PNAS, PLOS, eLife, Nature Methods, Cell Reports, Immunity,
  Genome Biology, Nucleic Acids Research, Bioinformatics and more —
  curated to each journal's figure style and accessibility rules
- 🔢 **Many groups?** `optimise_palette(28)` generates maximally
  distinguishable colours, optimised perceptually and under deuteranopia
- 🎯 **Best subset**: `best_subset("okabe_ito", 4)` picks the most
  separable combination for your exact group count
- 🔒 **Consistent colours**: `assign_colours()` fixes a group→colour
  mapping to reuse in every figure of a paper
- ✅ **Pre-submission checklist**: `figure_checklist()` flags colourblind
  confusion, greyscale collapse, low contrast and red/green pairing
- 🖼️ **Plot gallery**: see any palette in 24 journal plot types before
  you commit
- 🖱️ **Interactive Shiny app**: browse, preview, check and export
  palettes with no code
- 📐 **Journal-sized export**: save at exact single/double column width
  so fonts never rescale
- 🐍 **Cross-language export**: palette as CSV, R code or Python/matplotlib
- 🖨️ **CMYK print values**: `chromaph_cmyk("nature")` for Illustrator/InDesign
- 💧 **Opacity control**: `chromaph_alpha("nature", 0.6)` for dense
  UMAP/volcano points
- 🌐 **No-install web preview**: [interactive preview](https://PinkuHalder001.github.io/chromaph/preview.html) — all 150
  palettes with click-to-copy hex codes, build-your-own palette with live
  colourblind checking, .ase/.gpl export, user guide and disclaimer;
  the same interface runs in R via `run_chromaph_app()`

## 📦 Installation

```r
# install.packages("remotes")
remotes::install_github("PinkuHalder001/chromaph")
```

## 🚀 Quick start

```r
library(chromaph)
library(ggplot2)

# Browse
list_palettes()
list_palettes(colourblind = TRUE)
palette_gallery(colourblind = TRUE)

# One line colours your whole figure
ggplot(df, aes(treatment, expression, fill = treatment)) +
  geom_boxplot() +
  scale_fill_chromaph("nature") +
  theme_chromaph()

# Continuous and diverging data
ggplot(df, aes(x, y, fill = value)) +
  geom_tile() +
  scale_fill_chromaph("viridis", discrete = FALSE)          # heatmap / intensity

ggplot(df, aes(x, y, fill = log2fc)) +
  geom_tile() +
  scale_fill_chromaph("blue_white_orange", discrete = FALSE) # fold-change

# Just the hex codes (base R, ComplexHeatmap, Illustrator, ...)
chromaph_palette("cell", 5)
heatmap_colours("expression", 100)         # pheatmap-ready
```

## 🧬 Bioinformatics workflows

```r
# Single-cell: 32 cluster colours + ready-made UMAP plot
plot_embedding(seurat_df, x = "UMAP_1", y = "UMAP_2", group = "cluster")

# Differential expression volcano (DESeq2-style columns)
plot_volcano(res_df, label = "gene")

# More clusters than any palette holds?
cols <- optimise_palette(28)

# Same cell type, same colour, every figure
mapping <- assign_colours(c("T cells", "B cells", "NK cells", "Monocytes"),
                          file = "group_colours.csv")
ggplot(...) + scale_fill_manual(values = mapping)

# Semantic palettes with named colours
chromaph_palette("dna_bases")        # A C G T
chromaph_palette("mutation_classes") # COSMIC-style SNV classes
chromaph_palette("cell_cycle")       # G1 S G2M
```

## 👁️ Colourblind checking

About 1 in 12 men and 1 in 200 women have colour-vision deficiency — in a
room of reviewers, that is usually at least one person. Nature and Cell
Press require colourblind-safe figures and no red/green coding.

```r
preview_palette("nature", cvd = TRUE)  # as CVD readers see it
check_palette("okabe_ito")             # distinguishability scores
simulate_cvd(c("#FF0000", "#00AA00"), "deuteranopia")
figure_checklist("nature", n_groups = 5)  # pre-submission checks
check_contrast("nature")                  # print (white) contrast
check_contrast("nature", background = "#000000")  # slides (black)
```

Recommended defaults:

| Data | Palette |
|---|---|
| 2 groups | `blue_orange` |
| 3–8 groups | `okabe_ito`, `tol_bright`, `nature`, `cell` |
| Many clusters | `scrna_clusters`, or `optimise_palette(n)` |
| Continuous / heatmap | `viridis`, `cividis`, `ocean_depths` |
| Fold-change | `blue_white_orange` |
| Fluorescence channels | `fluorescence` (magenta/green, not red/green) |
| Print greyscale | `greyscale` |

## 🖼️ Plot gallery

See exactly how a palette looks in the plot types used in high-impact
journal bioinformatics figures: boxplot, violin, stacked composition,
time-course, PCA, UMAP, volcano, MA plot, heatmap, marker dot plot,
pathway enrichment, Kaplan–Meier, forest plot, Manhattan plot, ROC
curves, lollipop, beeswarm, paired slope, genome track, alluvial, Sankey, Venn,
UpSet and circos/chord.

```r
gallery <- plot_gallery("coral_reef")
gallery$umap
gallery$volcano
```

## 🖱️ Interactive Shiny app

```r
# install.packages("shiny")
run_chromaph_app()
```

Browse by collection, click swatches to copy hex codes, check colourblind
simulation and the pre-submission checklist, preview all 24 plot types,
generate optimised palettes for many groups, assign fixed colours to your
own group names, and download palettes as CSV or R + Python code.

## 📐 Save at journal size

```r
p <- ggplot(...) + scale_fill_chromaph("cell") + theme_chromaph()
save_journal_figure(p, "figure1.pdf", journal = "cell", width = "double")
```

Column widths included: Nature 89/183 mm, Science 55/175 mm,
Cell 85/174 mm, Lancet/NEJM/JAMA/eLife 85/170 mm, PNAS 87/178 mm,
PLOS 83/173 mm. Always confirm against the journal's current author
guidelines.

## 🎨 Palette collections

**Journal styles** — `nature`, `science`, `cell`, `lancet`, `nejm`,
`jama`, `bmj`, `pnas`, `plos`, `elife`

**Colourblind-friendly** — `okabe_ito`, `tol_bright`, `tol_muted`,
`tol_vibrant`, `blue_orange`, `fluorescence`, `viridis`, `cividis`,
`magma`, `plasma`, `blues`, `teals`, `blue_white_orange`,
`blue_white_red`, `purple_white_orange`, `greyscale`

**Nature-inspired** — `coral_reef`, `rainforest`, `autumn_leaves`,
`cherry_blossom`, `lavender_field`, `alpine_meadow`, `savanna`,
`tide_pool`, `butterfly`, `peacock`, `botanical`, `fungi`, `honeybee`,
`earth_tones`, `ocean_depths`, `glacier`, `aurora`, `sunset`,
`desert_dunes`, `forest_mist`, `volcano`, `berry`

**Bioinformatics** — `scrna_clusters`, `spatial_domains`, `microbiome`,
`pathways`, `chromosomes`, `dna_bases`, `rna_bases`, `mutation_classes`,
`cell_cycle`, `volcano_groups`, `copy_number`, `qc_status`, `expression`,
`methylation`, `pseudotime`

> **Honest note:** most high-impact journals do not publish one official
> palette. They publish *rules* — colourblind-safe colours, no red/green
> combinations, RGB, minimum font sizes. The journal palettes here are
> curated to match each journal's figure style while respecting those
> rules. Palettes marked `colourblind_friendly = FALSE` (Lancet, NEJM,
> JAMA, BMJ) reproduce those journals' traditional colours — run
> `figure_checklist()` before submitting anywhere with accessibility
> requirements.

## ❓ Not sure which palette?

```r
recommend_palette("umap", n_groups = 18)
recommend_palette("volcano")
recommend_palette("nature")
export_palette("coral_reef", "python")  # same colours in matplotlib
```

## 🤝 Contributing

Palette suggestions, bug reports and pull requests are welcome — see
[CONTRIBUTING.md](https://github.com/PinkuHalder001/chromaph/blob/main/CONTRIBUTING.md). Please follow the
[Code of Conduct](https://github.com/PinkuHalder001/chromaph/blob/main/CODE_OF_CONDUCT.md).

## 📚 Citation

If ChromapH helps your figures, please cite it:

```r
citation("chromaph")
```

## 👤 Author

**Pinku Halder** — <pinkuhaldericm@gmail.com> —
[GitHub](https://github.com/PinkuHalder001)

## 📄 Licence

ChromapH is released under the **MIT Licence** — free to use, copy,
modify and distribute, including commercially, with attribution. See
[LICENSE.md](https://github.com/PinkuHalder001/chromaph/blob/main/LICENSE.md) for the full text.

Copyright © 2026 Pinku Halder.

## Disclaimer

ChromapH is an independent, free tool (MIT licence) and is **not
affiliated with, endorsed by, or sponsored by** Nature, Science, Cell
Press, The Lancet, NEJM, JAMA, BMJ, PNAS, PLOS, eLife or any other
journal or publisher named here. Journal names are used only to
describe figure styles.

Most journals do not publish one official colour palette. The journal
palettes in ChromapH are **curated interpretations** of each journal's
published figure style and accessibility guidance, not official
palettes. Always check your target journal's current author guidelines
before submission.

Colourblind-friendliness was assessed by software simulation
(deuteranopia, protanopia, tritanopia) and published colour schemes.
Simulation is an approximation: individual colour vision varies, and
print/screen rendering differs. Final responsibility for figure
accessibility rests with the author.

The software is provided "as is", without warranty of any kind, under
the MIT licence. Palette sources (Okabe–Ito, Paul Tol, ColorBrewer,
viridis and others) remain credited to their original authors.
