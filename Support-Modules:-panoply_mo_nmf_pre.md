
# ```panoply_mo_nmf_pre```

## Description
This module assembles the input for the `panoply_mo_nmf` module.

## Input

Required inputs:

* ```label```: (String) name for output tar file

Optional inputs (at least one needs to be specified):

* ```omes```: (Array[File]) array of normalized ome (proteome, phosphoproteome, ubiqitylome, and/or acetylome) data matrix `.gct` files (excluding rna and cna files)
* ```rna_ome```: (`.gct` file) RNA data matrix
* ```cna_ome```: (`.gct` file) CNA data matrix

## Output

Tarball including:

* `.gct` files
* `nmf.conf` - mapping `.gct` files to omic data type