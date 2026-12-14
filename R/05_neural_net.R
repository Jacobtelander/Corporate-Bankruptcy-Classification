# =============================================================================
# 05 Feedforward neural network                 Owner: ____________________
# =============================================================================
# Suggested package: keras3 (first time: keras3::install_keras())
#
# What this script receives (same for every model):
#   d$x_train_std, d$x_test_std  standardised features (matrices)
#   d$y_train, d$y_test          0/1 labels (1 = bankrupt)
#   d$folds                      shared CV fold (1-5) for every training row
#   class_weights(y)             class weights as c(`0` = w0, `1` = w1) (utils.R)
#   pr_auc(y, score)             the tuning metric (utils.R)
#
# What this script MUST produce, by calling save_predictions() at the end:
#   oof_score   out-of-fold predicted probabilities for ALL training rows,
#               made with the chosen hyperparameters and the shared folds
#   test_score  predicted probabilities for the test set from a model refitted
#               on the full training set
#   threshold   choose_threshold(d$y_train, oof_score)
#   best_params named list of the chosen hyperparameters, incl. epochs used
#
# Rules that keep the comparison fair:
#   - tune ONLY with d$folds; never look at d$y_test
#   - early stopping needs a validation set: take it from the TRAINING part
#     of each fold (e.g. a stratified 20%), never from the held-out fold or
#     the test set
#   - choose hyperparameters by mean CV PR-AUC
#   - use class weights for the imbalance
#   - set seeds (keras3::set_random_seed(SEED)) for reproducibility
#   - report architecture, optimiser, learning rate, batch size, epochs and
#     regularisation in the paper, not software defaults
# =============================================================================

source("R/utils.R")
d <- readRDS(path_processed)
x <- d$x_train_std; y <- d$y_train; folds <- d$folds
k <- max(folds)

# ---- TODO: define the tuning grid (e.g. units, layers, dropout) -------------


# ---- TODO: function that builds and fits one network ------------------------


# ---- TODO: cross-validation with the shared folds ---------------------------
# for (f in seq_len(k)) {
#   tr <- folds != f
#   ... fit on x[tr, ], y[tr] (with an inner validation split for early
#       stopping); predict on x[!tr, ] ...
# }


# ---- TODO: pick the best hyperparameters, refit on all training data --------


# ---- Save in the common format ----------------------------------------------
# save_predictions("neural_net",
#                  oof_score   = oof_best,
#                  test_score  = test_score,
#                  threshold   = choose_threshold(y, oof_best),
#                  best_params = list(units = ..., layers = ..., dropout = ...,
#                                     learning_rate = ..., epochs = ...))
