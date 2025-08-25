# ```panoply_template_workflow```

## Description

This workflow performs [template](./Data-Analysis-Modules%3A-panoply_template) analysis and generates an [interactive report](./Report-Modules%3A-panoply_template_report.md). It executes the following modules:

| module                    | description
| ----------------------- | ---------------------------------------------------------------- |
| [<code>panoply_template</code>](./Data-Analysis-Modules%3A-panoply_template)         |  performs template analysis  |
| [<code>panoply_template_report</code>](./Report-Modules%3A-panoply_template_report.md)   |  creates an interactive [R Markdown](https://rmarkdown.rstudio.com/) report of the template results |


## Input

### Required inputs:


### Optional inputs:

#### panoply_template

#### panoply_template_report


## Output

`panoply_template_workflow` produces the follow outputs:

* ```template_tar```: (`.tar`) An output tar file that contains the template analysis results 
* ```template_report```: (`.html` file) Interactive [R Markown](https://rmarkdown.rstudio.com/) report.
