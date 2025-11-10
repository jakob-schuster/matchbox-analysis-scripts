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
    hyperfine -r 3 "matchbox -s ${grepMb} ${readsFqGz} -m one-best -t 32" --export-csv ${timeCsv}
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
    hyperfine -r 3 "seqkit grep -p TTTCTGTTGGTGCTGATATTGCTGGG ${readsFqGz} -s -m 0 > out.fq" --export-csv ${timeCsv}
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
    hyperfine -r 3 "pigz -dc ${readsFqGz} | flexiplex -i false -x TTTCTGTTGGTGCTGATATTGCTGGG -f 0 -p 32 > out.fq" --export-csv ${timeCsv}
    """
}

process splitcode {
    publishDir "generated/splitcode", mode: "copy"
    executor "slurm"
    memory "128 GB"
    cpus 32

    input:
    path readsFqGz

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    hyperfine -r 3 "splitcode -t 32 -i primer,revprimer -b TTTCTGTTGGTGCTGATATTGCTGGG,CCCAGCAATATCAGCACCAACAGAAA --groups g1,g1 --minFindsG g1:1 -d 0:0:0,0:0:0 ${readsFqGz} -o out.fq" --export-csv ${timeCsv}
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