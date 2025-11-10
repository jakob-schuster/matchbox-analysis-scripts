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
    hyperfine -r 3 "matchbox -s ${projectDir}/script.mb ${readsFqGz} -e 0.1 -m one-best -t 32" --export-csv ${timeCsv}
    """
}

process cutadapt {
    publishDir "generated/cutadapt", mode: "copy"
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
    hyperfine -r 3 "cutadapt --rc -e 0.1 -a TTTCTGTTGGTGCTGATATTGCTGGG -g AAAAAAAAAAGAAGATAGAGCGACAGGCAAGT -n 2 --action trim ${readsFqGz} -o grepped.fq -j 32" --export-csv ${timeCsv}
    """
}

workflow {
    sample = file("../data/PCB109_10M.fq.gz")

    matchbox(sample)
    cutadapt(sample)
}