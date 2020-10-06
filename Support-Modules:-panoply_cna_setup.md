Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Support-Modules:-panoply_cna_setup

# ```panoply_cna_setup```

## Description

This module sets up directories and code for running CNA analysis.

## Input

Required inputs:

* ```tarball```: (`.tar` file) tarball from ```panoply_sampleqc```
* ```type```: (String) data type
* ```yaml```: (`.yaml` file) master-parameters.yaml

Optional inputs:

* ```groupsFile```: (`.csv` file) subset of sample annotations
* ```subType```: (String)
* ```peMaxDefault```: (Int, default = 250) default maximum processors/jobs for parallelism
* ```minCnaN```: (Int, default = 5)
* ```codeDir```: (String, default = '/prot/proteomics/Projects/PGDAC/src')
* ```outFile	```: (String, default = 'panoply_cna_setup-output.tar') name for output tar file

## Output

Tarball including:

* `.csv` files
	* `all-cna-matrix`
	* `all-[]ome-matrix`
	* `all-rna-matrix`

* `.txt` files
	* `subgroups`

* `.tsv` files
	* `file_table`