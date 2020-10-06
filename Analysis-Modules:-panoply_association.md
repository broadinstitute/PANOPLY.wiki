Documentation at https://github.com/broadinstitute/PANOPLY/wiki/Analysis-Modules:-panoply_association

# ```panoply_association```

## Description
Performs **association analysis** to identify differential markers for classes of interest using a moderated t-test (for binary classes) or F-test (for categorical multi-level classes). The significant markers are then ranked using a combination of p-values and variable importance in accurate classifiers. 

Classes used for the analysis are derived from the annotations provided in the ```groups``` file. Classes with too many levels are ignored, and each level in a class must have at least 3 samples.

This module performs the following steps:

* Filters out (removes) features with >50% missing values, and imputes missing values using [k-NN](https://www.rdocumentation.org/packages/bnstruct/versions/1.0.2/topics/knn.impute) imputation.
* Runs marker selection using [LIMMA](https://www.bioconductor.org/packages/release/bioc/vignettes/limma/inst/doc/usersguide.pdf).
* Uses statistically significant markers to build classifiers using [PLS](https://cran.r-project.org/web/packages/pls/vignettes/pls-manual.pdf), [PAM](http://statweb.stanford.edu/~tibs/PAM/pam.pdf), [GLMNET](https://www.rdocumentation.org/packages/glmnet/versions/2.0-16/topics/glmnet), and 
[RF](https://www.rdocumentation.org/packages/randomForest/versions/4.6-14/topics/randomForest) models.
* Extracts marker importance (a measure of how crucial the marker was for training an accurate classifier) for input markers and combines all the ranks into a global ranking using [rank aggregation](https://cran.r-project.org/web/packages/RobustRankAggreg/RobustRankAggreg.pdf). 
* If provided with test data, runs prediction using all classifiers.
* Plots a heatmap of training data showing significant markers.
* Runs [GSEA](http://software.broadinstitute.org/gsea/index.jsp) for 2-class (binary) classes.

## Input

Required inputs:

* ```inputData```: (`.tar` file) tarball from ```panoply_parse_sm_table``` or other PANOPLY module;\
(`.gct` file) normalized/filtered input if ```standalone``` is ```TRUE```
* ```type```: (String) (proteome) data type
* ```standalone```: (String) set to ```TRUE``` to run as a self-contained module;\
if ```TRUE``` the ```analysisDir``` and ```groupsFile``` inputs are required
* ```yaml```: (`.yaml` file) master-parameters.yaml

Optional inputs:

* ```analysisDir```: (String) name of analysis directory
* ```groupsFile```: (`.csv` file) subset of sample annotations, providing classes for association analysis
* ```subType```: (String) data subtype (deprecated, not used)
* ```fdr_assoc```: (Float, default = 0.01) FDR cutoff value for significance
* ```ndigits```: (Int, default = 5) number of significant digits used in ```.gct``` file outputs
* ```na_max```: (Float, default = 0.7) maximum allowed NA values per protein/site/row; can be fraction or count.
* ```sample_na_max```: (Float, default = 0.8) maximum allowed fraction of NA values per sample/column; pipeline error if violated.
* ```min_numratio_fraction```: (Float, default = 0.25) fraction of samples in which min. numratio should be present to retain protein/phosphosite
* ```nmiss_factor```: (Float, default = 0.5) 
* ```sd_filter_threshold```: (Float, default = 0.5) standard deviation threshold for filtering
* ```duplicate_gene_policy```: (String, default = 'maxvar')
* ```gene_id_col```: (String, default = 'geneSymbol') name of sample annotation column containing gene ids.
* ```organism```: (String, default = 'human')
* ```codeDir```: (String, default = '/prot/proteomics/Projects/PGDAC/src')
* ```outFile```: (String, default = 'panoply_association-output.tar') name of output tar file


## Output

Tarball of `.gct`. and `.cls` files containing: 
* Classifier performance contingency tables.
* List of significant markers derived using SAM.
* Table of prediction results for training data from all classifiers.
* GSEA outputs.