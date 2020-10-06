Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Analysis-Modules:-panoply_cna_correlation

# ```panoply_cna_correlation```

## Description

This module runs CNA analysis to measure correlations of CNA with RNA and proteome expression levels using the [WGCNA](https://cran.r-project.org/web/packages/WGCNA/index.html) correlation calculation library.

## Input

Require inputs:

* ```tarball```: (`.tar` file) tarball from ```panoply_cna_setup```
* ```type```: (String) data type
* ```yaml```: (`.yaml` file) master-parameters.yaml
* ```fdr_cna_corr```: (Float) *yaml value is 0.05 but this param is not optional in the WDL*

Optional inputs:

* ```subType```: (String)
* ```outFile	```: (String, default = 'panoply_cna_correlation-output.tar') name for output tar file

## Output

Tarball including:

* `.csv` files
	* `all-mrna-vs-cna-corr`
	* `all-mrna-vs-cna-pval`
	* `all-mrna-vs-cna-sigevents`
	* `all-[]ome-vs-cna-corr`
	* `all-[]ome-vs-cna-pval`
	* `all-[]ome-vs-cna-sigevents`
	* `chr-length`
	* `gene-location`

* `.png` files
	* `all-cna-plot`

* other files
	* `all-output`
