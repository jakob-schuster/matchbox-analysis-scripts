# Overview

Benchmarking *matchbox* against *Restrander* in terms of read classifications across various protocols. Relevant to "Results / Restranding PCR-cDNA data" and generating Fig4D.

# Data dependencies

`main.nf` expects large files which are not included in this repository due to size limits, but can be obtained from public sources.

<table>
    <tr>
        <th>Expected file</th>
        <th>Source</th>
    </tr>
    <tr>
        <td><code>data/MSCv2/reads.fq.gz</code></td>
        <td><a href="https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE154870">GEO GSE154870</a></td>
    </tr>
    <tr>
        <td><code>data/NEBNext/reads.fq.gz</code></td>
        <td><a href="https://www.ebi.ac.uk/ena/browser/view/PRJEB51442">ENA PRJEB51442</a></td>
    </tr>
    <tr>
        <td><code>data/nanoslam/reads.fq.gz</code></td>
        <td><a href="www.ebi.ac.uk/ena/browser/view/PRJEB60282">ENA PRJEB60682</a></td>
    </tr>
    <tr>
        <td><code>data/PCB109/reads.fq.gz</code></td>
        <td><a href="https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE172421">GEO GSE172421</a></td>
    </tr>
    <tr>
        <td><code>data/restrander</code></td>
        <td><a href="https://github.com/mritchielab/restrander">Clone from Restrander GitHub</a></td>
    </tr>
</table>
