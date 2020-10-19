# ```panoply_sampleqc_report```

## Description

This module creates an interactive R markdown report for the ```panoply_sampleqc``` module. [ESTIMATE](https://bioinformatics.mdanderson.org/public-software/estimate/) stromal, immune  and purity scores are visulaizes as boxplots. Pairwise cross-correlations of RNA, CNA and proteome data to detect potential sample swaps can be expored as interactive heatmaps created with the [MORPHEUS](https://software.broadinstitute.org/morpheus/) [R-package](https://github.com/cmap/morpheus.R). 


## Input

Required inputs:

* ```tarball```: (`.tar` file) tarball from ```panoply_sampleqc```
* ```label```: (String) label
* ```type```: (String) data type
* ```tmpDir```: (String) name of analysis directory

## Output

Interactive report (`.html` file) describing and visualizing the results of ```panoply_sampleqc```.