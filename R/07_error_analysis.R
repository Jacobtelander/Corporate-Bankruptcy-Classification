# Error analysis: lists the missed bankruptcies (false negatives) and false
# alarms (false positives) for each model, compares a few key ratios with
# typical bankrupt and healthy firms, and checks error rates by group for
# the ethics discussion.

source("R/utils.R")

d <- readRDS(path_processed)
x_test <- d$x_test; y_test <- d$y_test
models <- c("logreg", "random_forest", "neural_net")
models <- models[file.exists(sapply(models, path_pred))]

# Key ratios to inspect (matched by name; adjust after looking at names(x_test))
find_col <- function(pattern) grep(pattern, names(x_test), value = TRUE)[1]
key_cols <- na.omit(c(
  debt_ratio = find_col("^Debt.ratio"),
  roa        = find_col("^ROA.A"),
  net_worth  = find_col("Net.worth.Assets"),
  liab_flag  = find_col("Liability.Assets.Flag")
))

pred_class <- sapply(models, function(m) {
  p <- readRDS(path_pred(m))
  as.integer(p$test_score >= p$threshold)
})

# Typical values for reference
cat("\nMedian key ratios in the test set:\n")
print(aggregate(x_test[, key_cols], list(bankrupt = y_test), median))

for (m in models) {
  fn <- which(y_test == 1 & pred_class[, m] == 0)
  fp <- which(y_test == 0 & pred_class[, m] == 1)
  cat("\n====", m, "====\n")
  cat("Missed bankruptcies:", length(fn), "  False alarms:", length(fp), "\n")
  cat("Missed bankruptcies (key ratios):\n")
  print(x_test[fn, key_cols])
  set.seed(SEED)
  cat("Random sample of false alarms (key ratios):\n")
  print(x_test[sample(fp, min(10, length(fp))), key_cols])
}

# Bankruptcies missed by every model
missed_by_all <- which(y_test == 1 & rowSums(pred_class) == 0)
cat("\nBankruptcies missed by all models:", length(missed_by_all), "\n")
print(x_test[missed_by_all, key_cols])

# Group check for the ethics paragraph: recall and false-alarm rate by the
# flag for liabilities exceeding assets
if (!is.na(key_cols["liab_flag"])) {
  group <- x_test[[key_cols["liab_flag"]]]
  by_group <- do.call(rbind, lapply(models, function(m) {
    do.call(rbind, lapply(sort(unique(group)), function(g) {
      in_g <- group == g
      data.frame(
        model = m, liability_flag = g, n = sum(in_g),
        n_bankrupt = sum(y_test[in_g]),
        recall = if (sum(y_test[in_g]) > 0)
          mean(pred_class[in_g & y_test == 1, m]) else NA,
        false_alarm_rate = mean(pred_class[in_g & y_test == 0, m])
      )
    }))
  }))
  print(by_group, digits = 3)
  write.csv(by_group, "output/tables/errors_by_group.csv", row.names = FALSE)
}
