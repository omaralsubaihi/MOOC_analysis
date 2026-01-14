
# Set CRAN mirror
options(repos = c(CRAN = "https://cloud.r-project.org"))

# Activate renv
source("renv/activate.R")

# Install pkgs
renv::restore(confirm = FALSE)

# Load ProjectTemplate
library(ProjectTemplate)
migrate.project()
load.project()
