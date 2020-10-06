Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Analysis-Modules:-panoply_normalize_ms_data

# ```panoply_normalize_ms_data```

## Description

* Attempts identification of unregulated proteins and phosphosites.
* Centers the distribution of the iTRAQ log ratios at zero to nullify the effect of differential protein loading and/or systemic MS variation.
* For all sample types, fits a 2-component gaussian mixture model ([1](https://cran.r-project.org/web/packages/mclust/vignettes/mclust.html), [2](https://cran.r-project.org/web/packages/mixtools/index.html)) using [Expectation Maximization](https://www.rdocumentation.org/packages/mixtools/versions/1.0.4/topics/normalmixEM) algorithm.
* Plots profiles before and after normalization for comparison.
* Plots summary of normalizaton statistics.
* Filters data based on presence/absence, number of iTRAQ ratios for proteins and phosphosites, and their standard deviation across samples.

## Input

Required inputs:

* ```inputData```: (`.tar` file) tarball from ```panoply_parse_sm_table```
* ```type```: (String) data type
* ```standalone```: (String) 
* ```yaml```: (`.yaml` file) master-parameters.yaml

Optional inputs:

* ```analysisDir```: (String) name of analysis directory
* ```subType```: (String)
* ```normMethod```: (String, default = '2comp') normalization method; options are '2comp', 'median', 'mean'.
* ```altMethod```: (String, default = 'mean') alternative method for comparison; filtered datasets not generated.
* ```ndigits```: (Int, default = 5)
* ```naMax```: (Float, default = 0.7) maximum allowed NA values per protein/site/row; can be fraction.
* ```sampleNaMax```: (Float, default = 0.8) maximum allowed fraction of NA values per sample/column; pipeline error if violated.
* ```minNumratioFraction```: (Float, default = 0.25) fraction of samples in which min. numratio should be present to retain protein/phosphosite
* ```nmissFactor```: (Float, default = 0.5)
* ```sdFilterThreshold```: (Float, default = 0.5) SD threshold for SD filtering
* ```duplicateGenePolicy```: (String, default = 'maxvar')
* ```geneIdCol```: (String, default = 'geneSymbol') name of sample annotation column containing gene ids.
* ```organism```: (String, default = 'human')

## Output

Tarball including: 
* `.cls` files
	* `-Experiment.cls`
	* `-Subgroup`

* `.gct` files
	* `-ratio-median-norm`
	* `-ratio-norm-NArm`
	* `-ratio-norm-noNA`
	* `-ratio-norm`

* `.pdf` files
	* `-ratio-median-norm-profile-plot`
	* `-ratio-median-norm-stats`
	* `-ratio-median-profile-plot`
	* `-ratio-norm-profile-plot`
	* `-ratio-norm-stats`
	* `-ratio-profile-plot`

* `.csv` files
	* `-ratio-median-norm-stats`
	* `-ratio-norm-stats`