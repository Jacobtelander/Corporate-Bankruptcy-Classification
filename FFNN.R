
library(readr)
raw <- read_csv(file.choose())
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

# 2. Extreme values. 24 indicators contain values between 5.8e5 and 1e10,
#    although all other values lie in [0, 1].
share_extreme <- colMeans(X > 1)                    # share of values above 1 per indicator

# 2a. Remove the 8 indicators where such values are common (18-88% of firms)
drop_cols <- names(share_extreme)[share_extreme > 0.10]
X <- X[, !colnames(X) %in% drop_cols]
drop_cols                                           # should list 8 indicators

# 2b. Cap the remaining rare extreme values (below 4% of firms) at 1
X[X > 1] <- 1

ncol(X)                                             # 94 - 8 = 86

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

#=============================================================================================
# Feed - forward - Neural Network:
# Load keras
library(keras3)
use_backend("tensorflow")

set_random_seed(4711)

# Build the model:
build_model <- function(units) {
  
  model <- keras_model_sequential(input_shape = c(86)) |>
    layer_dense(units = units, activation = "relu") |>
    layer_dense(units = 1, activation = "sigmoid")
  
  model |> compile(
    optimizer = optimizer_adam(learning_rate = 0.001),
    loss = "binary_crossentropy"
  )
  
  return(model)
}

model <- build_model(8)

summary(model)

# Class weights

weights_train <- ifelse(y_train == 1, w_bankrupt, 1)

# Check
table(weights_train)
