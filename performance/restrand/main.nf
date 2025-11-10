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
    outFq = "out.fq"
    unknownsFq = "unknowns.fq"
    errorRate = 0.2
    """

    matchbox_fun() {
        matchbox -s ${projectDir}/script.mb -e 0.2 ${readsFqGz} -a "
            tso = TTTCTGTTGGTGCTGATATTGCTGGG, 
            rtp = ACTTGCCTGTCGCTCTATCTTCTTTTTTTTTT, 
            out = '${outFq}',
            unknowns_out = '${unknownsFq}',
            name = '${errorRate}'
        " -t 32 -m one-best
    }

    export -f matchbox_fun
    hyperfine -r 3 --shell=bash matchbox_fun --export-csv ${timeCsv}
    """
}

process restrander {
    publishDir "generated/restrander", mode: 'copy'
    // executor 'slurm'
    // memory '32 GB'
    // cpus 32

    input:
    path readsFqGz

    output:
    path timeCsv

    script:
    outFq = "restranded_0.2.fq"
    unknownsFq = "restranded-unknowns_0.2.fq"
    timeCsv = "time.csv"

    """
    hyperfine -r 3 "${projectDir}/tools/restrander ${readsFqGz} ${outFq} ${projectDir}/pcb109_restrander_0.2.json > stats.json" --export-csv ${timeCsv}
    """
}

workflow {
    sample = file("../data/PCB109_10M.fq.gz")

    matchbox(sample)
    restrander(sample)
}
