# ```panoply_cons_clust```

## Description

* Uses consensus clustering.
* Filters proteome data to remove all proteins with missing data and standard deviation <= 1.5.
* Transforms resulting data set into 1000 bootstrap sample data sets.
* Clusters the bootstrap data sets using k-means clustering with upto six clusters.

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
	* `.consensus.all.plot.k[2-8]`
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
	* `.bestclus`
	* `.cophenetic.coefficient`
	* `.membership`
	* `.params`
	* `samplebysamples`
	* `selectmarker`
	* `subclassmarkers`