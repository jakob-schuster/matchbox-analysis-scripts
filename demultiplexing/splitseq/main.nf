process splitpipe {
    publishDir "generated/LR-splitpipe", mode: 'copy'

    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path readsFqGz
    path demultiplexPy

    output:
    path outTsv

    script:
    outTsv = "bcs.tsv"
    """
    python3 ${demultiplexPy} all -f ${readsFqGz} -o splitpipe -k WT -c v2 -t 32 --max_linker_dist 1000 --chunksize 10000
    mv splitpipe_bcs.tsv ${outTsv}
    """
}

process matchbox {
    publishDir "generated/matchbox", mode: 'copy'

    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path readsFqGz

    file demultiplexMb

    output:
    path outTsv

    script:
    outTsv = "matchbox_bcs.tsv"
    """
    matchbox -s ${demultiplexMb} -e 0.2 ${readsFqGz} -t 32 -m one-best > bcs_headless.tsv
    xan rename read_name,bc1,bc2,bc3,umi bcs_headless.tsv -n -o ${outTsv}
    """
}

process count {
    publishDir "generated/matchbox", mode: 'copy'

    input:
    val dataset

    output:
    path countsCsv

    script:
    countsCsv = "${dataset.name}.csv"
    """
    matchbox --run "count!('{read.bc1}-{read.bc2}-{read.bc3}', name='${dataset.name}')" ${dataset.readsTsv}
    """
}

workflow {
    readsFqGz = file(projectDir / "data" / "SRR13948564.fastq.gz")
    demultiplexPy = file(projectDir / "data" / "LR-splitpipe" / "LR-splitpipe" / "demultiplex.py")
    demultiplexMb = file(projectDir / "scripts" / "demultiplex_linkers_tsv.mb")

    splitpipeTsv = splitpipe(readsFqGz, demultiplexPy)
    matchboxTsv = matchbox(readsFqGz, demultiplexMb).map { r -> [name: "matchbox", readsTsv: r] }

    count(splitpipeTsv.concat(matchboxTsv))
}