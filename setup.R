# setup.R — one-time R environment setup for the project.
# Run from the project root (open PPD-Econometrics-Project.Rproj first):
#   source("setup.R")
#
# - If renv.lock already exists (a teammate committed it): restores the exact same
#   package versions.
# - Otherwise: initialises renv, installs the core packages below and writes renv.lock.
#   Commit the resulting renv.lock and renv/activate.R so the others can restore.
#
# The core list is deliberately minimal: general-purpose tools for reading the
# replication data and keeping paths portable. Packages for specific econometric
# methods are added later, once the team has chosen them
# (install.packages("pkg"); renv::snapshot()).

core_packages <- c(
  "here",      # project-relative file paths
  "haven",     # read Stata .dta files from the replication package
  "tidyverse", # data manipulation and plotting
  "fixest"     # fixed-effects regressions, to reproduce the paper's TWFE estimates
)

if (!requireNamespace("renv", quietly = TRUE)) install.packages("renv")

if (file.exists("renv.lock")) {
  message("renv.lock found: restoring the team's package versions...")
  renv::restore(prompt = FALSE)
} else {
  message("No renv.lock yet: initialising renv and installing core packages...")
  renv::init(bare = TRUE, restart = FALSE)
  install.packages(core_packages)
  renv::snapshot(packages = c("renv", core_packages), prompt = FALSE)
  message("Done. Please commit renv.lock, .Rprofile and renv/activate.R.")
}
