# Add opacity to any colours

Add opacity to any colours.

## Usage

``` r
add_alpha(colours, alpha = 0.8)
```

## Arguments

- colours:

  Character vector of hex colours.

- alpha:

  Opacity between 0 and 1; single value or one per colour.

## Value

Character vector of 8-digit hex colours (`#RRGGBBAA`).

## Examples

``` r
add_alpha(c("#0072B2", "#D55E00"), 0.5)
#> [1] "#0072B280" "#D55E0080"
```
