#### BASELINE MODEL - ELASTIC NET LOGISTIC REGRESSION ####----------------------
library(glmnet)

# 1. Fit model
elastic_net <- glmnet(X_train_raw, y_train, 
                      family = "binomial",
                      alpha = 0.5, lambda = 0.01)

elastic_net_coef <- coefficients(elastic_net)
sum(elastic_net_coef[-1, ] != 0)

# 2. Checking cross-validation folds
table(fold, y_train)

# 3. Define evaluation metrics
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

# 4. Implementing the cross-validation
glmnet_cv <- function(fold, X, y, lambda_values, alpha) {
  
  y <- as.numeric(y)
  fold_pr_auc <- matrix(0, nrow = 5,
                        ncol = length(lambda_values))
  
  for (k in 1:5) {
    
    X_trainfold <- X[fold != k, , drop = FALSE]
    X_valfold <- X[fold == k, , drop = FALSE]
    y_trainfold <- y[fold != k]
    y_valfold <- y[fold == k]
    
    mod <- glmnet(X_trainfold, y_trainfold,
                  family = "binomial",
                  alpha = alpha,
                  lambda = lambda_values)
    
    if (mod$jerr != 0 ||
        length(mod$lambda) != length(lambda_values)) {
      stop(paste("Incomplete model fit in fold", k))
    }
    
    pred_y_valfold <- predict(mod,
                              newx = X_valfold,
                              type = "response")
    
    for (j in seq_along(lambda_values)) {
      
      fold_pr_auc[k, j] <- pr_auc(y_valfold,
                               pred_y_valfold[, j])
    }
  }
  
  return(colMeans(fold_pr_auc))
}

# 5. Testing function
lambda_values <- 10^seq(0, -3, length.out = 50)

test_cv <- glmnet_cv(fold, X_train_raw, y_train,
                     lambda_values, alpha = 0.5)
test_cv

# 6. Hyperparameter tuning
alpha_values <- c(0, 0.25, 0.5, 0.75, 1)

## 6.1 Cross-validation
cv_pr_auc <- sapply(alpha_values, function(alpha) {
  
    glmnet_cv(fold, X_train_raw, y_train, lambda_values, alpha)
})

## 6.2 Extracting the best combination of hyperparameters

# Identify highest mean PR-AUC
best_value <- which(cv_pr_auc == max(cv_pr_auc),
                    arr.ind = TRUE)[1,]

# Taking out best hyperparameters
best_lambda <- lambda_values[best_value[1]]
best_alpha <- alpha_values[best_value[2]]

# Results
c(best_lambda, best_alpha, max(cv_pr_auc))

## 7. Refit the model using the extracted hyperparameter values
refitted_model <- glmnet(X_train_raw, y_train,
                         family = "binomial",
                         alpha = best_alpha,
                         lambda = lambda_values)

# Extract the coefficients
elastic_net_coef <- coefficients(refitted_model,
                                 s = best_lambda)

# Count non-zero predictor coefficients
sum(elastic_net_coef[-1,] !=0)

# 8. Results
results <- data.frame(
  Alpha = best_alpha,
  Lambda = best_lambda,
  Mean_cv_pr_auc = max(cv_pr_auc),
  Non_zero_coefficients = sum(elastic_net_coef[-1,] !=0)
)

results

# 9. Final model evaluation
pred_y_test <- as.numeric(
  predict(refitted_model,
          newx = X_test_raw,
          s = best_lambda,
          type = "response")
)

elastic_net_results <- evaluate_model(
  name = "Elastic Net",
  y = y_test,
  p = pred_y_test,
  threshold = 0.5
)

elastic_net_results 
