library(dplyr)
library(janitor)
library(MASS)

# stringsAsFactors = TRUE turns SEX, EDUCATION, MARRIAGE and default back into factors
credit <- read.csv("credit_clean.csv", stringsAsFactors = TRUE)
summary(credit)

# The same seed and split will be used in every model so the comparison is fair.
set.seed(1)
train <- sample(1:nrow(credit), 0.7 * nrow(credit))
credit_train <- credit[train, ]
credit_test <- credit[-train, ]

dim(credit_train)
dim(credit_test)

# Check both sets have a similar default rate 
tabyl(credit_train, default)
tabyl(credit_test, default)

# Full logistic regression model
# family = binomial tells glm() to fit a logistic regression.
# default is a factor with levels No/Yes, so the model estimates P(default = Yes).
glm_full <- glm(default ~ .,
                family = binomial,
                data = credit_train)
summary(glm_full)

# exp(coefficient) gives the odds ratio
# e.g. an odds ratio of 1.8 for PAY_1 means each extra month late multiplies
# the odds of default by 1.8, keeping all other variables constant
round(exp(coef(glm_full)), 3)

# starts from the full model and adds/removes variables to find the model with the lowest AIC
glm_step <- stepAIC(glm_full, direction = "both")
summary(glm_step)

# Notes: which variables were removed? Compare the AIC of glm_full and glm_step
AIC(glm_full)
AIC(glm_step)

# type = "response" gives predicted probabilities
glm_probs <- predict(glm_step, newdata = credit_test, type = "response")

# Classify as "Yes" if the probability is above 0.5
glm_pred <- ifelse(glm_probs > 0.5, "Yes", "No")

# Confusion matrix and test error 
glm_table <- table(glm_pred, credit_test$default)
glm_table

# Accuracy
glm_accuracy <- mean(glm_pred == credit_test$default)
glm_accuracy

# Sensitivity = proportion of actual defaulters correctly predicted
glm_sensitivity <- glm_table["Yes", "Yes"] / sum(glm_table[, "Yes"])
glm_sensitivity

# Specificity = proportion of actual non-defaulters correctly predicted
glm_specificity <- glm_table["No", "No"] / sum(glm_table[, "No"])
glm_specificity

# Trying a lower threshold 
# Because only about 22% default, a 0.5 cut-off misses lots of defaulters.
# Lowering it to 0.3 catches more defaulters at the cost of more false alarms.
# For a bank, missing a defaulter is usually more costly than a false alarm.

glm_pred_03 <- ifelse(glm_probs > 0.3, "Yes", "No")
glm_table_03 <- table(glm_pred_03, credit_test$default)
glm_table_03

mean(glm_pred_03 == credit_test$default)
glm_table_03["Yes", "Yes"] / sum(glm_table_03[, "Yes"])
glm_table_03["No", "No"] / sum(glm_table_03[, "No"])

