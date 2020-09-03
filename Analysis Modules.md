# Description of analysis modules

## ```panoply_assoc```

## ```panoply_association_report```

### Description

This module creates an interactive R markdown report of the Association ssGSEA results. For each annotation category, an interactive volcano plot is produced for each contrast plotting the Normalized Enrichment Score (NES) vs -log10(FDR value). Hovering over the points will give information on which pathway it corresponds to. Any significantly enriched pathways (determined by the ```fdr_value``` input) are highlighted in red and described in an interactive, searchable table.
If a category has multiple contrasts, an overview of all contrasts is provided in a heatmap depicting values of enrichment scores with asterisks denoting signficant enrichment.

### Input

Required inputs:

* ```input_tar```: (.tar file) output tar file containing results from panoply_association
* ```master_yaml```: (.yaml file) master-parameters.yaml
* ```label```: (String) directory name within the tar file
* ```type```: (String) -ome type

Optional inputs:

* ```fdr_value```: (Float, default = 0.01) FDR value below which results will be considered significant

### Output

* Interactive report (.html file) describing and visualizing the results of panoply_association.

## ```panoply_blacksheep```

### Description

This module performs outlier analysis using the BlackSheep algorithm for differential extreme value analysis of -omic data (Blumenberg et al., 2019, [preprint](https://www.biorxiv.org/content/10.1101/825067v2.full.pdf)). The [blacksheepr package](https://www.bioconductor.org/packages/release/bioc/html/blacksheepr.html) is used to identify both positive and negative outliers and subsequently perform enrichment analysis across all groups of interest. Outlier count and analysis can be filtered by a provided list of kinases or a user-supplied list of gene names. Enrichment analysis will be performed on all groups supplied in the groups file.
First, the data table and annotations (if groups file provided) will be formatted (and filtered, if applicable). Outliers are identified within each feature as those values more than 1.5*IQR above (for positive outliers) or below (for negative outliers) the median of the feature, and output as a table. 
If annotations are provided in a groups file, features are aggregated into their parent gene symbol, and the number of features that are outliers in each gene symbol for each sample as well as the fraction of outliers per gene symbol are tabulated. 
Enrichment analysis using Fisher's Exact Test is then performed to identify which gene symbols are enriched for outliers within each group, according to the annotations in the provided groups file. To avoid one strong feature driving the enrichment of an ingroup, any features whose fraction of outliers in a given group is less than a given cutoff (default .3) will be filtered out.
Heatmaps illustrating the fraction of outliers within each significantly enriched gene are produced. 

### Input

Required inputs:

* ```input_gct```: (.gct file) normalized data table in the form of a GCT. Any ome type accepted, will be aggregated to gene level.
* ```master_yaml```: (.yaml file) master-parameters.yaml
* ```output_prefix```: (String) prefix for naming the output tar file

Optional inputs:

* ```apply_filtering```: (Boolean, default = FALSE) flag for filtering the data table. If FALSE, no filtering will occur and outlier results for all gene symbols will be output. If TRUE, data table will be filtered.
* ```identifiers_file```: (.txt file, default = NULL) used in combination with ```apply_filtering``` = TRUE, option to supply a list of gene symbols for filtering the data table. If no file is provided, a pre-supplied list of kinases will be used for filtering. If a text file is supplied, it will be used for filtering. Gene symbols should be separated by new lines in the user-provided text file.
* ```groups_file```: (.csv file, default = NULL) subset of sample annotations to be used for calculating enrichment of outliers in these groups. If no groups file is provided, enrichment analysis will not be performed; only outlier counts will be output. 
* ```fraction_samples_cutoff```: (Float, default = 0.3) value for minimum fraction of samples containing outliers in a given group.
* ```fdr_value```: (Float, default = 0.05) FDR value below which results will be considered significant

### Output

An output tar file that contains the outlier analysis results in a directory called "blacksheep." This includes subdirectories with the results for "positive" and "negative" outlier analysis. Each includes:

* Outlier count table (*_outliers_table.csv): result of initial outlier calculation at the input feature level. Binary table indicating whether or not a given sample contains an outlier for a particular feature; 0 = not outlier, 1 = outlier. **Note**: results will end here if no groups file was provided.
* Aggregated outlier count table (aggregated_*_outliers_table.csv): outlier count table collapsed to the gene level. Indicates number of outlier features that correspond to a particular gene symbol for a given sample.
* Fraction of outliers table (fraction_*_outliers_per_feature.csv): ratio of features that are outliers to total features in a given gene symbol in a given sample; table of fraction of features corresponding to a given gene symbol that are outliers.
* Outlier analysis results (outlieranalysis_for_*.csv): results from Fisher's Exact Test for every comparison group deduced from the groups file. Includes gene symbol, p-values, fdr values, and numbers calculated for contigency tables (in group, out group, outliers, not outliers).
* Heatmaps depicting the fraction of outlier features in significantly (fdr < ```fdr_value```) enriched genes, saved as both pdf and png files (*.pdf and *.png)
* List of genes significantly (fdr < ```fdr_value```) enriched in each comparison group, corresponding to rownames of heatmaps (significant_genes_*.txt)

## ```panoply_blacksheep_report```

### Description

This module creates an interactive R markdown report of the significant results of BlackSheep, if a groups file was provided for outlier analysis. Signficance is determined by the ```fdr_value``` input to panoply_blacksheep.
For each comparison group, the number of genes significantly enriched for outliers is listed. If there are one or more significant genes, an interactive, searchable table showing the gene names and their corresponding FDR value and the heatmap showing the fraction of outliers in these genes will be displayed, to visualize the enrichment of outliers in the group of interest.

### Input

Required inputs:

* ```input_tar```: (.tar file) output tar file from panoply_blacksheep.
* ```output_prefix```: (String) prefix used to name the output tar file in panoply_blacksheep.

### Output

* Interactive report (.html file) describing and visualizing the results of BlackSheep.

## ```panoply_ssgsea```

