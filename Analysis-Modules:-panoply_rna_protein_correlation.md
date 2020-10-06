Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Analysis-Modules:-panoply_rna_protein_correlation

# ```panoply_rna_protein_correlation```

## Description

* Maps protein IDs to gene symbols using RefSeq gene symbol map.
* Measures correlation between mRNA expression and protein/phosphoprotein abundance for each gene-protein pair using [pearson](https://www.rdocumentation.org/packages/stats/versions/3.5.1/topics/cor.test) correlation.
* Plots profiles for significant correlations.


## Input

Required inputs:

* ```inputData```: (`.tar` file) tarball from ```panoply_normalize_ms_data```
* ```rnaExpr```: (`.gct` file) RNA expression data
* ```type```: data type
* ```standalone```: (String)
* ```yaml```: (`.yaml` file) master-parameters.yaml

Optional inputs:

* ```subType```: (String)
* ```rnaSDthreshold```: (Int, default = 1) for variation filter; set to NA to disable.
* ```profilePlotTopN```: (Int, default = 25)
* ```analysisDir```: (String) name of analysis directory

## Output

Tarball including:

* `.gct` files
	* `rna-seq-sdfilter`
	* `rna-seq`

* `.tsv` files
	* `-mrna-cor-best`
	* `-mrna-cor`

* `.pdf` files
	* `-mrna-cor-best`
	* `-mrna-cor-combined`
	* `-mrna-cor-sig`
	* `-mrna-cor`
	* `-mrna-sample-sample-cor`