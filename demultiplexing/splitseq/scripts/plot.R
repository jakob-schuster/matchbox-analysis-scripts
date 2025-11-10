make_table <- function() {
  library(dplyr)
  library(tidyr)
  
  splitpipe_counts <- read.csv("generated/matchbox/LR-splitpipe.csv") |> tibble() |> rename(barcode = value, splitpipe = count)
  matchbox_counts <- read.csv("generated/matchbox/matchbox.csv") |> tibble() |> rename(barcode = value, matchbox = count)
  outer_joined_counts <- full_join(splitpipe_counts, matchbox_counts, by = join_by(barcode)) |> complete(fill=list(splitpipe = 0, matchbox = 0))
  
  return(outer_joined_counts)
}

make_plot <- function(table) {
  library(ggplot2)
  library(cowplot)
  library(scales)
  
  plot <- table |> ggplot(aes(x = matchbox, y = splitpipe)) + 
    geom_point(alpha = 0.1) + 
    scale_x_log10(oob = scales::squish_infinite) +
    scale_y_log10(oob = scales::squish_infinite) +
    labs(
      x = "Number of reads assigned by matchbox",
      y = "Number of reads assigned by LR-splitpipe"
    ) +
    annotate(
      "text", x = 2, y = 50000, 
      label = sprintf("R^2 = %s", round(summarise(table, r_squared = cor(matchbox, splitpipe)^2), digits = 3))
    ) +
    theme_cowplot()
  
  return(plot)
}

library(ggplot2)
make_table() |>
  make_plot() |>
  ggsave(width = 6, height = 6, units = "in", file = "scatter.png")