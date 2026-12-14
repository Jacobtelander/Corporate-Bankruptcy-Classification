# Runs the whole analysis from raw data to results.
# Run from the project root:  Rscript run_all.R

scripts <- c(
  "R/00_download_data.R",
  "R/01_split.R",
  "R/02_preprocess.R",
  "R/03_logreg.R",
  "R/04_random_forest.R",
  "R/05_neural_net.R",
  "R/06_evaluate.R",
  "R/07_error_analysis.R"
)

for (s in scripts) {
  cat("\n#####", s, "#####\n")
  source(s, echo = FALSE)
}
