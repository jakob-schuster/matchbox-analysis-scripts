process splitpipe {
    publishDir "generated/splitpipe", mode: 'copy'

    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path readsFqGz
    path demultiplexPy

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    hyperfine -r 3 "python3 ${demultiplexPy} all -f ${readsFqGz} -o splitpipe -k WT -c v2 -t 32 --max_linker_dist 1000 --chunksize 10000" --export-csv ${timeCsv}
    """
}

process matchbox {
    publishDir "generated/matchbox", mode: 'copy'

    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path readsFqGz
    path demultiplexMb

    output:
    path timeCsv
    
    script:
    timeCsv = "time.csv"
    """
    hyperfine -r 3 "matchbox -s ${demultiplexMb} -e 0.2 ${readsFqGz} -t 32 -m one-best > bcs_headless.tsv" --export-csv ${timeCsv}
    """
}

workflow {
    readsFqGz = file("../data/splitseq_10M.fq.gz")
    demultiplexPy = file("tools/LR-splitpipe/LR-splitpipe/demultiplex.py")
    demultiplexMb = file("script.mb")

    // splitpipe(readsFqGz, demultiplexPy)
    matchbox(readsFqGz, demultiplexMb)
}