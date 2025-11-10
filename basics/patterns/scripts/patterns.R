library(dplyr)
library(ggplot2)
library(cowplot)

read.csv("generated/matchbox/patterns.csv") |> tibble() |> 
  filter(count > 1000) |> 
  # filter(count < 250000) |> 
  ggplot(aes(y = reorder(value, count), x = count)) + 
  geom_bar(stat = "identity") +
  theme_minimal_vgrid() +
  labs(y = "Pattern", x = "Number of reads")