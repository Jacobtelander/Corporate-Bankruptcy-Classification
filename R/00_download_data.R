# Downloads the Taiwanese Bankruptcy Prediction dataset from the UCI
# Machine Learning Repository (CC BY 4.0) into data/raw/data.csv.
# https://archive.ics.uci.edu/dataset/572/taiwanese+bankruptcy+prediction

source("R/utils.R")

if (!file.exists(path_raw)) {
  dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
  url <- "https://archive.ics.uci.edu/static/public/572/taiwanese+bankruptcy+prediction.zip"
  zip_file <- tempfile(fileext = ".zip")
  download.file(url, zip_file, mode = "wb")
  unzip(zip_file, files = "data.csv", exdir = "data/raw")
}

raw <- read.csv(path_raw, check.names = FALSE)
cat("Rows:", nrow(raw), " Columns:", ncol(raw), "\n")
print(table(raw[["Bankrupt?"]]))
