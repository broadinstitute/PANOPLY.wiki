
# ```panoply_so_nmf_assemble_results```

## Description

This module assembles the input for the [panoply_mo_nmf](https://github.com/broadinstitute/PANOPLY/wiki/Data-Analysis-Modules%3A-panoply_so_nmf_assemble_results) module.

## Input

### Required inputs:

* ```nmf_tar```: (`.tar` file) Tar file output of [NMF-based clustering](https://github.com/broadinstitute/PANOPLY/wiki/Data-Analysis-Modules%3A-panoply_mo_nmf) applied to a single-ome
* ```ome_type```: (String) Type of -omics data (**options:** *'RNA', 'CNA', 'prot', 'pSTY', 'acK', 'ubK', 'nglyco'*)


## Output

* ```driver_pair```: Pair\[File, string\] Pair object including:

  - `ome_type` Type of -omics data
  - `gct` - `.gct` file containing concatenated driver features
  