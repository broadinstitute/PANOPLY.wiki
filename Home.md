# Introduction

Welcome to the PANOPLY wiki!



# Requirements

## Terra account

* Google billing account

## Input files

* epxression matrices
* sample annotation file
 

## Data formats

|File                   | Specification                                                                                |
|-----------------------|----------------------------------------------------------------------------------------------|
|Experiment Design File | This file should contain at least Sample.ID, Experiment and Channel columns. Sample.IDs must be unique, valid R names; duplicate samples should have the same sample names but include a replicate.indicator, eg. `.REP`, followed by an unique suffix: `<name>.REP1`. Additional columns in the file will be treated as sample annotation; could be derived from Spectrum Mill `reporter_sample_template`                                                                  |
|`.gct`                 | [version #1.3](https://clue.io/connectopedia/gct_format), [version #1.2](http://software.broadinstitute.org/cancer/software/genepattern/file-formats-guide#GCT). Find more information about converting to `.GCT` from various formats such as (`.txt`, `.cdt`, etc) [here](http://software.broadinstitute.org/cancer/software/genepattern/file-formats-guide).|
|`.cls`                 | Find more information [here](http://software.broadinstitute.org/cancer/software/genepattern/file-formats-guide#CLS). |



