make_table <- function(cell_lines, days) {
  library(dplyr)
  
  table <- tibble(cell_line = character(), substitution = character(), barcode = character(), type = character(), day = numeric(), rep1_mean = numeric(), rep2_mean = numeric(), ave_mean = numeric())
  for (cell_line in cell_lines) {
    for (day in days) {
      rep1 <- read.csv(sprintf("generated/matchbox/counts/%s_%s_1.csv", cell_line, day)) |> 
        tibble() |> rename(rep2_mean = mean)
      rep2 <- read.csv(sprintf("generated/matchbox/counts/%s_%s_2.csv", cell_line, day)) |> 
        tibble() |> rename(rep1_mean = mean)
      
      rep_ave <- inner_join(rep1, rep2, by=join_by(barcode  == barcode)) |> 
        rename(type = type.x, substitution = substitution.x) |> 
        select(type, barcode, substitution, rep1_mean, rep2_mean) |> 
        mutate(ave_mean = (rep1_mean + rep2_mean) / 2, cell_line = cell_line, day = day)
      
      table <- union(table, rep_ave)
    }
  }
  return(table)
}

scatter_plot <- function(table) {
  library(ggplot2)
  library(cowplot)
  library(ggExtra)
  
  plot <- table |> filter(day == 28) |> ggplot(aes(x = rep1_mean, y = rep2_mean, colour = cell_line,)) + 
    geom_point() + theme_cowplot() +
    labs(
      x = "Percentage of reads with precise edit in replicate 1 at day 28",
      y = "Percentage of reads with precise edit in replicate 2 at day 28",
      colour = "Cell line"
    ) + 
    ggtitle("+5 G>H across cell lines") +
    theme(legend.position = "bottom") +
    lims(y = c(0, 1), x=c(0,1))
    
  
  ggMarginal(plot, type = "density", groupFill = TRUE)
}

box_plot <- function(table) {
  library(ggplot2)
  library(cowplot)
  library(ggh4x)
  
  table |> filter(case_when(substitution == "G>C" ~ TRUE, substitution == "G>T" ~ TRUE, substitution == "G>A" ~ TRUE, .default = FALSE)) |> 
    ggplot(aes(x = cell_line, alpha = substitution, fill = cell_line, y = ave_mean)) + geom_boxplot(outlier.alpha = 0.5) +
    facet_nested_wrap(~ day, nest_line = element_line(linetype = 1), strip.position = "bottom") +
    theme_cowplot() +
    guides(alpha = guide_legend(override.aes = aes(fill = "black"))) +
    theme(strip.placement="outside", strip.background = element_blank(), legend.position = c(0.05, 0.9),legend.box = "horizontal") +
    lims(y = c(0, 1)) +
    labs(x = "Days (post transduction)", y= "Percentage of reads with precise edit", fill = "Cell line", alpha = "Substitution") +
    ggtitle("+5 G>H across cell lines")
}

#make_table(c("PEmax", "PEmaxKO"), c(7, 28)) |> box_plot()

make_table(c("PEmax", "PEmaxKO"), c(28)) |> scatter_plot()