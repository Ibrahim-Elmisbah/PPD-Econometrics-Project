# PPD Econometrics Project

**Topic 2: How to assess the credibility of empirical findings in economic history?**

We study the paper by Cantoni, Mohr & Weigand (2024), *The Rise of Fiscal Capacity*
(Econometrica). This folder holds everything for our project: the paper, the authors' data
and code, our notes, our R code, our report and our slides.

Our research question and methods are **not decided yet**.

---

## What's in each folder

```
PPD-Econometrics-Project/
│
├── README.md                  ← this guide
├── PPD-Econometrics-Project.Rproj   ← double-click to open the project in RStudio
├── setup.R                    ← run once to install the R packages
│
├── admin/                     course documents, deadlines, meeting notes
├── replication_package/       the authors' original data and code (DO NOT EDIT)
│
├── brainstorming/             early ideas and questions
├── literature/                papers we read (PDFs) and reading notes
├── methods/                   notes on econometric methods we look into
│
├── code/
│   ├── replication/           our R code to reproduce the paper
│   └── analysis/              our R code for our own analysis
├── data/                      data files created by our R code
├── output/                    tables and figures created by our R code
│
├── writing/                   project outline, working paper, final report
└── presentations/             slides for the sessions and the oral exam
```

**Start here:** read `admin/project_requirements.md`. It explains what the course expects and when.

---

## How to get started (first time only)

### 1. Install the software
- **R**: <https://cran.r-project.org/>
- **RStudio**: <https://posit.co/download/rstudio-desktop/>
- **GitHub Desktop**: <https://desktop.github.com/>. A simple app for syncing this folder, no commands needed.

### 2. Get the project on your computer
1. Open GitHub Desktop and sign in with your GitHub account.
2. Click **File → Clone repository**, choose **PPD-Econometrics-Project**, and click **Clone**.

You now have the project folder on your computer.

### 3. Open it in RStudio
Double-click the file **`PPD-Econometrics-Project.Rproj`** in the folder. RStudio opens with the
project ready.

The first time only, type this in the RStudio console and press Enter:

```r
source("setup.R")
```

It installs the R packages we use. It can take a few minutes.

---

## Everyday routine

GitHub Desktop is how we share our work. Think of it as "download the others' changes" and
"upload mine".

1. **Before you start working:** in GitHub Desktop, click **Fetch origin**, then **Pull origin**.
   This gets your teammates' latest changes.
2. **Work normally:** edit files, write notes, run R code.
3. **When you finish:** in GitHub Desktop,
   - write a short summary at the bottom left (e.g. "Added notes on Conley et al."),
   - click **Commit to main**,
   - click **Push origin**.

That's it. If GitHub Desktop warns about a "conflict" (two people edited the same lines), don't
panic. Ask the team before clicking anything.

---

## A few simple rules

1. **Don't edit anything in `replication_package/`.** Copy what you need, or read it with R code.
2. **Name R scripts with a number** so we know the order: `01_load_data.R`, `02_main_tables.R`, ...
3. **Write down decisions** (with the date) in `admin/meeting_notes.md`.
4. **Pull before you start, push when you stop.**

---

## Key dates

| Date | What |
|---|---|
| Fri 11 Dec 2026 | Project outline due (2–3 pages) |
| Fri 5 Feb 2027 | Working paper due |
| Thu 11 Feb 2027 | Session 2 |
| 23 Mar 2027 | Session 3 |
| Fri 16 Apr 2027 | Final report due |
| Wed 21 Apr 2027 | Oral exam |

---

<details>
<summary>Technical notes (you can skip this)</summary>

- **Replication package source:** Zenodo, <https://doi.org/10.5281/zenodo.13141937> (v1). It was
  downloaded automatically by `.github/workflows/fetch_replication_package.yml`, checked against
  the original file's checksum, and unzipped unchanged. Details are in `replication_package/README.md`.
- **The authors used Stata and R.** We work only in R.
- **R packages:** `setup.R` uses `renv`, which records the exact package versions in `renv.lock`, so
  everyone gets the same results. If you install a new package, run `renv::snapshot()` and commit
  `renv.lock`.
- **File paths:** in R code, use `here::here("folder", "file")` rather than full paths like `C:/Users/...`,
  so the code works on everyone's computer.
- `data/raw/` is for any new external data we collect; `data/derived/` is for data our code creates.

</details>
