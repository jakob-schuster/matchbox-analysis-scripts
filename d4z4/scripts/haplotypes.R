
make_table <- function(filename) {
  library(dplyr)
  
  table <- read.csv(filename, header = FALSE) |>
    rename(id = V1, haplotype = V2, spanning = V3, repeats = V4, fancy_repeats = V5) |>
    tibble()
  
  return(table)
}

plot <- function(table, title, subtitle, axis_title) {
  library(ggplot2)
  library(cowplot)
  
  plot <- table |> 
    ggplot(aes(x = factor(haplotype), y=repeats, colour=factor(haplotype))) + 
    geom_point(position = position_jitter(width=0.2, height=0), size = 3, alpha = 0.6, colour = "orange") +
    labs(
      x = "",
      y = axis_title,
      colour = "Spanning read",
      title = title,
      subtitle = subtitle
    ) +
    lims(y = c(0, 50)) +
    theme_cowplot() +
    scale_x_discrete()
  
  return(plot)
}

library(patchwork)
library(dplyr)

length_17706 <- make_table("generated/matchbox/17706_length.csv") |> mutate(sample = "FSHD1 (17706)")
length_HG02185 <- make_table("generated/matchbox/HG02185_length.csv") |> mutate(sample = "Non-pathogenic (HG02185)")

length_patch <- 
  (length_HG02185 |> plot("Non-pathogenic (HG02185)", "4q: A 26RU, B 12RU; 10q: A 21RU, A 24RU", "Number of D4Z4 repeats")) |
  (length_17706 |> plot("FSHD1 (17706)", "4q: A 1RU, A 15RU, A 40RU; 10q: A 6RU, A 14RU", "Number of D4Z4 repeats"))
  
match_17706 <- make_table("generated/matchbox/17706_match.csv") |> mutate(sample = "FSHD1 (17706)")
match_HG02185 <- make_table("generated/matchbox/HG02185_match.csv") |> mutate(sample = "Non-pathogenic (HG02185)")

match_patch <- 
  (match_HG02185 |> plot("Non-pathogenic (HG02185)", "4q: A 26RU, B 12RU; 10q: A 21RU, A 24RU", "Number of D4Z4 repeats")) |
  (match_17706 |> plot("FSHD1 (17706)", "4q: A 1RU, A 15RU, A 40RU; 10q: A 6RU, A 14RU", "Number of D4Z4 repeats"))

