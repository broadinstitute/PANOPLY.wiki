# ```panoply_ssgsea```

## Description


## Input

Required inputs:

* ```input_ds```: (File) 
* ```gene_set_database```: (File)
* ```yaml_file```: (`.yaml` file) master-parameters.yaml

Optional inputs:

*Parameters to create gene-centric or single-site-centric GCT files for ssGSEA / PTM-SEA*
* ```level```: (String, default = 'gc') Mode of report: 'ssc' = single-site-centric, 'gc' = gene-centric, 'gcr' = gene-centric-redundant.
* ```id_type```: (String, default = 'sm') Notation of site-ids: 'sm' = Spectrum Mill, 'wg' = Web Gestalt, 'ph' = Philosopher.
* ```id_type_out```: (String, default = 'seqwin') Type of site id for output: 'uniprot', 'refseq', 'seqwin', 'psp' (psp not implemented yet).
* ```acc_type```: (String, default = 'refseq') Type of accession number in 'rid' object in GCT file: 'uniprot', 'refseq', 'symbol'.
* ```seqwin_col```: (String, default = 'VMsiteFlanks') Column containing flanking sequences, separated by '|'. Only relevant if ```id_type_out``` = 'seqwin'
* ```gene_col```: (String, default = 'geneSymbol') Name of column listing gene names; used for gene centric reports.
* ```SGT_col```: (String, default = 'subgroupNum') Column used to collpase subgroup-top (SGT) reports.
* ```loc```: (Boolean, default = TRUE) CAUTION: it is NOT RECOMMENDED to set this flag to FALSE. If TRUE only fully localized sites will be considered.
* ```mode```: (String, default = 'median') Determines how multiple sites per gene will be combined: 'sd' = most variable (standard deviation) across sample columns, 'SGT' = subgroup top: first subgroup in protein group (Spectrum Mill), 'abs.max' = for log-transformed, signed p-values.
* ```mod_res```: (String, default = 'S|T|Y') Modified residues, e.g. "S|T|Y" or "K".
* ```mod_type```: (String, default = 'p') Type of modification, e.g "p" or "ac".
* ```preprocess_gct```: (Boolean, default = TRUE) If FALSE nothing will be done.

*ssGSEA / PTM-SEA parameters*	
* ```output_prefix```: (String, default = 'results-ssgsea') name for output tar file
* ```sample_norm_type```: (String, default = 'rank') options: 'rank', 'log', 'log.rank', 'none'
* ```correl_type```: (String, default = 'z.score') options: "rank", "z.score", "symm.rank"
* ```statistic```: (String, default = 'area.under.RES') options: "area.under.RES", "Kolmogorov-Smirnov"
* ```output_score_type```: (String, default = 'NES') options: 'ES' = enrichment score,  'NES' = normalized ES.
* ```weight```: (Float, default = 0.75)
* ```min_overlap```: (Int, default = 10) Minimal overlap between signature and data set.
* ```nperm```: (Int, default = 1000)
* ```global_fdr```: (Boolean, default = FALSE) If TRUE global FDR across all data columns is calculated.

## Output

Tarball including:

* 
* 