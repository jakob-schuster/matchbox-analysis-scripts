process matchbox {
    publishDir "generated/matchbox", mode: "copy"
    executor "slurm"
    memory "32 GB"
    cpus 32
    
    input:
    path readsFqGz
    file scriptMb

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    hyperfine -r 3 "matchbox -s ${scriptMb} ${readsFqGz} -e 0.2 -m one-best" --export-csv ${timeCsv}
    """
}

workflow {
    sample = file("../data/PCB109_10M.fq.gz")
    scriptMb = file(projectDir / "script.mb")

    matchbox(sample, scriptMb)
}