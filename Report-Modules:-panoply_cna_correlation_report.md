Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Report-Modules:-panoply_cna_correlation_report

# ```panoply_cna_correlation_report```

## Description

This module creates an interactive R markdown report of the CNA correlation results. 

## Input

Required inputs:

* ```tarball```: (`.tar` file) tarball from ```panoply_cna_correlation```
* ```config_yaml```: (`.yaml` file) master-parameters.yaml
* ```label```: (String)
* ```type```: (String) data type
* ```tmpDir```: (String) name of analysis directory

## Output

Interactive report (`.html` file) describing and visualizing the results of ```panoply_cna_correlation```.