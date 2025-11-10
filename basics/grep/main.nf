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
  path grepMb
  path readsFq
  val errorRate

  output:
  path outCsv

  script:
  name = "${errorRate}_unique"
  outCsv = "${name}.csv"
  """
  matchbox -s ${grepMb} -e ${errorRate} -a "name='${name}'" ${readsFq} -m all-best
  """
}

workflow {
  errorRates = channel.of(0.05,0.1,0.15,0.2,0.25,0.3,0.35,0.4,0.45,0.5)
  readsFq = file(projectDir / "data" / "reads.fq.gz")
  // subset1MFq = subset1M(readsFq)
  subset1MFq = file(projectDir / "generated" / "seqtk" / "reads_1M.fq")

  grepMb = file(projectDir / "scripts" / "grep_unique.mb")
  matchbox(grepMb, subset1MFq, errorRates)
}
