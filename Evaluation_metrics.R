# Area under the precision-recall curve (average precision).
# Firms with the same predicted probability are treated as one group,
# so the result does not depend on the order of the observations.
pr_auc <- function(y, p) {
  thresholds <- sort(unique(p), decreasing = TRUE)
  tp        <- sapply(thresholds, function(t) sum(y == 1 & p >= t))  # true positives
  n_flagged <- sapply(thresholds, function(t) sum(p >= t))           # firms flagged
  precision <- tp / n_flagged
  recall    <- tp / sum(y == 1)
  sum(diff(c(0, recall)) * precision)    # sum of precision x increase in recall
}

                      

evaluate_model <- function(name, y, p, threshold = 0.5) {
  pred <- as.integer(p >= threshold)
  tp <- sum(pred == 1 & y == 1)
  fp <- sum(pred == 1 & y == 0)
  fn <- sum(pred == 0 & y == 1)
  precision <- if (tp + fp == 0) NA else tp / (tp + fp)   # undefined if nothing is flagged
  data.frame(Model = name, PR_AUC = pr_auc(y, p),
             Precision = precision, Recall = tp / (tp + fn),
             TP = tp, FP = fp, FN = fn)
}
