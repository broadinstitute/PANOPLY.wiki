
# ```panoply_mo_nmf_pre```

## Description
This module assembles the input for the `panoply_mo_nmf` module.

## Input

Required inputs:

* ```label```: (String) name for output tar file

Optional inputs (at least one needs to be specified):

* ```omes```: (Array[File]) array of normalized ome `.gct` files (excluding rna and cna files)
* ```rna_ome```: (File) rna `.gct` file
* ```cna_ome```: (File) cna `.gct` file

## Output

Tarball including:

* `.gct` files
* `nmf.conf` - mapping `.gct` files to omic data type