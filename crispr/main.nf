process makeDir {
    executor 'slurm'
    memory '16 GB'
    cpus 16

    publishDir 'results', mode: 'copy'

    input:
        val row
    
    output:
        path output_path

    script:
        output_path = "${row.cell}/${row.day}/${row.replicate}"
    """
    # make parent directories as needed
    mkdir -p $output_path
    cd $output_path

    module load sra-toolkit
    fasterq-dump --threads 16 ${row.accession}
    """
}

process makeSample {
    publishDir 'generated/seqtk', mode: 'copy'

    executor 'slurm'
    memory '16 GB'
    cpus 16

    input:
    val cellLineDayReplicate

    output:
    path sampleFq

    script:
    cellLine = cellLineDayReplicate[0]
    day = cellLineDayReplicate[1]
    replicate = cellLineDayReplicate[2]

    sampleFq = "${cellLine}_${day}_${replicate}.fq"
    """
    ${projectDir}/tools/seqtk sample -s 0 ${projectDir}/data/${cellLine}/${day}/${replicate}/reads.fq 1000000 > ${sampleFq}
    """
}

process analyse {
    publishDir 'generated/matchbox', mode: 'copy'

    executor 'slurm'
    memory '16 GB'
    cpus 32

    input:
    val sample
    file refsCsv
    file quantifyEditsMb

    output:
    path outCsv

    script:
    outCsv = "${sample.cellLine}_${sample.day}_${sample.replicate}.csv"
    """
    matchbox ${sample.reads} -s ${quantifyEditsMb} -t 32 -a "guides='${refsCsv}'"
    xan join barcode ${refsCsv} name stats.csv | xan select type,barcode,substitution,mean > ${outCsv}
    """
}

workflow {
    cellLines = Channel.of("PEmax", "PEmaxKO")
    days = Channel.of("7", "14", "21", "28")
    replicates = Channel.of("1", "2")
    
    samples = cellLines.combine(days).combine(replicates)
        .map { cellLine, day, replicate -> [ 
            cellLine: cellLine, 
            day: day, 
            replicate: replicate, 
            reads: file(projectDir / "data" / cellLine / day / replicate / "reads.fq.gz") 
        ] }

    refsCsv = file(projectDir / "refs.csv")
    quantifyEditsMb = file(projectDir / "scripts" / "quantify_edits.mb")
    //sampleFqs = makeSample(cellLinesDaysReplicates)
    outCsvs = analyse(samples, refsCsv, quantifyEditsMb)

    //samples_ch = Channel.fromPath(params.sample_csv)
    //    .splitCsv(header: true)
    //    .view { csv -> csv }
    //paths = makeDir(samples_ch)
    //paths.view { path -> path }
}
