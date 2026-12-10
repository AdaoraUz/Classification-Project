# Classification Tree for Credit Card Default

library(dplyr)
library(janitor)
library(tree)

credit <- read.csv("credit_clean.csv", stringsAsFactors = TRUE)

# Same seed and split as the other models so the comparison is fair
set.seed(1)
train <- sample(1:nrow(credit), 0.7 * nrow(credit))
credit_train <- credit[train, ]
credit_test <- credit[-train, ]

# The tree splits the data into regions using the predictor and cut-off that best 
# separates No and Yes (reduces node impurity, measured by deviance / cross-entropy). 
# Each final region (leaf) predicts the majority class.
tree_fit <- tree(default ~ ., data = credit_train)
summary(tree_fit)

# Notes: summary shows which variables were actually used, the number of terminal
# nodes (leaves) and the training misclassification error rate

plot(tree_fit)
text(tree_fit, pretty = 0)

# Print the full tree (each split, number of observations, deviance and class proportions)
tree_fit

# Predictions on the test set
tree_pred <- predict(tree_fit, credit_test, type = "class")

tree_table <- table(tree_pred, credit_test$default)
tree_table

# Accuracy
tree_accuracy <- mean(tree_pred == credit_test$default)
tree_accuracy

# Sensitivity and specificity
tree_sensitivity <- tree_table["Yes", "Yes"] / sum(tree_table[, "Yes"])
tree_sensitivity

tree_specificity <- tree_table["No", "No"] / sum(tree_table[, "No"])
tree_specificity

# ---- Pruning with cross-validation ----
# cv.tree() uses cross-validation to find the tree size with the lowest misclassification error. 
# A smaller (pruned) tree is easier to interpret and less likely to overfit.

set.seed(3)
cv_tree <- cv.tree(tree_fit, FUN = prune.misclass)
names(cv_tree)
cv_tree

# dev here is the number of cross-validation errors for each tree size
par(mfrow = c(1, 2))
plot(cv_tree$size, cv_tree$dev, type = "b")
plot(cv_tree$k, cv_tree$dev, type = "b")
par(mfrow = c(1, 1))

pruned_tree <- prune.misclass(tree_fit, best = 4)

plot(pruned_tree)
text(pruned_tree, pretty = 0)

pruned_pred <- predict(pruned_tree, credit_test, type = "class")

pruned_table <- table(pruned_pred, credit_test$default)
pruned_table

mean(pruned_pred == credit_test$default)
pruned_table["Yes", "Yes"] / sum(pruned_table[, "Yes"])
pruned_table["No", "No"] / sum(pruned_table[, "No"])

# Trying a lower threshold
# type = "vector" gives the proportion of No and Yes in the leaf each customer falls into,
# which is used as the predicted probability of default
tree_probs <- predict(tree_fit, credit_test, type = "vector")[, "Yes"]
tree_pred_03 <- ifelse(tree_probs > 0.3, "Yes", "No")

tree_table_03 <- table(tree_pred_03, credit_test$default)
tree_table_03

mean(tree_pred_03 == credit_test$default)
tree_table_03["Yes", "Yes"] / sum(tree_table_03[, "Yes"])
tree_table_03["No", "No"] / sum(tree_table_03[, "No"])
