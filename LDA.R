# Linear Discriminant Analysis (LDA) for Credit Card Default

library(dplyr)
library(janitor)
library(MASS)

credit <- read.csv("credit_clean.csv", stringsAsFactors = TRUE)

# Same seed and split as the logistic regression so the comparison is fair
set.seed(1)
train <- sample(1:nrow(credit), 0.7 * nrow(credit))
credit_train <- credit[train, ]
credit_test <- credit[-train, ]

dim(credit_train)
dim(credit_test)

# LDA assumes the predictors in each class (No/Yes) follow a multivariate normal
# distribution with the SAME covariance matrix for both classes, and uses Bayes' theorem
# to estimate P(default = Yes | X). This gives a linear decision boundary.
lda_fit <- lda(default ~ ., data = credit_train)
lda_fit

# Notes:
# Prior probabilities of groups = proportion of No and Yes in the training data (about 0.78 / 0.22)
# Group means = average of each predictor for defaulters and non-defaulters
# Coefficients of linear discriminant = how each predictor is weighted in the
#   linear combination used to separate the two groups

# Plot of the linear discriminant for each group 
# Little overlap between the two histograms = good separation
plot(lda_fit)

# predict() returns a list: class (predicted class), posterior (probabilities)
# and x (the linear discriminant values)
lda_pred <- predict(lda_fit, newdata = credit_test)
names(lda_pred)

lda_class <- lda_pred$class

# Confusion matrix and test error
lda_table <- table(lda_class, credit_test$default)
lda_table

# Accuracy
lda_accuracy <- mean(lda_class == credit_test$default)
lda_accuracy

# Sensitivity = proportion of actual defaulters correctly predicted
lda_sensitivity <- lda_table["Yes", "Yes"] / sum(lda_table[, "Yes"])
lda_sensitivity

# Specificity = proportion of actual non-defaulters correctly predicted
lda_specificity <- lda_table["No", "No"] / sum(lda_table[, "No"])
lda_specificity

# Trying a lower threshold
# predict() uses a 0.5 posterior probability by default.
# As with logistic regression, a 0.3 threshold is tried to catch more defaulters.
# posterior[, "Yes"] is the predicted probability of default 
lda_pred_03 <- ifelse(lda_pred$posterior[, "Yes"] > 0.3, "Yes", "No")
lda_table_03 <- table(lda_pred_03, credit_test$default)
lda_table_03

mean(lda_pred_03 == credit_test$default)
lda_table_03["Yes", "Yes"] / sum(lda_table_03[, "Yes"])
lda_table_03["No", "No"] / sum(lda_table_03[, "No"])

