# Overview

Benchmarking *matchbox* against *Restrander* and *pychopper* in terms of accuracy in restranding sequin reads. Relevant to "Results / Restranding PCR-cDNA data" and generating Fig4C.

# Data dependencies

`main.nf` expects large files which are not included in this repository due to size limits, but can be obtained from public sources.

<table>
    <tr>
        <th>Expected file</th>
        <th>Source</th>
    </tr>
    <tr>
        <td><code>data/reads.fq.gz</code></td>
        <td><a href="https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE172421">GEO GSE172421</a></td>
    </tr>
    <tr>
        <td><code>data/rnasequin_sequences_2.4.fa</code></td>
        <td><a href="https://github.com/XueyiDong/LongReadRNA/blob/master/sequins/annotations/rnasequin_sequences_2.4.fa">RNA Sequins reference v2.4</a></td>
    </tr>
    <tr>
        <td><code>data/restrander</code></td>
        <td><a href="https://github.com/mritchielab/restrander">Clone from Restrander GitHub</a></td>
    </tr>
</table>
