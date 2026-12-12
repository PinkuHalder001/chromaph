# CMYK values for a palette (for print)

Converts palette colours from RGB to CMYK for print figures. Some bright
RGB colours print slightly duller in CMYK; always proof.

## Usage

``` r
chromaph_cmyk(palette = "okabe_ito")
```

## Arguments

- palette:

  Palette name, see
  [`list_palettes`](https://PinkuHalder001.github.io/chromaph/reference/list_palettes.md).

## Value

A data frame with hex, C, M, Y, K columns (percentages).

## Examples

``` r
chromaph_cmyk("nature")
#>       hex   C  M   Y   K
#> 1 #0072B2 100 36   0  30
#> 2 #E69F00   0 31 100  10
#> 3 #009E73 100  0  27  38
#> 4 #D55E00   0 56 100  16
#> 5 #CC79A7   0 41  18  20
#> 6 #56B4E9  63 23   0   9
#> 7 #F0E442   0  5  72   6
#> 8 #000000   0  0   0 100
```
