process matchbox {
    publishDir "generated/matchbox", mode: "copy"
    executor "slurm"
    memory "32 GB"
    cpus 32
    
    input:
    path readsFqGz
    path grepMb

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    hyperfine -r 3 "matchbox -s ${grepMb} ${readsFqGz} -e 0.2 -m one-best -t 64" --export-csv ${timeCsv}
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
    hyperfine -r 3 "seqkit grep -p TTTCTGTTGGTGCTGATATTGCTGGG ${readsFqGz} -s -m 5 > out.fq" --export-csv ${timeCsv}
    """
}

process flexiplex {
    publishDir "generated/flexiplex", mode: "copy"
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
    hyperfine -r 3 "flexiplex -i false -x TTTCTGTTGGTGCTGATATTGCTGGG -f 5 -p 32 ${readsFqGz} > out.fq" --export-csv ${timeCsv}
    """
}

process splitcode {
    publishDir "generated/splitcode", mode: "copy"
    executor "slurm"
    memory "64 GB"
    cpus 32

    input:
    path readsFqGz

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    hyperfine -r 3 "splitcode -t 32 -i primer,revprimer -b TTTCTGTTGGTGCTGATATTGCTGGG,CCCAGCAATATCAGCACCAACAGAAA --groups g1,g1 --minFindsG g1:1 -d 5:5:5,5:5:5 ${readsFqGz} -o out.fq" --export-csv ${timeCsv}
    """
}
workflow {
    sample = file("../data/PCB109_10M.fq.gz")
    grepMb = file(projectDir / "script.mb")

    matchbox(sample, grepMb)
    seqkit(sample)
    flexiplex(sample)
    splitcode(sample)
}