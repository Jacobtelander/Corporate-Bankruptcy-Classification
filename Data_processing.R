
library(readr)
raw <- read_csv("data.csv")
View(raw)

names(raw) <- trimws(names(raw))

dim(raw)                          # 6819 96
table(raw$`Bankrupt?`)            # 6599 / 220
sum(is.na(raw)); sum(duplicated(raw))   # 0, 0

x <- raw[, -1]
extreme_cols <- names(x)[sapply(x, max) > 1]
length(extreme_cols)              # 24
sapply(x[extreme_cols], function(v) sum(v > 1))   # antal extremvärden per variabel




y <- raw$`Bankrupt?`
X <- as.matrix(raw[, -1])

# 1. Remove the constant column
X <- X[, colnames(X) != "Net Income Flag"]

# 2. Cap extreme values: all valid ratios lie in [0, 1], but 24 columns
#    contain values of 1e5-1e10. A fixed rule, so it can be applied before the split.
X[X > 1] <- 1

# 3. Stratified train/test split, 25% test
set.seed(4711)
test_idx <- c(sample(which(y == 1), round(0.25 * sum(y == 1))),
              sample(which(y == 0), round(0.25 * sum(y == 0))))
X_train <- X[-test_idx, ];  y_train <- y[-test_idx]
X_test  <- X[test_idx, ];   y_test  <- y[test_idx]

# 4. Standardise with the training means and standard deviations
X_train <- scale(X_train)
X_test  <- scale(X_test, center = attr(X_train, "scaled:center"),
                 scale  = attr(X_train, "scaled:scale"))

# 5. Five stratified CV folds on the training data (shared by all models)
fold <- integer(length(y_train))
fold[y_train == 1] <- sample(rep(1:5, length.out = sum(y_train == 1)))
fold[y_train == 0] <- sample(rep(1:5, length.out = sum(y_train == 0)))

# 6. Class weight for bankrupt firms (non-bankrupt = 1)
w_bankrupt <- sum(y_train == 0) / sum(y_train == 1)



# Checks
dim(X_train); dim(X_test)      # 5114 x 94, 1705 x 94
sum(y_train); sum(y_test)      # 165, 55
table(fold, y_train)           # 33 bankrupt per fold
w_bankrupt                     # about 30

