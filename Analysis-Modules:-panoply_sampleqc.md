Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Analysis-Modules:-panoply_sampleqc

# ```panoply_sampleqc```

## Description

* Filters by protein-RNA correlation.
* Sample-level correlation between proteome, RNA, and CNA with some clustering and fanplots.

## Input

Required inputs:

* ```tarball```: (`.tar` file) tarball from ```panoply_harmonize```
* ```type```: (String) data type
* ```yaml```: (`.yaml` file) master-parameters.yaml

Optional inputs:
* ```subType```: (String)
* ```corThreshold```: (Float, default = 0.4)

## Output

Tarball including:

* `.gct` files
	* `cna-estimate-scores`
	* `-estimate-scores`
	* `rna-estimate-scores`

* `.pdf` files 
	* `sample-qc-plots`