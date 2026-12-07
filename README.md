# PPD Econometrics Project

Team project for the PPD Econometrics course (2026–27), **Topic 2: How to assess the credibility
of empirical findings in economic history?**

We critically assess the paper by Cantoni, Mohr & Weigand (2024), *The Rise of Fiscal Capacity:
Administration and State Consolidation in the Holy Roman Empire* (Econometrica), using its
replication package. All our work is in R.

## Structure

```
PPD-Econometrics-Project/
│
├── README.md                              this file
├── PPD-Econometrics-Project.Rproj         R project (open in RStudio)
├── setup.R                                installs the R packages we use
├── .Rprofile                              R startup settings
├── .gitignore                             files Git should ignore
├── .github/
│   └── workflows/
│       └── fetch_replication_package.yml  downloaded the replication package from Zenodo
│
├── admin/                                 course and team organisation
│   ├── course_documents/
│   │   ├── Econometrics_Project_Syllabus_2026-27.pdf
│   │   └── Topics_PPD_Econometrics_2026-27.pdf
│   ├── project_requirements.md            Topic 2, deliverables, deadlines, grading
│   └── meeting_notes.md                   team and advisor meetings
│
├── replication_package/                   the authors' original package (do not edit)
│   ├── README.md                          source and contents of the package
│   ├── FILE_LIST.txt                      every file in the package
│   └── original/
│       └── _replication/
│           ├── README.pdf                 authors' instructions
│           ├── variables.csv              variable descriptions
│           ├── drive/fiscal_capacity/
│           │   ├── source/raw/data_raw/   raw data (CSV files, city border maps)
│           │   └── output/derived_large/data_prepare/   prepared datasets (.dta)
│           └── source/
│               ├── derived_large/         code that builds the datasets
│               │   ├── data_prepare/
│               │   ├── data_main/
│               │   └── compile.do
│               ├── analysis/              code for every table and figure
│               │   ├── TerritoriesPrediction/
│               │   ├── TerritoriesSurvival/
│               │   ├── TerritoriesSize/
│               │   ├── TerritoriesMarriages/
│               │   ├── TerritoriesMaps/
│               │   ├── CitiesCompactness/
│               │   ├── CitiesConstruction/
│               │   ├── CitiesSecondaryRule/
│               │   ├── CitiesWarfare/
│               │   ├── Mediation/
│               │   ├── Robustness/
│               │   ├── descriptive/
│               │   ├── AnalysisLibrary.R
│               │   ├── Compile.R
│               │   └── compile.do
│               └── lib/                   helper programs (R and Stata)
│
├── brainstorming/
│   └── ideas.md                           ideas, candidate questions, open issues
│
├── literature/
│   ├── papers/
│   │   └── Cantoni_Mohr_Weigand_2024_Econometrica.pdf
│   ├── literature_notes.md                reading notes
│   └── references.bib                     bibliography
│
├── methods/
│   └── methods_notes.md                   notes on econometric methods
│
├── code/
│   ├── replication/                       our R code reproducing the paper
│   └── analysis/                          our R code for our own analysis
│
├── data/
│   ├── raw/                               new external data we collect
│   └── derived/                           datasets created by our code
│
├── output/
│   ├── figures/
│   └── tables/
│
├── writing/                               outline, working paper, final report
│   └── README.md
│
└── presentations/                         slides for Sessions 2 and 3 and the oral exam
```

## Replication package

Official source: Zenodo, <https://doi.org/10.5281/zenodo.13141937> (v1, 2024). Kept exactly as
published.
