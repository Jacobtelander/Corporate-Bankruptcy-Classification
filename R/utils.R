# Shared helper functions used by every model script, so that all three
# models are tuned and evaluated with exactly the same code.

SEED <- 2026

# ---- Paths -----------------------------------------------------------------
path_raw       <- "data/raw/data.csv"
path_split     <- "data/processed/split.rds"
path_processed <- "data/processed/processed.rds"
path_pred      <- function(model) file.path("output", "predictions", paste0(model, ".rds"))

# ---- Metrics ---------------------------------------------------------------

# Average precision (area under the precision-recall curve, step-wise).
# y: 0/1 vector, score: predicted probability of bankruptcy.
pr_auc <- function(y, score) {
  ord <- order(score, decreasing = TRUE)
  y <- y[ord]
  tp <- cumsum(y)
  precision <- tp / seq_along(y)
  sum(precision[y == 1]) / sum(y)
}

# Precision-recall curve as a data frame (for plotting).
pr_curve <- function(y, score) {
  ord <- order(score, decreasing = TRUE)
  y <- y[ord]
  tp <- cumsum(y)
  data.frame(
    recall    = c(0, tp / sum(y)),
    precision = c(1, tp / seq_along(y))
  )
}

# Precision, recall and F1 at a given threshold.
metrics_at <- function(y, score, threshold) {
  pred <- as.integer(score >= threshold)
  tp <- sum(pred == 1 & y == 1)
  fp <- sum(pred == 1 & y == 0)
  fn <- sum(pred == 0 & y == 1)
  precision <- if (tp + fp == 0) NA_real_ else tp / (tp + fp)
  recall    <- tp / (tp + fn)
  f1 <- if (is.na(precision) || precision + recall == 0) 0 else
    2 * precision * recall / (precision + recall)
  c(precision = precision, recall = recall, f1 = f1, tp = tp, fp = fp, fn = fn)
}

# Threshold that maximises F1. Must be called on OUT-OF-FOLD training
# predictions, never on the test set.
choose_threshold <- function(y, score) {
  candidates <- sort(unique(score))
  f1 <- vapply(candidates, function(t) metrics_at(y, score, t)[["f1"]], numeric(1))
  candidates[which.max(f1)]
}

# Percentile bootstrap confidence interval for any metric(y, score).
# Resamples stratified by class so every replicate contains bankruptcies.
bootstrap_ci <- function(y, score, metric = pr_auc, B = 2000, level = 0.95) {
  set.seed(SEED)
  pos <- which(y == 1); neg <- which(y == 0)
  stats <- replicate(B, {
    idx <- c(sample(pos, replace = TRUE), sample(neg, replace = TRUE))
    metric(y[idx], score[idx])
  })
  alpha <- (1 - level) / 2
  quantile(stats, c(alpha, 1 - alpha), names = FALSE)
}

# ---- Class weights ---------------------------------------------------------

# Weights inversely proportional to class frequency, so both classes
# contribute equally to the loss.
class_weights <- function(y) {
  n <- length(y)
  w1 <- n / (2 * sum(y == 1))
  w0 <- n / (2 * sum(y == 0))
  c(`0` = w0, `1` = w1)
}

obs_weights <- function(y) {
  w <- class_weights(y)
  ifelse(y == 1, w[["1"]], w[["0"]])
}

# ---- Saving predictions ----------------------------------------------------

# Every model script saves the same structure, which 06_evaluate.R reads.
save_predictions <- function(model, oof_score, test_score, threshold, best_params) {
  # Checks that every model delivers the same thing
  d <- readRDS(path_processed)
  oof_score  <- as.numeric(oof_score)
  test_score <- as.numeric(test_score)
  stopifnot(
    "oof_score must have one value per training row" = length(oof_score) == length(d$y_train),
    "test_score must have one value per test row"    = length(test_score) == length(d$y_test),
    "scores must be probabilities in [0, 1]"         = all(oof_score >= 0 & oof_score <= 1, na.rm = TRUE) &&
                                                       all(test_score >= 0 & test_score <= 1, na.rm = TRUE),
    "scores must not contain NA"                     = !anyNA(oof_score) && !anyNA(test_score),
    "best_params must be a named list"               = is.list(best_params) && !is.null(names(best_params))
  )
  cat(sprintf("%s: CV PR-AUC (out-of-fold) = %.3f, threshold = %.3f\n",
              model, pr_auc(d$y_train, oof_score), threshold))
  dir.create(dirname(path_pred(model)), recursive = TRUE, showWarnings = FALSE)
  saveRDS(list(
    model       = model,
    oof_score   = oof_score,   # out-of-fold predictions on the training set
    test_score  = test_score,  # predictions on the held-out test set
    threshold   = threshold,   # chosen from oof_score
    best_params = best_params
  ), path_pred(model))
}
