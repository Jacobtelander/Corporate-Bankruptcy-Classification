# Preprocessing, fitted on the TRAINING data only and then applied to the
# test data:
#   1. clean column names
#   2. drop columns that are constant in the training set
#   3. standardise (used by logistic regression and the neural network;
#      the random forest uses the unstandardised features)

source("R/utils.R")

raw   <- read.csv(path_raw, check.names = FALSE)
split <- readRDS(path_split)

y <- raw[["Bankrupt?"]]
x <- raw[, names(raw) != "Bankrupt?"]
names(x) <- make.names(trimws(names(x)), unique = TRUE)

x_train <- x[split$train_idx, ]
x_test  <- x[split$test_idx, ]

# 1. Constant columns
constant <- vapply(x_train, function(col) length(unique(col)) == 1, logical(1))
if (any(constant)) cat("Dropping constant columns:", names(x_train)[constant], "\n")
x_train <- x_train[, !constant]
x_test  <- x_test[, !constant]

# TODO: inspect extreme values, e.g. summary(x_train), and decide whether
# some features should be log-transformed before standardising.

# 3. Standardisation with training means and standard deviations
mu    <- vapply(x_train, mean, numeric(1))
sigma <- vapply(x_train, sd, numeric(1))
standardise <- function(df) as.matrix(sweep(sweep(df, 2, mu, "-"), 2, sigma, "/"))

saveRDS(list(
  x_train     = x_train,              # raw scale (random forest)
  x_test      = x_test,
  x_train_std = standardise(x_train), # standardised (logreg, neural net)
  x_test_std  = standardise(x_test),
  y_train     = y[split$train_idx],
  y_test      = y[split$test_idx],
  folds       = split$folds
), path_processed)

cat("Features kept:", ncol(x_train), "\n")
