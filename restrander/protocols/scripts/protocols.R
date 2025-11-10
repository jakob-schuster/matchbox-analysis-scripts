make_table <- function(datasets, programs) {
  library(dplyr)
  
  table <- tibble(dataset = character(), program = character(), value = character(), count = numeric())
  
  for (dataset in datasets) {
    for (program in programs) {
      single_table <- read.csv(sprintf("generated/%s/%s.csv", program, dataset)) |>
        tibble() |> mutate(dataset = dataset, program = program)
      
      total <- (single_table |> filter(value == "+"))$count + 
        (single_table |> filter(value == "-"))$count + 
        (single_table |> filter(value == "?"))$count
      
      
      total <- single_table$count |> sum() / 2
      
      forward_prop <- (single_table |> filter(value == "+"))$count / total
      reverse_prop <- (single_table |> filter(value == "-"))$count / total
      #unknown_prop <- ((single_table |> filter(value == "?"))$count - (single_table |> filter(value == "tso-tso artefact"))$count - (single_table |> filter(value == "rtp-rtp artefact"))$count) / total
      unknown_prop <- (single_table |> filter(value == "?"))$count / total
      tso_tso_prop <- (single_table |> filter(value == "tso-tso artefact"))$count / total
      rtp_rtp_prop <- (single_table |> filter(value == "rtp-rtp artefact"))$count / total
      
      table <- table |> add_row(dataset = dataset, program = program, value = "forward", count = forward_prop) |>
        add_row(dataset = dataset, program = program, value = "reverse", count = reverse_prop) |>
        add_row(dataset = dataset, program = program, value = "not restranded", count = unknown_prop) |>
        add_row(dataset = dataset, program = program, value = "tso-tso artefact", count = tso_tso_prop) |>
        add_row(dataset = dataset, program = program, value = "rtp-rtp artefact", count = rtp_rtp_prop)
    }
  }
  
  # rename
  return(table)
}

rename_table <- function(table) {
  
  return(table |> rowwise() |> mutate(program = case_when(
    program == "matchbox_complex" ~ "matchbox\n(complex)",
    .default = program,
  )))
}

make_plot <- function(table) {
  library(ggplot2)
  library(cowplot)
  library(ggh4x)
  
  table |> ggplot(aes(x = program, fill = factor(value, levels = c("not restranded", "forward", "reverse", "tso-tso artefact", "rtp-rtp artefact")), y = count, label = sprintf("%0.2f", round(count, digits = 2)))) + 
    geom_bar(stat = "identity") + 
    facet_nested_wrap(~factor(dataset, levels = c("MSCv2", "NEBNext", "nanoslam", "PCB109")), nest_line = element_line(linetype = 1), strip.position = "top")+ 
    geom_label(position = position_stack(vjust = 0.5), color = "white") +
    theme_cowplot() +
    theme(strip.placement="outside", strip.background = element_blank()) +
    labs(x = "", y="Proportion of reads in each category", fill = "Read category") +
    scale_fill_manual(values = c("gray", "#D04E59FF", "#2F3D70FF","#BC8E7DFF", "#7C7189FF"))
}

make_table(c("MSCv2", "nanoslam", "NEBNext", "PCB109"), c("matchbox_complex", "restrander")) |> rename_table() |> make_plot()

ggsave(filename="protocols.svg", units = "px", height = 500,)