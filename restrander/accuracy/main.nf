process align {
    publishDir "generated/minimap2", mode: 'copy'
    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path reads
    path reference

    output:
    path alignedReads

    script:
    alignedReads = 'aligned.sam'
    """
    minimap2 -ax splice:hq -o ${alignedReads} ${reference} ${reads} -t 32
    """
}

process annotate {
    executor 'slurm'
    memory '64 GB'
    cpus 32
    
    input:
    path alignedSam
    file annotateMb

    output:
    path annotatedFq

    script:
    annotatedFq = "annotated.fq"
    """
    matchbox -s ${annotateMb} -a "out='${annotatedFq}'" -t 32 ${alignedSam}
    """
}

process restrander {
    publishDir "generated/restrander", mode: 'copy'

    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path alignedReads
    path restrander
    file configJson

    output:
    path outFq

    script:
    outFq = "restranded.fq"
    unknownsFq = "restranded-unknowns.fq"
    """
    ${restrander} ${alignedReads} ${outFq} ${configJson} > stats.json
    """
}


process matchboxComplex {
    publishDir "generated/matchbox_complex", mode: 'copy'
    
    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path alignedReads
    file restrandComplexMb

    output:
    path outFq

    script:
    outFq = "restranded.fq"
    unknownsFq = "restranded-unknowns.fq"
    errorRate = 0.25
    """
    matchbox -s ${restrandComplexMb} -e ${errorRate} ${alignedReads} -a "
        tso = TTTCTGTTGGTGCTGATATTGCTGGG, 
        rtp = ACTTGCCTGTCGCTCTATCTTCTTTTTTTTTT, 
        out = '${outFq}',
        unknowns_out = '${unknownsFq}',
        name = '${errorRate}'
    " -t 16 -m all-best
    """
}


process matchboxBasic {
    publishDir "generated/matchbox_basic", mode: 'copy'
    
    executor 'slurm'
    memory '16 GB'
    cpus 32

    input:
    path alignedReads
    file restrandBasicMb

    output:
    path outFq

    script:
    outFq = "restranded.fq"
    unknownsFq = "restranded-unknowns.fq"
    errorRate = 0.25
    """
    matchbox -s ${restrandBasicMb} -e ${errorRate} ${alignedReads} -a "
        tso = TTTCTGTTGGTGCTGATATTGCTGGG, 
        rtp = ACTTGCCTGTCGCTCTATCTTCTTTTTTTTTT, 
        out = '${outFq}',
        unknowns_out = '${unknownsFq}',
        name = '${errorRate}'
    " -t 32 -m one-best
    """
}

process pychopper {
    publishDir "generated/pychopper", mode: 'copy'

    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path alignedReads
    
    output:
    path outFq
    
    script:
    outFq = "restranded.fq"
    """
    pychopper -m edlib -t 32 ${alignedReads}
    """
}

process compare {
    publishDir "generated/matchbox", mode: 'copy'

    executor 'slurm'
    memory '16 GB'
    cpus 32

    input:
    val dataset
    file compareMb

    output:
    path outputCsv

    script:
    outputName = "${dataset.name}"
    outputCsv = "${outputName}.csv"
    """
    matchbox -s ${compareMb} ${dataset.file} -a "name = '${outputName}'" -t 32
    """
}

workflow {
    // PCB109 PCR-cDNA reads
    readsFq = file(projectDir / "data" / "reads.fq.gz")
    sequinsReference = file(projectDir / "data" / "rnasequin_sequences_2.4.fa")

    alignedReadsSam = align(readsFq, sequinsReference)

    annotateMb = file(projectDir / "scripts" / "annotate.mb")
    annotatedReadsFq = annotate(alignedReadsSam, annotateMb)

    restrandBasicMb = file(projectDir / "scripts" / "restrand_basic.mb")
    restrandComplexMb = file(projectDir / "scripts" / "restrand_complex.mb")
    restranderConfigJson = file(projectDir / "scripts" / "config.json")
    restrander = file(projectDir / "data" / "restrander")

    errorRate = 0.25
    
    // restrand with each program
    matchboxBasicFq = matchboxBasic(annotatedReadsFq, restrandBasicMb).map { path -> [ name: "matchbox_basic", file: path ]}
    matchboxComplexFq = matchboxComplex(annotatedReadsFq, restrandComplexMb).map { path -> [ name: "matchbox_complex", file: path ]}
    restranderFq = restrander(annotatedReadsFq, restrander, restranderConfigJson).map { path -> [ name: "restrander", file: path ]}
    pychopperFq = pychopper(annotatedReadsFq).map { path -> [ name: "pychopper", file: path ]}

    restranded = matchboxBasicFq.concat(matchboxComplexFq, restranderFq, pychopperFq).view()

    compareMb = file(projectDir / "scripts" / "compare.mb")
    compare(restranded, compareMb)
}
