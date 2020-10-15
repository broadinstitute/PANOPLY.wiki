# ```panoply_immune_analysis```

## Description

This module runs several algorithms assigning immune scores for understanding the tumor microenvironment. **E**stimation of **ST**romal and **I**mmune cells in **MA**lignant **T**umor tissues using **E**xpression data (**ESTIMATE**, [Yoshihara et al., 2013](https://doi.org/10.1038/ncomms3612)) uses gene expression signatures to calculate the fraction of stromal and immune cells and infer tumor purity. **xCell** ([Aran et al., 2017](https://doi.org/10.1186/s13059-017-1349-1)) uses a gene signature-based method to infer immune and stromal cell types. **ImmuneSubtypeClassifier** ([Thorrson et al., 2018](https://doi.org/10.1016/j.immuni.2018.03.023)) uses immune gene expression signatures to classify tumor samples into one of 6 immune subtypes. Enrichment analysis (Fisher\'s exact test) is performed on immune subtypes.


## Input

Required inputs:
* ```inputData```: (File)
* ```type```: (String) data type
* ```standalone```: (String) 

Optional inputs:
* ```analysisDir```: (String) name of analysis directory
* ```groupsFile```: (`.csv` file) subset of sample annotations
* ```subType```: (String)
* ```params```: (File)
* ```fdr```: (Float, default = 0.05) FDR cutoff value for significance
* ```codeDir```: (String, default = '/prot/proteomics/Projects/PGDAC/src')
* ```outFile```: (String, default = 'panoply_immune_analysis-output.tar') name of output tar file


## Output

Tarball including the following within the immune-analysis directory:
* `.csv` files:
	* ESTIMATE results (estimate-scores.csv)
	* xCell results (xcell-scores.csv)
	* ImmuneSubtypeClassifier results (immune-subtype.csv)
	* Immune subtype enrichment analysis results (immune-subtype-enrichment.csv; filtered results for ```fdr```: immune-subtype-enrichment-pval*.csv)
	
* `.pdf` files:
	* Heatmap of xCell scores (xcell-scores-heatmap.pdf)
	* Plots of xCell and ESTIMATE scores (xCell-vs-ESTIMATE-plots.pdf)
