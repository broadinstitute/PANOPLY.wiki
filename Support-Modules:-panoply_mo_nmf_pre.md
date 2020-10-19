# ```panoply_mo_nmf_pre```

## Description

This module assembles the input for the ```panoply_mo_nmf``` module.

## Input

Required inputs:

* ```label```: (String) name for output tar file

Optional inputs (at least one needs to be specified):

* ```prote_ome```: (`.gct` file) proteome data matrix
* ```phospho_ome```: (`.gct` file) phosphoproteome data matrix
* ```acetyl_ome```: (`.gct` file) acetylproteome data matrix
* ```ubiquityl_ome```: (`.gct` file) ubiquitylproteome data matrix
* ```rna_ome```: (`.gct` file) RNA data matric
* ```cna_ome```: (`.gct` file) CNA data matrix

## Output

Tarball including:

* `.gct` files
* `nmf.conf` - mapping `.gct` files to omic data type