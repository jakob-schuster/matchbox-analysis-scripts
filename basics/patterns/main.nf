process subset1M {
  executor 'slurm'
  memory '64 GB'
  cpus 32

  input:
  path readsFqGz

  output:
  path reads1MFqGz

  script:
  reads1MFq = "reads_1M.fq"
  reads1MFqGz = "${reads1MFq}.gz"
  """
  seqtk sample ${readsFqGz} 1000000 > ${reads1MFq}
  pigz ${reads1MFq}
  """
}

process matchbox {
  publishDir "generated/matchbox"
  executor 'slurm'
  memory '64 GB'
  cpus 32

  input:
  path describeMb
  path readsFq

  output:
  path outCsv

  script:
  outCsv = "patterns.csv"
  """
  matchbox -s ${describeMb} ${readsFq}
  """
}

workflow {
  readsFq = file(projectDir / "data" / "reads.fq.gz")
  subset1MFq = file(projectDir / "generated" / "seqtk" / "reads_1M.fq")

  describeMb = file(projectDir / "scripts" / "describe.mb")
  matchbox(describeMb, subset1MFq)
}
