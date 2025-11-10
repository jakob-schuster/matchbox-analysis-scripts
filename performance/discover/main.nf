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
    matchbox_fun() {
        matchbox -s ${projectDir}/discover.mb -e 0 -t 32 ${readsFqGz} 
    }

    export -f matchbox_fun
    hyperfine -r 3 --shell=bash matchbox_fun --export-csv ${timeCsv}
    """
}

process blaze {
    publishDir "generated/blaze", mode: "copy"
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

    blaze_fun() {
        blaze ${readsFqGz} --threads=32 --expect-cells=850 --no-demultiplexing
        mv whitelist.csv filtered.tsv
    }

    export -f blaze_fun
    hyperfine -r 3 --shell=bash blaze_fun --export-csv ${timeCsv}
    """
}


process sctagger {
    publishDir "generated/sctagger", mode: "copy"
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
    sctagger_fun() {
        scTagger.py extract_lr_bc -t1 -r ${readsFqGz} -o "lr_output.tsv.gz" -z
        pigz -d lr_output.tsv.gz

        scTagger.py extract_sr_bc_from_lr -i lr_output.tsv -wl ${projectDir}/10x_barcode_set.csv -o "sr_output.tsv.gz"
        pigz -dc sr_output.tsv.gz > discovered.tsv

        # flexiplex-filter -u 1000 -w ${projectDir}/10x_barcode_set.csv -o filtered.tsv discovered.tsv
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
    
    """
    flexiplex_fun() {
        flexiplex -f0 -p 32 ${readsFqGz} > my_barcode_list.txt
        # flexiplex-filter --whitelist ${projectDir}/10x_barcode_set.csv --outfile filtered_barcodes.txt flexiplex_barcodes_counts.txt
    }

    export -f flexiplex_fun
    hyperfine -r 3 "pigz -dc ${readsFqGz} | flexiplex -f0 -p 32 | pigz -c > out.fq.gz" --export-csv ${timeCsv}
    """
}

process splitcode {
    publishDir "generated/splitcode", mode: "copy"
    executor "slurm"
    memory "32 GB"
    cpus 32
    
    input:
    path readsFqGz
    file splitcodeTxt

    output:
    path timeCsv

    script:
    timeCsv = "time.csv"
    
    """
    hyperfine -r 3 "splitcode -c ${splitcodeTxt} -t 32 ${readsFqGz} -o out.fq --empty-remove" --export-csv ${timeCsv}
    """
}

workflow {
    sample = file("../data/scmixology2_10M.fq.gz")

    matchbox(sample)
    blaze(sample)
    sctagger(sample)
    flexiplex(sample)
    splitcode(sample, file(projectDir / "splitcode.txt"))
}
