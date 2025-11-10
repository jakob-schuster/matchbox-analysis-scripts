process generateBarcodeList {
    publishDir "generated", mode: 'copy'
    
    input:
    path truthCsvGz

    output:
    path barcodesCsv

    script:
    barcodesCsv = "barcodes.csv"
    """
    zcat ${truthCsvGz} | cut -f2 | sort | uniq > ${barcodesCsv}
    """
}

process matchbox { 
    publishDir "generated/matchbox", mode: 'copy'
    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path readsFaGz
    path barcodesCsv
    val editDistance
    file demultiplexMb
    file compareMatchboxMb

    output:
    path outCsv

    script:
    outCsvBase = "matchbox_${editDistance}"
    outCsv = "${outCsvBase}.csv"
    demultiplexedFa = "demultiplexed_${editDistance}.fa"
    errorRate = editDistance / 16
    
    """
    xan rename seq ${barcodesCsv} -n > renamed_barcodes.csv
    matchbox -s ${demultiplexMb} -t 64 -a "barcodes = 'renamed_barcodes.csv', out = '${demultiplexedFa}', primer_error=0.2" -e ${errorRate} -m one-best ${readsFaGz}
    matchbox -s ${compareMatchboxMb} -t 64 -a "out='${outCsvBase}'" -o "." ${demultiplexedFa}
    """
}

process flexiplex {
    publishDir "generated/flexiplex", mode: 'copy'
    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path readsFaGz
    path barcodesCsv
    val editDistance
    file compareFlexiplexMb
    file truthCsv

    output:
    path outCsv

    script:
    outCsvBase = "flexiplex_${editDistance}"
    outCsv = "${outCsvBase}.csv"
    
    """
    pigz -cd ${readsFaGz} | flexiplex -d 10x3v3 -e ${editDistance} -k ${barcodesCsv} -p 32 -n flexiplex > demultiplexed.fa
    pigz demultiplexed.fa
    mv flexiplex_reads_barcodes.txt flexiplex_reads_barcodes.tsv
    xan rename id,barcode L.truth.tsv.gz > truth.csv
    xan join id truth.csv Read flexiplex_reads_barcodes.tsv > joined.csv
    matchbox -r "(read.barcode==read.CellBarcode).count!(name='${outCsvBase}')" joined.csv
    """
}


process sctagger {
    publishDir "generated/sctagger", mode: 'copy'
    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    path readsFaGz
    path barcodesCsv
    val editDistance
    file faToFqMb
    file truthTsv
    file compareSctaggerMb

    output:
    path outCsv

    script:
    outCsvBase = "sctagger_${editDistance}"
    outCsv = "${outCsvBase}.csv"
    """
    # first convert to FASTQ, or sctagger will miss half the reads
    matchbox -s ${faToFqMb} -t 32 ${readsFaGz} -a "out='reads.fq'"

    # behead CSV because sctagger isn't expecting header
    xan behead ${barcodesCsv} > barcodes_headless.csv

    scTagger.py extract_lr_bc -r reads.fq -t 32 -o temp.out.gz
    pigz -d temp.out.gz
    scTagger.py match_trie -mr ${editDistance} -lr temp.out -sr barcodes_headless.csv -t 32 -o out.txt

    # filter out ambiguous matches, as in flexiplex paper
    xan rename id,edit_distance,matches,segment,barcode out.txt -nd "\t" | xan filter "matches==1" | xan select id,barcode > out.csv

    xan rename id,seq -nd "\t" ${truthTsv} > truth.csv
    xan join id out.csv id truth.csv > joined.csv

    matchbox -s ${compareSctaggerMb} -a "out = 'sctagger_${editDistance}'" -o "." joined.csv
    """
}

