process haplotypeLength {
    publishDir "generated/matchbox", mode: 'copy'
    executor 'slurm'
    memory '32 GB'
    cpus 32

    input:
    val dataset
    file haplotypeMb

    output:
    path outCsv
    
    script:
    outCsv = "${dataset.name}_length.csv"
    """
    matchbox -s ${haplotypeMb} -t 32 -e 0.3 -m one-best ${dataset.reads} -a "out='${dataset.name}_length.csv'"
    """
}

process haplotypeMatch {
    publishDir "generated/matchbox", mode: 'copy'
    executor 'slurm'
    memory '32 GB'
    cpus 32

    input:
    val dataset
    file haplotypeMb

    output:
    path outCsv
    
    script:
    outCsv = "${dataset.name}_match.csv"
    """
    matchbox -s ${haplotypeMb} -t 32 -e 0.3 -m one-best ${dataset.reads} -a "out='${dataset.name}_match.csv', count_error=0.2"
    """
}

workflow {
    datasets = channel.of(
        [name: "17706", reads: file(projectDir / "data" / "17706_FSHD1_Cas9.fq.gz")],
        [name: "HG02185", reads: file(projectDir / "data" / "HG02185_4q_10q.fq.gz")]
    )

    haplotypeLengthMb = file(projectDir / "scripts" / "haplotype_length.mb")
    haplotypeMatchMb = file(projectDir / "scripts" / "haplotype_match.mb")

    haplotypeLength(datasets, haplotypeLengthMb)
    haplotypeMatch(datasets, haplotypeMatchMb)
}