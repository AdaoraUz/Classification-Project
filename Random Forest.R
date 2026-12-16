
library(randomForest)

credit <- read.csv("credit_clean.csv", stringsAsFactors = TRUE)

dim(credit)
table(credit$default)

# Train/test split (same as every other model) 
set.seed(1)
train <- sample(1:nrow(credit), 0.7 * nrow(credit))
credit_train <- credit[train, ]
credit_test <- credit[-train, ]

dim(credit_train)
dim(credit_test)

# Fit random forest
# mtry = number of predictors tried at each split
# importance = TRUE so we can look at which variables matter most
set.seed(2)
rf_fit <- randomForest(default ~ ., data = credit_train,
                       mtry = 5, importance = TRUE)
rf_fit

# Variable importance
importance(rf_fit)
varImpPlot(rf_fit)

# Notes: MeanDecreaseAccuracy = how much accuracy drops if that
# variable is shuffled. MeanDecreaseGini = how much it reduces
# node impurity across all trees. 

# Predict on test set (threshold 0.5)
rf_pred <- predict(rf_fit, newdata = credit_test)

tab_05 <- table(rf_pred, credit_test$default)
tab_05

# accuracy
mean(rf_pred == credit_test$default)

# sensitivity 
tab_05["Yes", "Yes"] / sum(tab_05[, "Yes"])

# specificity (non-defaulters cleared)
tab_05["No", "No"] / sum(tab_05[, "No"])

# Predict on test set (threshold 0.3)
# type = "prob" gives the proportion of trees voting for each class
rf_prob <- predict(rf_fit, newdata = credit_test, type = "prob")[, "Yes"]

rf_pred_03 <- ifelse(rf_prob > 0.3, "Yes", "No")

tab_03 <- table(rf_pred_03, credit_test$default)
tab_03

# accuracy
mean(rf_pred_03 == credit_test$default)

# sensitivity
tab_03["Yes", "Yes"] / sum(tab_03[, "Yes"])

# specificity
tab_03["No", "No"] / sum(tab_03[, "No"])

