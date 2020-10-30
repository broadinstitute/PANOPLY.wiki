# ```panoply_normalize_ms_data_report```

## Description

This module creates an interactive R markdown report of the ```panoply_normalize_ms_data``` results. 

## Input

Required inputs:

* ```tarball```: (`.tar` file) tarball from ```panoply_normalize_ms_data```
* ```label```: (String)
* ```type```: (String) data type
* ```tmpDir```: (String)
* ```normalizeProteomics```: (String, default chosen in startup notebook) when 'TRUE' normalization and filtering was applied in ```panoply_normalize_ms_data```, when 'FALSE' normalization and filtering are skipped  

## Output

Interactive report (`.html` file) describing and visualizing the results of ```panoply_normalize_ms_data```.
