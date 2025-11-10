# Overview

Demonstrating *matchbox* on assessing editing efficiency in a CRISPR prime editing screen. Relevant to "Results / Analysing self-targeting CRISPR screens" and generating Fig5D,E.

# Data dependencies

`main.nf` expects large files which are not included in this repository due to size limits, but can be obtained from public sources.

<table>
    <tr>
        <th>Expected file</th>
        <th>Source</th>
    </tr>
    <tr>
        <td><code>data/PEmax/7/1/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675759&display=download">SRR30675759</a></td>
    </tr>
    <tr>
        <td><code>data/PEmax/7/2/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675758&display=download">SRR30675758</a></td>
    </tr>
    <tr>
        <td><code>data/PEmax/14/1/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675749&display=download">SRR30675749</a></td>
    </tr>
    <tr>
        <td><code>data/PEmax/14/2/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675748&display=download">SRR30675748</a></td>
    </tr>
    <tr>
        <td><code>data/PEmax/21/1/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675745&display=download">SRR30675745</a></td>
    </tr>
    <tr>
        <td><code>data/PEmax/21/2/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675744&display=download">SRR30675744</a></td>
    </tr>
    <tr>
        <td><code>data/PEmax/28/1/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675755&display=download">SRR30675755</a></td>
    </tr>
    <tr>
        <td><code>data/PEmax/28/2/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675754&display=download">SRR30675754</a></td>
    </tr>
    <tr>
        <td><code>data/PEmaxKO/7/1/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675751&display=download">SRR30675751</a></td>
    </tr>
    <tr>
        <td><code>data/PEmaxKO/7/2/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675750&display=download">SRR30675750</a></td>
    </tr>
    <tr>
        <td><code>data/PEmaxKO/14/1/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675747&display=download">SRR30675747</a></td>
    </tr>
    <tr>
        <td><code>data/PEmaxKO/14/2/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675746&display=download">SRR30675746</a></td>
    </tr>
    <tr>
        <td><code>data/PEmaxKO/21/1/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675757&display=download">SRR30675757</a></td>
    </tr>
    <tr>
        <td><code>data/PEmaxKO/21/2/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675756&display=download">SRR30675756</a></td>
    </tr>
    <tr>
        <td><code>data/PEmaxKO/28/1/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675753&display=download">SRR30675753</a></td>
    </tr>
    <tr>
        <td><code>data/PEmaxKO/28/2/reads.fq.gz</code></td>
        <td><a href="https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&acc=SRR30675752&display=download">SRR30675752</a></td>
    </tr>
</table>