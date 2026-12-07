# Original replication package — READ-ONLY

**Do not edit, move, rename or delete anything in `original/`.** Our own code lives in `../code/`,
reads from here, and writes to `../data/derived/` or `../output/`.

| | |
|---|---|
| Paper | Cantoni, Mohr & Weigand (2024), *The Rise of Fiscal Capacity: Administration and State Consolidation in the Holy Roman Empire*, Econometrica 92(5), 1439–1472, doi:10.3982/ECTA20612 |
| Package | "Replication package for: 'The Rise of Fiscal Capacity'", v1, published 31 July 2024 |
| Official source | Zenodo — <https://doi.org/10.5281/zenodo.13141937> (cited in the paper itself) |
| Original file | `_replication.zip`, 22.8 MB, md5 `1b1c30ead8c8551b4af29a0c18f61b64` |
| Software used by authors | Stata and R |
| Contents (per Zenodo) | Code that builds the analysis files from the source data and reproduces all tables and figures of the paper and appendix |

The zip was downloaded directly from Zenodo by the workflow
`.github/workflows/fetch_replication_package.yml`, checked against the md5 above, and unzipped
without changes. `FILE_LIST.txt` lists every file it contained.

**Where to start:** the authors' own instructions are in `original/_replication/README.pdf`, and
the variable dictionary is `original/_replication/variables.csv`. Inside `original/_replication/`:

- `drive/fiscal_capacity/source/raw/data_raw/`: raw input data (CSV files and city-border shapefiles)
- `drive/fiscal_capacity/output/derived_large/data_prepare/`: prepared intermediate datasets (`.dta`)
- `source/derived_large/`: the authors' code that builds the analysis datasets
- `source/analysis/`: the authors' code for every table and figure, one folder per section
- `source/lib/`: helper Stata programs

The `original/__MACOSX/` folder is macOS metadata that was inside the authors' zip. It is kept so
the package stays exactly as published; ignore it. Check the package's licence terms there before sharing it outside the team.
