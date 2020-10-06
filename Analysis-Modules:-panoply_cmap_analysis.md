Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Analysis-Modules:-panoply_cmap_analysis

# ```panoply_cmap_analysis```

## Description


## Input

Required inputs:

* ```tarball```: (`.tar` file) 
* ```subset_scores```: (Array[File])

Optional inputs:

* ```cmap_config```: (File, default = '')
* ```cmap_grp```: (String)
* ```cmap_typ```: (String)
* ```permutations```: (Int, default = 0)
* ```permutation_scores```: (Array[File], default = '')
* ```scores_dir```: (String, default = 'cmap-subset-scores')
* ```cmap_group```: (String, default = 'all') value of cmap_grp if it is defined, else 'all'
* ```cmap_type```: (String, default = 'pome') value of cmap_typ if it is defined, else 'pome'
* ```permutation_dir```: (String, default = 'cmap-permutation-scores')
* ```outFile``` (String, default = 'panoply_cmap-output.tar') output tar file name

## Output

Tarball including:
* 
* 