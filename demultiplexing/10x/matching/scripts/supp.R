make_table <- function(programs, error_rates) {
  library(dplyr)
  library(readr)
  library(tidyr)
  
  tab <- tibble(program = character(), error_rate = numeric(), incorrect = numeric(), correct = numeric())
  reads <- 499676
  
  for (program in programs) {
    for (error_rate in error_rates) {
      t <- read_csv(sprintf("generated/supp_%s/%s_%s.csv", program, program, error_rate)) |>
        mutate(count = count / reads) |>
        pivot_wider(names_from = value, values_from = count) |>
        mutate(program = program, error_rate = error_rate) |>
        rename(incorrect = `FALSE`, correct = `TRUE`)
      
      tab <- union(tab, t)
    }
  }
  return(tab)
}


rename_table <- function(table) {
  library(dplyr)
  
  return(table |>
           mutate(program = case_when(
             program == "blaze" ~ "BLAZE",
             program == "flexiplex" ~ "Flexiplex",
             program == "sctagger" ~ "scTagger",
             program == "matchbox" ~ "matchbox",
             program == "splitcode" ~ "splitcode",
           )))
}


make_plot <- function(table) {
  library(ggplot2)
  library(cowplot)
  
  #colors <- c("#BF4F26FF", "#D9AA1EFF",  "#024873FF")
  #colors <- c("#A00E00FF", "#A2A637FF", "#0086A8FF", "#132B69FF")
  colors <- c("#DD4124FF","#ED8B00FF", "#024873FF")
  
  p <- table |> ggplot(aes(x = incorrect, y = correct, color = factor(program, levels=c("matchbox","Flexiplex","splitcode")), shape = factor(error_rate), group = factor(program))) + 
    geom_line(linewidth = 1) +
    geom_point(size = 4) +
    scale_color_manual(values = colors) +
    scale_shape_manual(values = c(18,16,17,15)) +
    theme_cowplot() +
    lims(
      y = c(0, 1),
      x = c(0,0.2)
    ) +
    labs(
      color = "Program",
      shape = "Error rate",
      group = "Error rate",
      x = "Fraction of reads with incorrect barcodes",
      y = "Fraction of reads with correct barcodes"
    ) +
    theme(legend.position = c(0.05, 0.85),legend.box = "horizontal")
  
  return(p)
}

make_table(c("matchbox", "flexiplex", "splitcode"), c(0,1,2,3)) |> rename_table() |> make_plot()
