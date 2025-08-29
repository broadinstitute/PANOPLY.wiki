# Description of PANOPLY Data Preparation Modules

The following links provide documentation on each PANOPLY Data Preparation Module:

* [panoply_normalize_ms_data](./Data-Preparation-Modules%3A-panoply_normalize_ms_data)
* [panoply_filter](./Data-Preparation-Modules%3A-panoply_filter)
* [panoply_preprocess_gct](./Data-Preparation-Modules%3A-panoply_preprocess_gct)
* [panoply_ptm_normalization](./Data-Preparation-Modules%3A-panoply_ptm_normalization)
* [panoply_parse_sm_table](./Data-Preparation-Modules%3A-panoply_parse_sm_table)
* [panoply_sampleqc](./Data-Preparation-Modules%3A-panoply_sampleqc)
* [panoply_cosmo](./Data-Preparation-Modules%3A-panoply_cosmo)
* [panoply_clumps_ptm_mapping](./Data-Preparation-Modules%3A-panoply_clumps_ptm_mapping)

Each data preparation module is run in its own (appropriately named) subdirectory that contains results and intermediate files generate during execution, along with code.

The following runtime parameters apply to each task, they can be changed but have the following defaults unless otherwise specified:

* ```memory```: (Int, default = 2) number of GB of memory
* ```disk_space```: (Int, default = 10) local disk SSD
* ```num_threads```: (Int, default = 1) number of cpu threads
* ```num_preemptions```: (Int, default = 0) number of preemptible attempts
