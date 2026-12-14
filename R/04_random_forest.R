# =============================================================================
# 04 Random forest                              Owner: ____________________
# =============================================================================
# Suggested package: ranger
#
# What this script receives (same for every model):
#   d$x_train, d$x_test          features on the ORIGINAL scale (data frames);
#                                trees do not need standardisation
#   d$y_train, d$y_test          0/1 labels (1 = bankrupt)
#   d$folds                      shared CV fold (1-5) for every training row
#   obs_weights(y)               class weights per observation (utils.R)
#   pr_auc(y, score)             the tuning metric (utils.R)
#
# What this script MUST produce, by calling save_predictions() at the end:
#   oof_score   out-of-fold predicted probabilities for ALL training rows,
#               made with the chosen hyperparameters and the shared folds
#   test_score  predicted probabilities for the test set from a model refitted
#               on the full training set
#   threshold   choose_threshold(d$y_train, oof_score)
#   best_params named list of the chosen hyperparameters (for the report)
#
# Rules that keep the comparison fair:
#   - tune ONLY with d$folds; never look at d$y_test
#   - choose hyperparameters by mean CV PR-AUC
#   - use class weights (obs_weights) for the imbalance
#   - set the seed (SEED from utils.R) for reproducible forests
#   - report every hyperparameter value in the paper, not software defaults
# =============================================================================

source("R/utils.R")
d <- readRDS(path_processed)
x <- d$x_train; y <- d$y_train; folds <- d$folds
k <- max(folds)

# ---- TODO: define the tuning grid (e.g. mtry, min.node.size; fix num.trees) -


# ---- TODO: cross-validation with the shared folds ---------------------------
# for (f in seq_len(k)) {
#   tr <- folds != f
#   ... fit on x[tr, ], y[tr]; predict probabilities on x[!tr, ] ...
# }


# ---- TODO: pick the best hyperparameters, refit on all training data --------


# ---- Save in the common format ----------------------------------------------
# save_predictions("random_forest",
#                  oof_score   = oof_best,
#                  test_score  = test_score,
#                  threshold   = choose_threshold(y, oof_best),
#                  best_params = list(mtry = ..., min.node.size = ..., num.trees = ...))
