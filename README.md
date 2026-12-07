# PPD Econometrics Project — Credibility of Empirical Findings in Economic History

Team repository for the PPD Econometrics Project (academic year 2026–27),
**Topic 2: How to assess the credibility of empirical findings in economic history?**

Case study: Cantoni, D., Mohr, C. & Weigand, M. (2024). *The Rise of Fiscal Capacity:
Administration and State Consolidation in the Holy Roman Empire.* Econometrica, 92(5), 1439–1472.
<https://doi.org/10.3982/ECTA20612>

> Our research question and methodology are **not decided yet**. This repository is
> organised so that we can explore, discuss and record those decisions as we go.

---

## Folder structure

```
PPD-Econometrics-Project/
├── README.md                    ← you are here
├── PPD-Econometrics-Project.Rproj  ← open this in RStudio
├── setup.R                      ← run once to set up the R environment
├── .Rprofile                    ← activates renv automatically (once set up)
├── .github/workflows/           one-off job that fetched the package from Zenodo
│
├── admin/                       course requirements, deadlines, advisor meetings
│   ├── course_documents/        syllabus + topic list (original PDFs)
│   ├── project_requirements.md  what the course asks of us (Topic 2 + deliverables)
│   └── meeting_notes.md         team and advisor meeting log
│
├── replication_package/         ORIGINAL authors' package — READ-ONLY
│   ├── README.md                source, DOI, checksum, licence
│   └── original/                unmodified files from Zenodo
│
├── brainstorming/               early ideas, candidate questions, open issues
├── literature/                  papers (PDFs), reading notes, bibliography
│   ├── papers/
│   ├── literature_notes.md
│   └── references.bib
├── methods/                     notes on econometric methods we investigate
│
├── data/
│   ├── raw/                     any NEW external data we collect (as downloaded)
│   └── derived/                 datasets produced by our code (reproducible)
├── code/
│   ├── replication/             our R code reproducing the paper's results
│   └── analysis/                our R code for our own empirical work
├── output/
│   ├── figures/                 figures produced by code
│   └── tables/                  tables produced by code
│
├── writing/                     outline, working paper, final report
└── presentations/               slides for Session 2, Session 3, oral exam
```

## Where to work

| Stage of the project            | Folder                                   |
|---------------------------------|------------------------------------------|
| Initial brainstorming           | `brainstorming/`                         |
| Literature review               | `literature/`                            |
| Methodological research         | `methods/`                               |
| Replication                     | `code/replication/` (reads from `replication_package/original/`) |
| Empirical analysis              | `code/analysis/` → results in `output/`  |
| Academic writing                | `writing/`                               |
| Presentation preparation        | `presentations/`                         |
| Deadlines, advisor feedback     | `admin/`                                 |

## Ground rules

1. **Never edit `replication_package/original/`.** It is the authors' package exactly as
   published. To change or extend anything, write our own code in `code/` that *reads*
   from it and *writes* to `data/derived/` or `output/`.
2. **Everything in `data/derived/` and `output/` must be reproducible** from a script in `code/`.
   Name scripts with a number prefix so the run order is obvious
   (e.g. `01_load_data.R`, `02_main_tables.R`).
3. **Use relative paths** via the `here` package — e.g. `here::here("replication_package", "original")` —
   never `C:/Users/...` or `setwd()`.
4. **Record decisions.** When the team settles a question (research question, method,
   sample choice), note it with the date in the relevant `.md` file or in `admin/meeting_notes.md`.
5. **Small, frequent commits** with clear messages. Pull before you start, push when you stop.

## Getting started

1. **Install** [R](https://cran.r-project.org/) (≥ 4.3), [RStudio](https://posit.co/download/rstudio-desktop/)
   and [Git](https://git-scm.com/).
2. **Clone** the repository:
   ```bash
   git clone https://github.com/<owner>/PPD-Econometrics-Project.git
   ```
3. **Open** `PPD-Econometrics-Project.Rproj` in RStudio (this sets the working directory).
4. **Run the setup once** in the R console:
   ```r
   source("setup.R")
   ```
   This initialises [`renv`](https://rstudio.github.io/renv/) (a project-specific package
   library) and installs the core packages. The first person to run it should commit the
   generated `renv.lock`; everyone else then runs `renv::restore()` to get identical versions.
5. **Read** `admin/project_requirements.md` and the replication package's own README
   in `replication_package/original/`.

When you add a package: `install.packages("pkg")`, then `renv::snapshot()`, and commit `renv.lock`.

## Software note

The original replication package was written by the authors in **Stata and R**. Our own work
is in **R only**. Running the authors' Stata code is not needed for our workflow, but their
code remains the reference for how every variable and estimate was built.

## Key dates (from the syllabus)

| Date            | Milestone                                   |
|-----------------|---------------------------------------------|
| Fri 11 Dec 2026 | Project outline due (2–3 pages)             |
| Week of 14 Dec  | Advisor meeting                             |
| Fri 5 Feb 2027  | Working paper due                           |
| Thu 11 Feb 2027 | Session 2 — methodology & first results     |
| Early March     | Advisor meeting                             |
| 23 Mar 2027     | Session 3 — oral presentation               |
| Fri 16 Apr 2027 | Final written report due                    |
| Wed 21 Apr 2027 | Oral examination                            |

Full details: `admin/project_requirements.md`.
