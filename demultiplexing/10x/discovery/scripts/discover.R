make_table <- function(datasets, programs) {
  library(dplyr)
  
  full_table <- tibble(dataset = character(), program = character(), barcode = character(), short_read = logical())
  for (dataset in datasets) {
    full_set <- read.csv(sprintf("data/%s_set.csv", dataset))
    
    for (program in programs) {
      single_table <- read.csv(sprintf("generated/%s/%s_filtered.tsv", program, dataset), header = FALSE, sep="\t") |> 
        tibble() |> rename(barcode = V1) |> select(barcode) |>
        mutate(dataset= dataset, program = program, short_read = barcode %in% full_set$seq)
      
      full_table <- union(full_table, single_table)
    }
  }
  
  return(full_table)
}

rename_table <- function(table) {
  library(dplyr)
  
  return(table |> mutate(dataset = case_when(
    dataset == "gridion" ~ "GridION", 
    dataset == "promethion" ~ "PromethION", 
    dataset == "scmixology2" ~ "scmixology2")) |>
    mutate(program = case_when(
      program == "blaze" ~ "BLAZE",
      program == "flexiplex" ~ "Flexiplex",
      program == "sctagger" ~ "scTagger",
      program == "matchbox" ~ "matchbox",
      program == "splitcode" ~ "splitcode",
  )))
}

plot <- function(table) {
  library(ggplot2)
  library(ggh4x)
  library(cowplot)
  
  colors <- c("#BF4F26FF", "#D98825FF", "#D9AA1EFF", "#A2A637FF", "#024873FF")
  
  plot <- table |> ggplot(aes(x = program, fill = factor(program, levels = c("matchbox", "BLAZE", "Flexiplex", "scTagger", "splitcode")), colour = factor(program, levels = c("matchbox", "BLAZE", "Flexiplex", "scTagger", "splitcode")), alpha = short_read)) + 
    geom_bar() + 
    facet_nested_wrap(~factor(dataset, levels = c("scmixology2", "GridION", "PromethION")), nest_line = element_line(linetype = 1), strip.position = "bottom") + 
    theme_cowplot() + 
    scale_x_discrete(limits = c("matchbox", "BLAZE", "Flexiplex", "scTagger", "splitcode")) +
    scale_fill_manual(values = colors) +
    scale_color_manual(values = colors) +
    lims(y = c(0, 1000)) +
    labs(x="",y="Number of cell barcodes found", alpha = "Supported by\nshort reads", colour = "Program", fill="Program") +
    theme(strip.placement="outside", strip.background = element_blank(), legend.position = c(0.05, 0.65),legend.box = "vertical") +
    theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
    guides(alpha = guide_legend(override.aes = aes(color="black", fill="black")))
  
  return(plot)
}

make_table(c("scmixology2", "gridion", "promethion"), c("matchbox", "blaze", "flexiplex", "sctagger", "splitcode")) |> rename_table() |> plot() 
# |> ggsave(filename = "discover.png", height = 8, width = 8, units = "in")
