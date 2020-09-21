### PANOPLY without Terra: Running PANOPLY on your local machine

PANOPLY can be run without Terra, in your local computer. This would require the ability to run command line programs, edit files and navigate directories from a terminal window. 

In order to run the pipeline on your local machine, first clone the repository or download the zip from GitHub. Make sure you download and store [cromwell](https://github.com/broadinstitute/cromwell/releases) and [wdltool](https://github.com/broadinstitute/wdltool/releases/tag/0.14) in a folder where you want to store the executions and results of your pipelines. ***NOTE: Make sure you pass absolute file paths everywhere and not relative paths to your current working directory.*** Failing to do so might result in unexpected errors. Following commands will prove to be useful:

1. `java -jar wdltool.jar validate <WDL File>` you can perform full validation of the WDL file including syntax and semantic checking.
2. `java -jar wdltool.jar inputs <WDL File> > <your_inputs>.json` to print a `.json` skeleton file of the inputs needed for this workflow. Fill in the values in this `.json` document and pass it in to the `run` subcommand.
3. `java -jar cromwell.jar run [options] <your_wdl_file> -i <your_inputs>.json` to run the workflow through the cromwell engine and print out the outputs in `.json` format.


### Other Information

The ```hydrant``` directory contains code to create required docker images for use with the PANOPLY.
The ```r-util``` image includes R code from https://github.com/broadinstitute/proteomics-Rutil,
and is the basis for the ```broadcptac/panoply_main``` image.

The essential code for the ```panoply_main``` image is contained in the ```src``` directory,
with the associated workflow in the ```.wdl``` files under appropriates `tasks` and `workflows` subdirectories under the `hydrant` directory. 

## Describe PANOPLY repository code directories
## Revise and provide step-by-step on how to run without Terra

