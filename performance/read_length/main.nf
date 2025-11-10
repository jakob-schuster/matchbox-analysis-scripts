process matchbox {
    publishDir "generated/matchbox", mode: "copy"
    executor "slurm"
    memory "32 GB"
    cpus 32

    input:
    path readsFqGz

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    hyperfine -r 3 "matchbox -s ${projectDir}/script.mb ${readsFqGz}" --export-csv ${timeCsv}
    """
}

process seqkit {
    publishDir "generated/seqkit", mode: "copy"
    executor "slurm"
    memory "32 GB"
    cpus 32
    
    input:
    path readsFqGz

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    hyperfine -r 3 "seqkit stat ${readsFqGz}" --export-csv ${timeCsv}
    """
}

workflow {
    sample = file("../data/PCB109_10M.fq.gz")

    matchbox(sample)
    seqkit(sample)
}