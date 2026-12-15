# Area under the precision-recall curve (average precision)
pr_auc <- function(y, p) {
  ord <- order(p, decreasing = TRUE)
  y <- y[ord]
  precision <- cumsum(y) / seq_along(y)
  sum(precision[y == 1]) / sum(y)
}

# One row of the final comparison table
evaluate_model <- function(name, y, p, threshold = 0.5) {
  pred <- as.integer(p >= threshold)
  tp <- sum(pred == 1 & y == 1)
  fp <- sum(pred == 1 & y == 0)
  fn <- sum(pred == 0 & y == 1)
  data.frame(Model = name, PR_AUC = pr_auc(y, p),
             Precision = tp / (tp + fp), Recall = tp / (tp + fn),
             TP = tp, FP = fp, FN = fn)
}
