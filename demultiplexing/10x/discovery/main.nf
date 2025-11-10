process blaze {
    publishDir "generated/blaze", mode: "copy"
    executor 'slurm'
    memory '32 GB'
    cpus 32

    input:
    val dataset

    output:
    path filteredTsv

    script:
    filteredTsv = "${dataset.name}_filtered.tsv"

    """
    blaze ${dataset.reads} --threads=32 --expect-cells=${dataset.cells} --no-demultiplexing
    mv whitelist.csv filtered.tsv
    """
}

process matchbox {
    publishDir "generated/matchbox", mode: "copy"
    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    val dataset
    file discoverMb
    file csvToTsvMb
    file barcodeSetCsv

    output:
    path filteredTsv

    script:
    filteredTsv = "${dataset.name}_filtered.tsv"

    """
    matchbox -s ${discoverMb} -a "out='discovered'" -e 0 -t 32 ${dataset.reads}
    matchbox -s ${csvToTsvMb} -t 32 discovered.csv > discovered.tsv
    flexiplex-filter -u 1000 -w ${barcodeSetCsv} -o ${dataset.name}_filtered.tsv discovered.tsv
    """
}

process flexiplex {
    publishDir "generated/flexiplex", mode: "copy"
    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    val dataset
    path barcodeSetCsv

    output:
    path filteredTsv

    script:
    filteredTsv = "${dataset.name}_filtered.tsv"

    """
    pigz -dc ${dataset.reads} | flexiplex -f 0 -p 32 > my_barcode_list.tsv
    flexiplex-filter --whitelist ${barcodeSetCsv} --outfile ${dataset.name}_filtered.tsv flexiplex_barcodes_counts.txt
    """
}

process scTagger {
    publishDir "generated/scTagger", mode: "copy"
    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    val dataset
    file barcodeSetCsv

    output:
    path filteredTsv

    script:
    filteredTsv = "${dataset.name}_filtered.tsv"

    """
    scTagger.py extract_lr_bc -t1 -r ${dataset.reads} -o "lr_output.tsv.gz"
    pigz -dc lr_output.tsv.gz > lr_output.tsv
    scTagger.py extract_sr_bc_from_lr -i "lr_output.tsv" -wl ${barcodeSetCsv} -o "discovered.tsv.gz"
    pigz -dc discovered.tsv.gz > discovered.tsv
    flexiplex-filter --whitelist ${barcodeSetCsv} --outfile ${dataset.name}_filtered.tsv discovered.tsv
    """
}

process splitcode {
    publishDir "generated/splitcode", mode: "copy"
    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    val dataset
    file splitcodeTxt
    file barcodeSetCsv

    output:
    path filteredTsv

    script:
    filteredTsv = "${dataset.name}_filtered.tsv"
    """
    splitcode -c ${splitcodeTxt} -t 32 ${dataset.reads} -o out.fq --empty-remove
    matchbox -r "read.seq.count!(name='count')" bc.fastq -t 32
    matchbox -r "'{read.value}\t{read.count}'.stdout!()" -t 32 count.csv > discovered.tsv
    flexiplex-filter -u 1000 -w ${barcodeSetCsv} -o ${dataset.name}_filtered.tsv discovered.tsv
    """
}

workflow {
    datasets = channel.of(
        [ name: "scmixology2", reads: file(projectDir / "data" / "LR_sc-RNA-seq_SCMIXOLOGY2_pass.fastq.gz"), cells: 200 ],
        [ name: "gridion", reads: file(projectDir / "data" / "ERR9958134.fastq.gz"), cells: 850 ],
        [ name: "promethion", reads: file(projectDir / "data" / "ERR9958135.fastq.gz"), cells: 850 ],
    )

    barcodeSetCsv = file(projectDir / "data" / "10x_barcode_set.csv")

    discoverMb = file(projectDir / "scripts" / "discover.mb")
    csvToTsvMb = file(projectDir / "scripts" / "csv_to_tsv.mb")

    // blaze(datasets)
    // flexiplex(datasets, barcodeSetCsv)
    // matchbox(datasets, discoverMb, csvToTsvMb, barcodeSetCsv)
    // scTagger(datasets, barcodeSetCsv)
    splitcode(datasets, file(projectDir / "scripts" / "splitcode.txt"), barcodeSetCsv)
}