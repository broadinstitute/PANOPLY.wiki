# ```panoply_rna_protein_correlation_report```

## Description

This module creates an interactive R markdown report of the [panoply_rna_protein_correlation](https://github.com/broadinstitute/PANOPLY/wiki/Analysis-Modules%3A-panoply_rna_protein_correlation). The report provides:

* Interactive histogram visualizing the distribution of gene-level RNA-protein correlation.

* High-level summary table about the number total number of and significant correlations (FDR < `$fdr). 

* Interactitve correlation rank plot depicting the gene-level correlations ordered by rank.

* Table summarizing the top 10 most positivelu and negatively correlated protein/RNA pairs.

* Bubble chart showing the sample-level RNA to protein correlations.

The report  as histogram, 
## Input

### Required inputs:

* ```tarball```: (`.tar` file) tarball from ```panoply_rna_protein_correlation```
* ```config_yaml```: (`.yaml` file) master-parameters.yaml
* ```label```: (String) label used in the report title
* ```type```: (String) data type
* ```tmpDir```: (String) name of analysis directory

### yaml-exclusive parameters:

`panoply_rna_protein_correlation_report`

* ```fdr```: (Integer, default=0.05)

## Output

* ```File```: (`.html' file) Interactive [RMarkown](https://rmarkdown.rstudio.com/) report.