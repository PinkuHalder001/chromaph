\name{chromaph_cmyk}
\alias{chromaph_cmyk}
\title{CMYK values for a palette (for print)}
\usage{chromaph_cmyk(palette = "okabe_ito")}
\arguments{\item{palette}{Palette name, see \code{\link{list_palettes}}.}}
\value{A data frame with hex, C, M, Y, K columns (percentages).}
\description{Converts palette colours from RGB to CMYK for print figures. Some bright RGB colours print slightly duller in CMYK; always proof.}
\examples{chromaph_cmyk("nature")}
