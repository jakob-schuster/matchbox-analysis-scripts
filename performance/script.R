make_table <- function(tasks, programs) {
  library(dplyr)
  library(tidyr)
  
  table <- tibble(task = character(), program = character(), throughput = numeric())
  
  for (task in tasks) {
    for (program in programs) {
      dir <- sprintf("%s/generated/%s", task, program)
      if (dir.exists(dir)) {
        single_table <- read.csv(sprintf("%s/generated/%s/time.csv", task, program)) |>
          tibble() |>
          mutate(task = task, program = program, throughput = 10000000 / mean) |>
          select(task, program, throughput)
        
        table <- union(table, single_table)
      }
    }
  }
  
  return(table |> pivot_wider(names_from = program, values_from = throughput))
}

make_table(
  c("noop", "read_length", "samflag","grep_0","grep", "describe", "trim", "restrand", "discover", "match","match_splitseq"), 
  c("matchbox", "seqkit", "flexiplex", "cutadapt", "restrander", "sctagger", "blaze", "splitcode","samtools","splitpipe")
) |> write.csv("generated/r/stats.csv", quote = FALSE)
