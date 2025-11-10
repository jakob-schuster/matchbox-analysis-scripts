# *matchbox* analysis scripts

Analysis scripts for the figures and results reported in "Powerful read processing with *matchbox*".

All analysis was managed via Nextflow scripts, which contain full parameter tunings for all tools.

# Versioning

These analysis scripts are versioned separately from *matchbox*. <a href="https://semver.org/">SemVer</a> is loosely applied as follows:
- **PATCH**: changes to scripts and repo organisation that do not impact generated figures or results (e.g. adding to READMEs, moving things around in a Nextflow script)
- **MINOR**: purely additive changes, which generate new results or figures but which do not invalidate existing results (e.g. performing some additional analysis, adding a new supplementary figure)
- **MAJOR**: changes which affect previous results, replacing a previous figure or reported result with an updated one (e.g. adding a tool to the 10X demultiplexing analysis, or tweaking a parameter in a way which improves a tool's performance)

Ideally major changes will not occur, but it's better to track them than ignore them! Performance benchmarking changes slightly each time it is re-run, and depends on hardware, hence simply re-running performance benchmarks do not constitute a major change. Altering a parameter tuning resulting in a difference in performance benchmark time does represent a major change.