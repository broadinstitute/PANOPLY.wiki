## Introduction

Welcome to the PANOPLY wiki!

[PANOPLY](https://github.com/broadinstitute/PANOPLY) is a cloud-based platform for applying statistical and machine learning algorithms to transform multi-omic data from cancer samples into biologically meaningful and interpretable results. PANOPLY leverages [Terra](http://app.terra.bio), and is designed to be flexible, automated, reproducible, scalable, and secure. A wide array of [algorithms](https://github.com/broadinstitute/PANOPLY/wiki) for proteogenomic data analysis have been implemented in PANOPLY.

Documentation and Tutorial can be found in the **Sidebar**.

## Requirements

1. To run PANOPLY, you need a Terra account. To create an account follow the steps [here](https://support.terra.bio/hc/en-us/articles/360034677651-Account-setup-and-exploring-Terra). 
2. Once you have an account, you need to create a [billing project](https://support.terra.bio/hc/en-us/articles/360026182251-How-to-set-up-billing-in-Terra). The free credits program previously available has been suspended. Please follow  `Set up billing in Terra from scratch - in three steps` to set up your billing account.

## Inputs

Input data consists of a **ZIP** compressed file containing *at least one proteome data type and annotation*, along with any additional files:
    - GCT (proteome, phosphoproteome, acetylome, ubiquitylome, RNA, CNA)
    - CSV (annotation, groups)
    - YAML (parameters -- defaults to master-parameters.yaml on PANOPLY_PRODUCTION workspace)
    - GMT (ptmseaDB, gseaDB -- pathway databases for PTMSEA/GSEA, defaults to versions on PANOPLY_PRODUCTION) 

## Data formats

|File                   | Specification                                                                                |
|-----------------------|----------------------------------------------------------------------------------------------|
|Experiment Design File | This file should contain at least Sample.ID, Experiment, Channel and Type columns. Sample.IDs must be unique, valid R names; duplicate samples should have unique Sample.IDs, but include an additional Participant column with the same participant name for replicated samples. Additional columns in the file will be treated as sample annotations. For Spectrum Mill users, this could be derived from the `reporter_sample_template`.                                                                  |
|`.gct`                 | [version #1.3](https://clue.io/connectopedia/gct_format). Find more information about converting to `.GCT` from various formats such as `.txt`, `.cdt`, etc.  [here](http://software.broadinstitute.org/cancer/software/genepattern/file-formats-guide).|


## Documentation

PANOPLY modules are grouped into `Data Preparation`, `Data Analysis`, `Report` and `Support` categories. There is also documentation on navigating results. In addition, a step-by-step tutorial is included. The documentation main pages are listed below, and can also be accessed using the sidebar for this Wiki.

* [Data Preparation Modules](https://github.com/broadinstitute/PANOPLY/wiki/Data-Preparation-Modules)
* [Data Analysis Modules](https://github.com/broadinstitute/PANOPLY/wiki/Data-Analysis-Modules)
* [Report Modules](https://github.com/broadinstitute/PANOPLY/wiki/Report-Modules)
* [Support Modules](https://github.com/broadinstitute/PANOPLY/wiki/Support-Modules)
* [Navigating Results](https://github.com/broadinstitute/PANOPLY/wiki/Navigating-Results)
* [Tutorial](https://github.com/broadinstitute/PANOPLY/wiki/PANOPLY-Tutorial)
* [PANOPLY without Terra](https://github.com/broadinstitute/PANOPLY/wiki/PANOPLY-without-Terra)

