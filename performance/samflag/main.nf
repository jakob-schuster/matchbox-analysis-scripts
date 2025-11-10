process matchbox {
    publishDir "generated/matchbox", mode: "copy"
    executor "slurm"
    memory "32 GB"
    cpus 32
    
    input:
    path readsBam

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    hyperfine -r 3 "matchbox -s ${projectDir}/script.mb ${readsBam} -t 32" --export-csv ${timeCsv}
    """
}

process samtools {
    publishDir "generated/samtools", mode: "copy"
    executor "slurm"
    memory "32 GB"
    cpus 32

    input:
    path readsBam

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    hyperfine -r 3 "samtools view -f 4 ${readsBam} > out.sam" --export-csv ${timeCsv}
    """
}

workflow {
    sample = file("../data/PCB109_10M.bam")

    matchbox(sample)
    samtools(sample)
}