# Getting started with ChromapH

ChromapH helps bioinformaticians choose publication-quality colours:
journal-ready, nature-inspired and colourblind-checked.

``` r

library(chromaph)
library(ggplot2)
```

## Browse palettes

``` r

list_palettes(colourblind = TRUE)
#>                      name        type n_colours colourblind_friendly
#> 1               okabe_ito qualitative         8                 TRUE
#> 2              tol_bright qualitative         7                 TRUE
#> 3               tol_muted qualitative         9                 TRUE
#> 4             tol_vibrant qualitative         7                 TRUE
#> 5             blue_orange qualitative         2                 TRUE
#> 6            fluorescence qualitative         4                 TRUE
#> 7                  nature qualitative         8                 TRUE
#> 8                    cell qualitative         8                 TRUE
#> 9                    pnas qualitative         7                 TRUE
#> 10                   plos qualitative         7                 TRUE
#> 11                  elife qualitative         7                 TRUE
#> 12                viridis  sequential         6                 TRUE
#> 13                cividis  sequential         6                 TRUE
#> 14                  magma  sequential         6                 TRUE
#> 15                 plasma  sequential         6                 TRUE
#> 16                  blues  sequential         5                 TRUE
#> 17                  teals  sequential         5                 TRUE
#> 18      blue_white_orange   diverging         5                 TRUE
#> 19         blue_white_red   diverging         5                 TRUE
#> 20    purple_white_orange   diverging         5                 TRUE
#> 21              greyscale qualitative         5                 TRUE
#> 22           okabe_ito_10 qualitative        10                 TRUE
#> 23           tol_muted_10 qualitative        10                 TRUE
#> 24       cb10_blue_orange qualitative        10                 TRUE
#> 25                 ylgnbu  sequential         8                 TRUE
#> 26                 pubugn  sequential         8                 TRUE
#> 27                   orrd  sequential         8                 TRUE
#> 28                 ylorbr  sequential         8                 TRUE
#> 29                   rdpu  sequential         8                 TRUE
#> 30                   bupu  sequential         8                 TRUE
#> 31                   gnbu  sequential         8                 TRUE
#> 32                   ylgn  sequential         8                 TRUE
#> 33                   puor   diverging        10                 TRUE
#> 34                 rdylbu   diverging        10                 TRUE
#> 35            spectral_cb   diverging        10                 TRUE
#> 36                   rdbu   diverging        10                 TRUE
#> 37        nature_genetics qualitative         8                 TRUE
#> 38        nature_medicine qualitative         8                 TRUE
#> 39       science_advances qualitative         8                 TRUE
#> 40          jama_oncology qualitative         7                 TRUE
#> 41               ocean_10  sequential        10                 TRUE
#> 42             glacier_10  sequential        10                 TRUE
#> 43            pathways_10 qualitative        10                 TRUE
#> 44          expression_10   diverging        10                 TRUE
#> 45         methylation_10  sequential        10                 TRUE
#> 46        survival_groups qualitative         6                 TRUE
#> 47         treatment_arms qualitative         8                 TRUE
#> 48              tide_pool qualitative         8                 TRUE
#> 49           ocean_depths  sequential         5                 TRUE
#> 50                glacier  sequential         6                 TRUE
#> 51           desert_dunes  sequential         5                 TRUE
#> 52            forest_mist  sequential         5                 TRUE
#> 53               pathways qualitative         8                 TRUE
#> 54              dna_bases qualitative         4                 TRUE
#> 55              rna_bases qualitative         4                 TRUE
#> 56             cell_cycle qualitative         3                 TRUE
#> 57         volcano_groups qualitative         3                 TRUE
#> 58            copy_number qualitative         4                 TRUE
#> 59              qc_status qualitative         3                 TRUE
#> 60             expression   diverging         5                 TRUE
#> 61            methylation  sequential         5                 TRUE
#> 62             pseudotime  sequential         6                 TRUE
#> 63              tol_light qualitative         9                 TRUE
#> 64      tol_high_contrast qualitative         4                 TRUE
#> 65    tol_medium_contrast qualitative         6                 TRUE
#> 66                   wong qualitative         8                 TRUE
#> 67                    ibm qualitative         5                 TRUE
#> 68            blue_yellow qualitative         2                 TRUE
#> 69           magenta_teal qualitative         2                 TRUE
#> 70      cividis_diverging   diverging         5                 TRUE
#> 71             brown_blue   diverging         5                 TRUE
#> 72              greys_seq  sequential         5                 TRUE
#> 73         nature_methods qualitative         7                 TRUE
#> 74           cell_reports qualitative         7                 TRUE
#> 75         genome_biology qualitative         7                 TRUE
#> 76 nucleic_acids_research qualitative         6                 TRUE
#> 77 bioinformatics_journal qualitative         7                 TRUE
#> 78                 arctic  sequential         5                 TRUE
#> 79           volcanic_ash  sequential         5                 TRUE
#> 80          drug_response   diverging         5                 TRUE
#> 81             proteomics  sequential         5                 TRUE
#> 82          crispr_screen   diverging         5                 TRUE
#> 83   developmental_stages  sequential         5                 TRUE
#>                                                        source
#> 1                      Okabe & Ito; Wong, Nature Methods 2011
#> 2                               Paul Tol, SRON technical note
#> 3                               Paul Tol, SRON technical note
#> 4                               Paul Tol, SRON technical note
#> 5                  Safest two-group pairing for all CVD types
#> 6    Magenta/green replaces red/green for microscopy channels
#> 7   Nature Portfolio guidance: colourblind-safe, no red/green
#> 8              Cell Press guidance: RGB, never red with green
#> 9                    PNAS style, colourblind-checked ordering
#> 10                   PLOS style, colourblind-checked ordering
#> 11                  eLife style, colourblind-checked ordering
#> 12      Perceptually uniform; heatmaps, expression, intensity
#> 13                     Optimised for colour-vision deficiency
#> 14                       Perceptually uniform, dark to bright
#> 15                                       Perceptually uniform
#> 16                                Single-hue blue, print-safe
#> 17                                Single-hue teal, print-safe
#> 18                        Fold-change / log2FC; white at zero
#> 19             Classic heatmap diverging, colourblind-checked
#> 20                         Diverging alternative to red/green
#> 21 Print-safe greys, at least 20% apart (Cell Press guidance)
#> 22                            Okabe-Ito extended to 10 groups
#> 23                             Tol muted plus grey, 10 groups
#> 24                   10-group blue-orange family, CVD-checked
#> 25                                         ColorBrewer YlGnBu
#> 26                                         ColorBrewer PuBuGn
#> 27                                           ColorBrewer OrRd
#> 28                                         ColorBrewer YlOrBr
#> 29                                           ColorBrewer RdPu
#> 30                                           ColorBrewer BuPu
#> 31                                           ColorBrewer GnBu
#> 32                                           ColorBrewer YlGn
#> 33                                           ColorBrewer PuOr
#> 34                                         ColorBrewer RdYlBu
#> 35                                  ColorBrewer Spectral (10)
#> 36                                           ColorBrewer RdBu
#> 37                                      Nature Genetics style
#> 38                                      Nature Medicine style
#> 39                                     Science Advances style
#> 40                                        JAMA Oncology style
#> 41                             Ocean depths, 10-step gradient
#> 42                                  Glacier, 10-step gradient
#> 43                                   10 pathways, CVD-checked
#> 44                             Expression diverging, 10 steps
#> 45                                 Methylation beta, 10 steps
#> 46                               Survival strata, CVD-checked
#> 47                                Treatment arms, CVD-checked
#> 48     Nature-inspired: rock pools, colourblind-checked order
#> 49                     Nature-inspired: surface to deep ocean
#> 50                               Nature-inspired: glacial ice
#> 51                               Nature-inspired: desert sand
#> 52                              Nature-inspired: misty forest
#> 53         Pathway / gene-set categories, colourblind-checked
#> 54                     DNA bases A/C/G/T, colourblind-checked
#> 55                     RNA bases A/C/G/U, colourblind-checked
#> 56                                 Cell cycle phases G1/S/G2M
#> 57       Differential expression: up / down / not significant
#> 58                                         Copy-number states
#> 59          QC pass / warn / fail without red-green confusion
#> 60                   Gene expression z-scores, blue-white-red
#> 61                            DNA methylation beta values 0-1
#> 62                        Single-cell pseudotime / trajectory
#> 63                                      Paul Tol light scheme
#> 64                              Paul Tol high-contrast scheme
#> 65                            Paul Tol medium-contrast scheme
#> 66                       Wong, Nature Methods 2011 (8-colour)
#> 67                        IBM Design colourblind-safe palette
#> 68                              Safest pairing for tritanopia
#> 69                       Two-group pairing avoiding red/green
#> 70                            Blue-yellow diverging, CVD-safe
#> 71                       ColorBrewer BrBG, print/CVD friendly
#> 72                                 Sequential greys for print
#> 73                           Nature Methods style, Wong-based
#> 74                                         Cell Reports style
#> 75                                       Genome Biology style
#> 76                             NAR style, colourblind-checked
#> 77                                 Bioinformatics (OUP) style
#> 78                                        Arctic ice gradient
#> 79                                       Ash to lava gradient
#> 80                       Drug response, blue-orange diverging
#> 81                                 Protein abundance gradient
#> 82                         CRISPR screen enrichment/depletion
#> 83                               Developmental stage gradient
preview_palette("nature", cvd = TRUE)
```

