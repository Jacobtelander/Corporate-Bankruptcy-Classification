# Creates ONE stratified train/test split and ONE set of stratified CV folds
# on the training data. All three models read these, so they are compared
# on exactly the same data.

source("R/utils.R")

raw <- read.csv(path_raw, check.names = FALSE)
y <- raw[["Bankrupt?"]]

set.seed(SEED)

# Stratified 25% test set: sample within each class separately.
test_share <- 0.25
test_idx <- c(
  sample(which(y == 1), round(test_share * sum(y == 1))),
  sample(which(y == 0), round(test_share * sum(y == 0)))
)
train_idx <- setdiff(seq_along(y), test_idx)

# Stratified 5-fold CV on the training set.
k <- 5
y_train <- y[train_idx]
folds <- integer(length(train_idx))
for (cls in c(0, 1)) {
  pos <- which(y_train == cls)
  folds[pos] <- sample(rep(seq_len(k), length.out = length(pos)))
}

saveRDS(list(train_idx = sort(train_idx), test_idx = sort(test_idx),
             folds = folds[order(train_idx)]), path_split)

cat("Train:", length(train_idx), "(", sum(y[train_idx]), "bankrupt )\n")
cat("Test: ", length(test_idx),  "(", sum(y[test_idx]),  "bankrupt )\n")
print(table(fold = folds, y = y_train))
