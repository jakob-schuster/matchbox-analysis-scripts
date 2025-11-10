process matchboxComplexProtocol {
    publishDir "generated/matchbox_complex", mode: 'copy'
    
    executor 'slurm'
    memory '64 GB'
    cpus 16

    input:
    val dataset
    file restrandMb

    output:
    path outCsv

    script:
    errorRate = 0.25
    
    outFq = "${dataset.protocol}.fq"
    unknownsFq = "${dataset.protocol}.fq"
    outCsv = "${dataset.protocol}.csv"

    """
    matchbox -s ${restrandMb} -e ${errorRate} -t 32 -m all-best ${dataset.reads} -a "
        tso = ${dataset.tso},
        rtp = ${dataset.rtp},
        out = '${outFq}'
        unknowns_out = '${unknownsFq}',
        name='${dataset.protocol}'
    " -o "."
    """
}

process restranderProtocol {
    publishDir "generated/restrander", mode: 'copy'

    executor 'slurm'
    memory '64 GB'
    cpus 32

    input:
    val dataset
    file restrander

    output:
    path outCsv

    script:
    outFq = "restranded.fq"
    unknownsFq = "restranded-unknowns.fq"
    outCsv = "${dataset.protocol}.csv"

    """
    ./restrander ${dataset.reads} ${outFq} ${dataset.restranderConfigJson} > stats.json
    echo value,count > ${outCsv}
    echo -n +, >> ${outCsv}
    cat stats.json | jq '.stats.strandStats["+"]' >> ${outCsv}
    echo -n -, >> ${outCsv}
    cat stats.json | jq '.stats.strandStats["-"]' >> ${outCsv}
    echo -n ?, >> ${outCsv}
    cat stats.json | jq '.stats.strandStats["?"]' >> ${outCsv}
    echo -n rtp-rtp artefact, >> ${outCsv}
    cat stats.json | jq '.stats.artefactStats["RTP-RTP"]' >> ${outCsv}
    echo -n total, >> ${outCsv}
    cat stats.json | jq '.stats.totalReads' >> ${outCsv}
    echo -n tso-tso artefact, >> ${outCsv}
    cat stats.json | jq '.stats.artefactStats["TSO-TSO"]' >> ${outCsv}
    """
}

workflow {
    datasets = channel.of(
        [protocol: "MSCv2", tso: "AAGCAGTGGTATCAACGCAGAGTAC", rtp: "CTACACGACGCTCTTCCGATCT"],
        [protocol: "NEBNext", tso: "GCTAATCATTGCAAGCAGTGGTATCAACGCAGAGTACAT", rtp: "AAGCAGTGGTATCAACGCAGAGTAC"],
        [protocol: "nanoslam", tso: "TTTCTGTTGGTGCTGATATTGCTTT", rtp: "CTTGCCTGTCGCTCTATCTTCAGAGGAG"],
        [protocol: "PCB109", tso: "TTTCTGTTGGTGCTGATATTGCTGGG", rtp: "ACTTGCCTGTCGCTCTATCTTCTTTTTTTTTT"]
    ).map { d -> [ 
        protocol: d.protocol, tso: d.tso, rtp: d.rtp, 
        reads: file(projectDir / "data" / d.protocol / "reads.fq.gz"), 
        restranderConfigJson: file(projectDir / "scripts" / "${d.protocol}.json")
    ]}
    
    restrandComplexMb = file(projectDir / "scripts" / "restrand_complex.mb")
    matchboxComplexProtocol(datasets, restrandComplexMb)

    restrander = file(projectDir / "data" / "restrander")
    restranderProtocol(datasets, restrander)
}
