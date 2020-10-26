# ```panoply_cons_clust```

## Description

This module utilizes resampling-based consensus clustering [1] to derive robust proteome clusters. First, the data matrix is filtered to remove all proteins with standard deviation (sd) of <`$clustering_sd_threshold` across sample columns. The resulting data matrix is then transformed into 1,000 bootstrap sample data sets which are clustered into *K* clusters using k-means. From the distribution of bootstrap iterations, a consensus matrix is constructed whose the entries _(i, j)_  record the number of times items _i_ and _j_ were assigned to the same cluster divided by the total number of times both items are selected. Thus, a perfect consensus matrix corresponds to a matrix with all entries equal either 0 or 1. A range of possible cluster numbers *K* between 2 and 10 are evaluated and the best *K* is determined by comparing the *empirical cumulative distribution (CDF)* of the resulting consensus matrices. To compare the clusterings the increase of CDF area *K <sub>delta</sub>* is evaluated and the *K* with the largest *K <sub>delta</sub>* is defined as best *K*.

To identify molecular features separating the *K* clusters, the clustering results are subjected to differential marker selection analysis comparing samples in one cluster to all other samples (*one-vs-other*) using the methods implemented in the [panoply_association](https://github.com/broadinstitute/PANOPLY/wiki/Analysis-Modules%3A-panoply_association) module. Similariy, Gene Set Enrichment Analysis (GSEA) on the clustering results is performed (*one-vs-other*).

## Input

Required inputs:

* ```tarball```: (`.tar` file) tarball from ```panoply_association```
* ```type```: (String) data type
* ```yaml```: (`.yaml` file) master-parameters.yaml

Optional inputs:

* ```groupsFile```: (`.csv` file) subset of sample annotations
* ```subType```: (String)
* ```clustering_sd_threshold```: (Int, default = 2) threshold for filtering data before consensus clustering
* ```clustering_na_threshold```: (Float, default = 0.5) maximum fraction of missing values for clustering; rest are imputed.
* ```codeDir```: (String, default = '/prot/proteomics/Projects/PGDAC/src')
* ```outFile	```: (String, default = 'panoply_cluster-output.tar') name for output tar file

## Output

Tarball including:

* `.png` files
	* `.consensus.all.k.plot`
	* `.consensus.all.plot.k[2-10]`
	* `.cormatrix`
	* `.geneheatmap`
	* `geneheatmaptopgenes`
	* `.silfig`

* `.gct` files
	* `-Cluster`
	* `-data`
	* `-expclu`
	* `normalized`

* `.cls` files
	* `-Cluster`
	

* `.txt` files
	* `.bestclus`: cluster labels and silhouette score for the best clustering
	* `.cophenetic.coefficient`
	* `.membership`
	* `.params`
	* `samplebysamples`
	* `selectmarker`
	* `subclassmarkers`
	

## References

1. Monti, S. et al. **Consensus Clustering: A Resampling-Based Method for Class Discovery and Visualization of Gene Expression Microarray Data.** Mach. Learn. 52, 91-118 (2003).

1. Subramanian, A., Tamayo, P., Mootha, V. K., Mukherjee, S., Ebert, B. L., Gillette, M. A., et al. (2005).
   **Gene set enrichment analysis: a knowledge-based approach for interpreting genome-wide expression profiles.**
  Proceedings of the National Academy of Sciences of the United States of America, 102(43), 15545-15550. http://doi.org/10.1073/pnas.0506580102
	
	