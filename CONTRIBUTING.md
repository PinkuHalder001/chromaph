# Contributing to ChromapH

Thank you for helping researchers make better figures!

## Suggest a palette

Open an issue with: palette name, hex colours, source/inspiration,
whether it is colourblind-friendly, and an example plot if possible.

## Report a bug

Open an issue with a minimal reproducible example (`reprex::reprex()`),
your R version and
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html).

## Pull requests

1.  Fork the repository and create a branch.
2.  Add tests in `tests/testthat/` for new behaviour.
3.  Run `devtools::document()`, `devtools::test()` and
    `devtools::check()`.
4.  Update `NEWS.md`.
