Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Report-Modules:-panoply_ssgsea_report

# ```panoply_ssgsea_report```

## Description

This module creates an interactive R markdown report of the ssGSEA results. 

## Input

Required inputs:

* ```tarball```: (`.tar` file) tarball from ```panoply_ssgsea```
* ```cfg_yaml```: (`.yaml` file) master-parameters.yaml
* ```label```: (String)

## Output

Interactive report (`.html` file) describing and visualizing the results of ```panoply_rna_protein_correlation```.