make_table <- function(programs, error_rates) {
  library(dplyr)
  library(tidyr)
  
  table <- tibble(program = character(), error_rate = numeric(), value = character(), count = numeric())
  reads <- 493348
  
  for (program in programs) {
    for (error_rate in error_rates) {
      single_table <- read.csv(sprintf("generated/matchbox/%s_%s.csv", program, error_rate))
      
      single_table <- single_table |> add_row(value = "unknown", count = reads - sum(single_table$count)) |> 
        rowwise() |> mutate(program = program, error_rate = error_rate, count = count / reads)
      
      table <- union(table, single_table)
    }
  }
  
  return(table)
}

rename_table <- function(table) {
  return(table |> mutate(program = case_when(
    program == "matchbox_simple" ~ "matchbox\n(basic)",
    program == "matchbox_complex" ~ "matchbox\n(complex)",
    .default = program
  )) |> mutate(value = case_when(
    value == "true" ~ "correct",
    value == "false" ~ "incorrect",
    value == "unknown" ~ "not restranded"
  )))
}

make_plot <- function(table) {
  library(ggplot2)
  library(cowplot)
  
  plot <- table |> ggplot(aes(x = factor(program, levels = c("matchbox\n(basic)", "pychopper", "matchbox\n(complex)", "restrander")), y = count, fill = factor(value, levels = c("not restranded", "correct", "incorrect")), label = sprintf("%0.2f", round(count, digits = 2)))) + 
    geom_bar(stat="identity") + geom_label(position = position_stack(vjust = 0.5), colour = "white") + 
    scale_fill_manual(values = c("gray", "#FFA400FF", "#862633FF")) + 
    labs(x = "Program", y = "Proportion of reads", fill = "Correctness") + 
    theme_cowplot() +
    theme(legend.position = c(0.6, 0.76), legend.box = "vertical", legend.background = element_rect(fill = "white", colour = "black"), legend.margin = margin(6, 6, 6, 6))
    # guides(label =guide_legend( theme = theme(), override.aes = aes(alpha = 0)))
  
  return(plot)
}

make_table(c("matchbox_simple", "pychopper", "matchbox_complex", "restrander"), c(0.25)) |> rename_table() |> make_plot()

# export 500 x 500