process splitcode {
    publishDir "generated/splitcode", mode: 'copy'
    executor 'slurm'
    memory '256 GB'
    cpus 32

    input:
    path readsFaGz
    file barcodesCsv
    val editDistance
    file truthTsv
    file preprocessSplitcodeMb
    file compareSplitcodeMb

    output:
    path outCsv

    script:
    outCsvBase = "splitcode_${editDistance}"
    outCsv = "${outCsvBase}.csv"
    """
    # can't get splitcode to work well on reverse reads,
    # so let matchbox help out by restranding first
    matchbox -m one-best -e 0.2 -r "primer = CTACACGACGCTCTTCCGATCT; if read matches {[_ primer _] => read.out!('restranded.fa'), [_ -primer _] => (-read).out!('restranded.fa')}" ${readsFaGz}


    echo "group   id tag  distance    minFindsG   maxFindsG   next
prims   primer  CTACACGACGCTCTTCCGATCT  3:3:3    1   1   {barcode}0-0
bc  barcode barcodes.txt    ${editDistance}:${editDistance}:${editDistance}   1   1" > splitcode.txt

    # make the forward and reverse barcode files
    cp ${barcodesCsv} barcodes.txt

    # run splitcode
    splitcode -c splitcode.txt -t 32 -o out.fq --mod-names --seq-names restranded.fa

    # compare the predicted barcodes against truth
    matchbox -s ${preprocessSplitcodeMb} out.fq | xan rename id,predicted -n > out.csv

    xan rename id,seq -nd "\t" ${truthTsv} > truth.csv
    xan join id out.csv id truth.csv > joined.csv
    matchbox -s ${compareSplitcodeMb} joined.csv -a "out='${outCsvBase}'"
    """
}

process createAnnotatedSubset {
    publishDir "generated/matchbox", mode: "copy"
    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    file readsFaGz
    file truthTsvGz

    output:
    file annotatedFaGz

    script:
    annotatedFaGz = "ebrahimi_subset_annotated.fa.gz"
    """
    xan rename -n "id,barcode" ${truthTsvGz} > ebrahimi_truth.csv
    xan select barcode ebrahimi_truth.csv | xan dedup > ebrahimi_full_set.csv

    xan sample 500 --seed 1 ebrahimi_full_set.csv > ebrahimi_500_set.csv
    xan join barcode ebrahimi_truth.csv barcode ebrahimi_500_set.csv > ebrahimi_500_ids_barcodes.csv
    
    matchbox -t 64 --run "'{read.id},{read.seq}'.stdout!()" L_lr.fa.gz > ebrahimi_reads_headless.csv
    xan rename id,seq ebrahimi_reads_headless.csv -n > ebrahimi_reads.csv
    xan join id ebrahimi_reads.csv id ebrahimi_500_ids_barcodes.csv > ebrahimi_annotated_reads.csv
    matchbox -t 64 --run "'>{read.id} barcode={read.barcode}\n{read.seq}'.stdout!()" ebrahimi_annotated_reads.csv | pigz -c > ebrahimi_subset_annotated.fa.gz
    """
}

workflow {
    readsFaGz = file(projectDir / "data" / "L_lr.fa.gz")
    truthTsvGz = file(projectDir / "data" / "L.truth.tsv.gz")

    annotatedFaGz = createAnnotatedSubset(readsFaGz, truthTsvGz)

    barcodes = generateBarcodeList(truthTsvGz)

    editDistance = Channel.of(0,1,2,3)
    
    compareFlexiplexMb = file(projectDir / "scripts" / "compare_flexiplex.mb")
    flexiplex(annotatedFaGz, barcodes, editDistance, compareFlexiplexMb, truthTsvGz)
    
    demultiplexMb = file(projectDir / "scripts" / "demultiplex.mb")
    compareMatchboxMb = file(projectDir / "scripts" / "compare_matchbox.mb")
    matchbox(annotatedFaGz, barcodes, editDistance, demultiplexMb, compareMatchboxMb)

    compareSctaggerMb = file(projectDir / "scripts" / "compare_sctagger.mb")
    faToFqMb = file(projectDir / "scripts" / "fa_to_fq.mb")
    sctagger(annotatedFaGz, barcodes, editDistance, faToFqMb, truthTsvGz, compareSctaggerMb)

    preprocessSplitcodeMb = file(projectDir / "scripts" / "preprocess_splitcode.mb")
    compareSplitcodeMb = file(projectDir / "scripts" / "compare_splitcode.mb")
    splitcode(annotatedFaGz, barcodes, editDistance, truthTsvGz, splitcode, preprocessSplitcodeMb, compareSplitcodeMb)
}
