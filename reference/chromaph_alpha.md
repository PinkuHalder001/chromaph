# Control colour opacity (alpha) of a palette

Returns palette colours with an alpha channel, for overlapping points in
UMAP, volcano and scatter plots.

## Usage

``` r
chromaph_alpha(palette = "okabe_ito", alpha = 0.8, n = NULL)
```

## Arguments

- palette:

  Palette name, see
  [`list_palettes`](https://PinkuHalder001.github.io/chromaph/reference/list_palettes.md).

- alpha:

  Opacity between 0 (transparent) and 1 (opaque); single value or one
  per colour.

- n:

  Optional number of colours, as in
  [`journal_palette`](https://PinkuHalder001.github.io/chromaph/reference/journal_palette.md).

## Value

Character vector of 8-digit hex colours (`#RRGGBBAA`).

## Examples

``` r
chromaph_alpha("nature", 0.6)
#> [1] "#0072B299" "#E69F0099" "#009E7399" "#D55E0099" "#CC79A799" "#56B4E999"
#> [7] "#F0E44299" "#00000099"
chromaph_alpha("volcano_groups", c(0.9, 0.9, 0.3))
#> [1] "#D55E00E6" "#0072B2E6" "#BDBDBD4C"
```
