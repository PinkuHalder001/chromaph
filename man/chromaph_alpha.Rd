\name{chromaph_alpha}
\alias{chromaph_alpha}
\title{Control colour opacity (alpha) of a palette}
\usage{chromaph_alpha(palette = "okabe_ito", alpha = 0.8, n = NULL)}
\arguments{
\item{palette}{Palette name, see \code{\link{list_palettes}}.}
\item{alpha}{Opacity between 0 (transparent) and 1 (opaque); single value or one per colour.}
\item{n}{Optional number of colours, as in \code{\link{journal_palette}}.}
}
\value{Character vector of 8-digit hex colours (\code{#RRGGBBAA}).}
\description{Returns palette colours with an alpha channel, for overlapping points in UMAP, volcano and scatter plots.}
\examples{
chromaph_alpha("nature", 0.6)
chromaph_alpha("volcano_groups", c(0.9, 0.9, 0.3))
}
