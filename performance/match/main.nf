process matchbox {
    publishDir "generated/matchbox", mode: "copy"
    executor "slurm"
    memory "32 GB"
    cpus 32
    
    input:
    path readsFqGz
    file barcodesCsv
    file demultiplexMb

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    cp ${barcodesCsv} barcodes.csv

    hyperfine -r 3 --shell=bash "matchbox -s ${demultiplexMb} -t 32 -e 0.125 -m one-best ${readsFqGz}" --export-csv ${timeCsv}
    """
}

process sctagger {
    publishDir "generated/sctagger", mode: "copy"
    executor "slurm"
    memory "128 GB"
    cpus 32
    
    input:
    path readsFqGz

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    barcodesCsv = "${projectDir}/scmixology2_set.csv"
    
    """
    sctagger_fun() {
        # behead CSV because sctagger isn't expecting header
        xan behead ${barcodesCsv} > barcodes_headless.csv
        
        scTagger.py extract_lr_bc -r ${readsFqGz} -t 32 -o temp.out.gz -z
        pigz -d temp.out.gz
        scTagger.py match_trie -mr 2 -lr temp.out -sr barcodes_headless.csv -t 32 -o out.txt
    }

    export -f sctagger_fun
    hyperfine -r 3 --shell=bash sctagger_fun --export-csv ${timeCsv}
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
    barcodesCsv = "${projectDir}/barcodes.csv"
    
    """
    flexiplex_fun() {
        pigz -cd ${readsFqGz} | flexiplex -d 10x3v3 -e 2 -k ${barcodesCsv} -p 32 | pigz -c > demultiplexed.fq.gz
    }

    export -f flexiplex_fun
    hyperfine -r 3 --shell=bash flexiplex_fun --export-csv ${timeCsv}
    """
}

process splitcode {
    publishDir "generated/splitcode", mode: "copy"
    executor "slurm"
    memory "64 GB"
    cpus 32
    
    input:
    path readsFqGz
    file barcodesCsv

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    """
    echo "group   id tag  distance    minFindsG   maxFindsG   next
    prims   primer  CTACACGACGCTCTTCCGATCT  3:3:3    1   1   {barcode}0-0
    bc  barcode barcodes.txt    2:2:2   1   1" > splitcode.txt

    # make the forward and reverse barcode files
    xan behead ${barcodesCsv} > barcodes.txt

    # run splitcode
    hyperfine -r 3 "splitcode -c splitcode.txt -t 32 -o out.fq --mod-names --seq-names ${readsFqGz}" --export-csv ${timeCsv}
    """
}

workflow {
    sample = file("../data/scmixology2_10M.fq.gz")

    matchbox(sample, file(projectDir / "scmixology2_set.csv"), file(projectDir / "demultiplex.mb"))
    // sctagger(sample)
    // flexiplex(sample)
    // splitcode(sample, file("${projectDir}/scmixology2_set.csv"))
}
