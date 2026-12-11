\name{add_alpha}
\alias{add_alpha}
\title{Add opacity to any colours}
\usage{add_alpha(colours, alpha = 0.8)}
\arguments{
\item{colours}{Character vector of hex colours.}
\item{alpha}{Opacity between 0 and 1; single value or one per colour.}
}
\value{Character vector of 8-digit hex colours (\code{#RRGGBBAA}).}
\description{Add opacity to any colours.}
\examples{add_alpha(c("#0072B2", "#D55E00"), 0.5)}