![](chromaph_files/figure-html/unnamed-chunk-2-1.png)

## Use in ggplot2

``` r

ggplot(mtcars, aes(factor(cyl), mpg, fill = factor(cyl))) +
  geom_boxplot() +
  scale_fill_chromaph("nature") +
  theme_chromaph()
```

![](chromaph_files/figure-html/unnamed-chunk-3-1.png)

## Many groups

``` r

optimise_palette(20)
#>  [1] "#2D70B3" "#FFAA00" "#8C4C3F" "#002BFF" "#16D9C8" "#16D967" "#8C3F73"
#>  [8] "#0080FF" "#CC3311" "#00D4FF" "#16D998" "#00AAFF" "#2D9CB3" "#A7B32D"
#> [15] "#D91677" "#1646D9" "#798C3F" "#2D4EB3" "#7F3F8C" "#FF00AA"
assign_colours(c("T cells", "B cells", "NK cells"))
#>   T cells   B cells  NK cells 
#> "#F0E442" "#332288" "#BBBBBB"
```

## Before you submit

``` r

figure_checklist("nature", n_groups = 5)
#>                                   check status
#> 1 Colourblind separation (deuteranopia)   PASS
#> 2          Greyscale / print separation   WARN
#> 3                     Contrast on white   WARN
#> 4                      Number of groups   PASS
#> 5                     Red/green pairing   PASS
#> 6                    Redundant encoding ADVICE
#> 7            Consistency across figures ADVICE
#>                                                               advice
#> 1            min distance 0.40; aim > 0.25, add shapes/labels if low
#> 2                           min distance 0.09; check a printed proof
#> 3                                           weakest: #F0E442 (1.3:1)
#> 4                       8 or fewer groups is comfortable for readers
#> 5      Nature/Cell Press: never encode meaning by red vs green alone
#> 6 add shape, linetype or direct labels so colour is not the only cue
#> 7  fix group colours once with assign_colours() and reuse everywhere
```

## Interactive app

``` r

run_chromaph_app()
```
