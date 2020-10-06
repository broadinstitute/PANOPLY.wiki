Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Support-Modules:-panoply_harmonize

# ```panoply_harmonize```

## Description

This module harmonizes RNA, CNA, and proteome data to create gene-centric tables with samples as columns and genes as common rows.

## Input

Required inputs:

* ```inputData```: (`.tar` file) tarball from ```panoply_rna_protein_correlation```
* ```rnaExpr```: (`.gct` file) RNA expression data
* ```cnaExpr```: (`.gct` file) CNA expression data
* ```type```: (String) data type
* ```standalone```: (String) 
* ```yaml```: (`.yaml` file) master-parameters.yaml

Optional inputs:

* ```analysisDir```: (String) name of analysis directory
* ```subType```: (String)
* ```pomeGeneIdCol```: (String, default = 'GeneSymbol') gene id column in proteome data
* ```cnaGeneIdCol```: (String, default = 'id') gene id column in CNA expression data
* ```rnaGeneIdCol```: (String, default = 'id') gene id column in RNA expression data
* ```ndigits```: (Int, default = 5)
* ```na_max```: (Float, default = 0.7) maximum allowed NA values per protein/site/row; can be fraction.
* ```sample_na_max```: (Float, default = 0.8) maximum allowed fraction of NA values per sample/column; pipeline error if violated.
* ```min_numratio_fraction```: (Float, default = 0.25) fraction of samples in which min. numratio should be present to retain protein/phosphosite
* ```nmiss_factor```: (Float, default = 0.5)
* ```sd_filter_threshold```: (Float, default = 0.5) SD threshold for SD filtering
* ```duplicate_gene_policy```: (String, default = 'maxvar')
* ```gene_id_col```: (String, default = 'geneSymbol') name of sample annotation column containing gene ids.
* ```organism```: (String, default = 'human')
* ```codeDir```: (String, default = '/prot/proteomics/Projects/PGDAC/src')
* ```dataDir```: (String, default = '/prot/proteomics/Projects/PGDAC/data')
* ```outFile```: (String, default = 'panoply_harmonize-output.tar') name of output tar file

## Output

Tarball including:

* `.cls` files
	* `Channel`
	* `Experiment`
	* `QC.status`
	* `Subgroup`
	* `cSubgroup`
	* `normalization.center`
	* `normalization`
	* `normalization.scale`
* `.csv` files
	* `cna-matrix`
	* `-matrix`
	* `rna-matrix`
	* `sample-info`