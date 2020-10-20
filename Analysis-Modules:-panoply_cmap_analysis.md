# ```panoply_cmap_analysis```

## Description


## Input

Required inputs:

* ```CNAcorr_tarball```: (`.tar` file) 
* ```subset_files```: (Array[File], default read from subset_list_file)
* ```subset_list_file```: (File)
* ```cmap_level5_data```: (File)
* ```annotation_pathway_db```: (File)
* ```subset_bucket```: (String)
* ```n_permutations```: (Int)
* ```yaml```: (File)


Optional inputs:

* ```group```: (String)
* ```data_type```: (String)
* ```cmap_enrichment_groups```: (File)
* ```cna_threshold```: (Float)
* ```cna_effects_threshold```: (Int)
* ```min_sigevents```: (Int)
* ```max_sigevents```: (Int)
* ```top_N```: (Int)
* ```fdr_pvalue```: (Float)
* ```log_transform```: (String)
* ```must_include_genes```: (String)
* ```cis_fdr```: (String)
* ```legacy_score```: (String)
* ```rankpt_n```: (String)
* ```mean_rankpt_threshold```: (Int)
* ```cmap_fdr```: (Float)
* ```alpha```: (String)


## Output

Tarball including:
* 
* 