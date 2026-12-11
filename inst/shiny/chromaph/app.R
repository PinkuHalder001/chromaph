# ChromapH app: serves the exact final preview interface, unchanged.
# All interaction (palette selection, plot recolouring, builder, CMYK,
# export) is handled by the embedded preview page itself.
library(shiny)

ui <- htmlTemplate("preview.html")
server <- function(input, output, session) {}

shinyApp(ui, server)
