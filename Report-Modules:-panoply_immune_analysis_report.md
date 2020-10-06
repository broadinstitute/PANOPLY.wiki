Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Report-Modules:-panoply_immune_analysis_report

# ```panoply_immune_analysis_report```

## Description

This module creates an interactive R markdown report of the immune analysis results. xCell scores are shown in an annotated heatmap and compared to ESTIMATE scores in interactive scatter plots. Significant (defined by FDR value given in ```panoply_immune_analysis```) results, if any, of enrichment analysis using Fisher\'s exact test between immune subtypes and annotation groups are shown in an interactive table.

## Input

Required inputs:

* ```tar_file```: (`.tar` file) output tar file containing results from panoply_immune_analysis
* ```yaml_file```: (`.yaml` file) master parameters file
* ```label```: (String) directory name within the tar file

## Output

Interactive report (`.html` file) describing and visualizing the results of ```panoply_immune_analysis```.