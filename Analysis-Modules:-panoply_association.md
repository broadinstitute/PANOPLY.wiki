# ```panoply_association```

## Description

* Runs marker selection using [SAM](http://ugrad.stat.ubc.ca/R/library/siggenes/html/sam.html).
* Uses the best markers to build classifiers using [PLS](https://cran.r-project.org/web/packages/pls/vignettes/pls-manual.pdf), [PAM](http://statweb.stanford.edu/~tibs/PAM/pam.pdf), [GLMNET](https://www.rdocumentation.org/packages/glmnet/versions/2.0-16/topics/glmnet), and RF models.
* Filters out (by removing features with >50% missing values) or imputes missing values using [k-NN](https://www.rdocumentation.org/packages/bnstruct/versions/1.0.2/topics/knn.impute).
* If provided wih test data, runs prediction using all classifiers.
* Plots heatmap of training data showing significant markers.
* Runs [GSEA](http://software.broadinstitute.org/gsea/index.jsp) for 2-class `.cls` files.

## Input

Required inputs:

* ```inputData```: (`.tar` file) tarball from ```panoply_parse_sm_table```
* ```type```: (String) data type
* ```standalone```: (String) 
* ```yaml```: (`.yaml` file) master-parameters.yaml

Optional inputs:

* ```analysisDir```: (String) name of analysis directory
* ```groupsFile```: (`.csv` file) subset of sample annotations
* ```subType```: (String)
* ```fdr_assoc```: (Float, default = 0.01) FDR cutoff value for significance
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
* ```outFile```: (String, default = 'panoply_association-output.tar') name of output tar file


## Output

Tarball of `.gct`. and `.cls` files containing: 
* Classifier performance contingency tables.
* List of significant markers derived using SAM.
* Table of prediction results for training data from all classifiers.
* GSEA outputs.