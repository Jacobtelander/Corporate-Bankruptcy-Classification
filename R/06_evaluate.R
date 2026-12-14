# Evaluates all three models on the test set with the same metrics:
# PR-AUC (with 95% bootstrap CI), and precision, recall and F1 at the
# threshold chosen from out-of-fold training predictions.
# Also plots the precision-recall curves with a colour-blind-friendly palette.

library(ggplot2)
source("R/utils.R")

d <- readRDS(path_processed)
y_test <- d$y_test
models <- c(logreg = "Logistic regression",
            random_forest = "Random forest",
            neural_net = "Neural network")
models <- models[file.exists(sapply(names(models), path_pred))]

rows <- list(); curves <- list()
for (m in names(models)) {
  p <- readRDS(path_pred(m))
  ci <- bootstrap_ci(y_test, p$test_score)
  at <- metrics_at(y_test, p$test_score, p$threshold)
  rows[[m]] <- data.frame(
    model     = models[[m]],
    pr_auc    = pr_auc(y_test, p$test_score),
    ci_low    = ci[1], ci_high = ci[2],
    threshold = p$threshold,
    precision = at[["precision"]], recall = at[["recall"]], f1 = at[["f1"]],
    tp = at[["tp"]], fp = at[["fp"]], fn = at[["fn"]]
  )
  curves[[m]] <- cbind(pr_curve(y_test, p$test_score), model = models[[m]])
}
results <- do.call(rbind, rows)
print(results, digits = 3)
write.csv(results, "output/tables/test_metrics.csv", row.names = FALSE)

# Okabe-Ito colour-blind-friendly palette
okabe_ito <- c("#E69F00", "#0072B2", "#009E73")
baseline <- mean(y_test)

plot <- ggplot(do.call(rbind, curves), aes(recall, precision, colour = model)) +
  geom_step(linewidth = 0.8) +
  geom_hline(yintercept = baseline, linetype = "dashed", colour = "grey50") +
  scale_colour_manual(values = okabe_ito) +
  labs(x = "Recall", y = "Precision", colour = NULL) +
  coord_cartesian(xlim = c(0, 1), ylim = c(0, 1)) +
  theme_minimal(base_size = 10) +   # match the report's body text size
  theme(legend.position = "bottom")

ggsave("output/figures/pr_curves.pdf", plot, width = 3.25, height = 3)
