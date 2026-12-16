# Neural Network (Deep Learning) for Credit Card Default

# TensorFlow 2.15 was installed once (in the Console) into a Python 3.11 environment with:
# reticulate::install_python(version = "3.11")
# tensorflow::install_tensorflow(version = "2.15", envname = "r-tensorflow", python_version = "3.11")
# reticulate::virtualenv_install("r-tensorflow", "tf-keras==2.15.*")
# This line tells R to use that environment. It must come before library(keras).
reticulate::use_virtualenv("r-tensorflow", required = TRUE)

library(dplyr)
library(janitor)
library(keras)

credit <- read.csv("credit_clean.csv", stringsAsFactors = TRUE)

# Same seed and split as the other models so the comparison is fair
set.seed(1)
train <- sample(1:nrow(credit), 0.7 * nrow(credit))

# model.matrix() turns the factors into dummy variables (the -1 removes the intercept column) 
# and scale() standardises every column to mean 0 and standard deviation 1. 
# Neural networks are sensitive to the scale of the inputs, and LIMIT_BAL / BILL_AMT are 
# in the hundreds of thousands while PAY_1 is -2 to 8.
x <- scale(model.matrix(default ~ . - 1, data = credit))
dim(x)

# Response as 0/1, then one-hot encoded with to_categorical() 
y <- ifelse(credit$default == "Yes", 1, 0)
y_cat <- to_categorical(y, 2)

x_train <- x[train, ]
x_test <- x[-train, ]
y_train <- y_cat[train, ]
y_test <- credit$default[-train]

modelnn <- keras_model_sequential()
modelnn |>
  layer_dense(units = 64, activation = "relu", input_shape = ncol(x)) |>
  layer_dropout(rate = 0.4) |>
  layer_dense(units = 32, activation = "relu") |>
  layer_dropout(rate = 0.3) |>
  layer_dense(units = 2, activation = "softmax")

summary(modelnn)

# Notes: summary shows the number of parameters (weights and biases) in each layer

# Loss = categorical cross-entropy
# -sum over observations of sum over classes of y_ik * log(p_ik)
# Optimiser = RMSprop, a version of stochastic gradient descent
modelnn |> compile(loss = "categorical_crossentropy",
                   optimizer = optimizer_rmsprop(),
                   metrics = c("accuracy"))

# epochs = number of passes through the training data
# batch_size = number of observations used in each gradient step
# validation_split = 0.2 holds back 20% of the training data to track overfitting
history <- modelnn |> fit(x_train, y_train,
                          epochs = 30,
                          batch_size = 128,
                          validation_split = 0.2)

plot(history, smooth = FALSE)

# predict() gives a matrix with P(No) in column 1 and P(Yes) in column 2
nn_probs <- predict(modelnn, x_test)[, 2]
nn_pred <- ifelse(nn_probs > 0.5, "Yes", "No")

nn_table <- table(nn_pred, y_test)
nn_table

# Accuracy
nn_accuracy <- mean(nn_pred == y_test)
nn_accuracy

# Sensitivity and specificity
nn_sensitivity <- nn_table["Yes", "Yes"] / sum(nn_table[, "Yes"])
nn_sensitivity

nn_specificity <- nn_table["No", "No"] / sum(nn_table[, "No"])
nn_specificity

# Trying a lower threshold
nn_pred_03 <- ifelse(nn_probs > 0.3, "Yes", "No")
nn_table_03 <- table(nn_pred_03, y_test)
nn_table_03

mean(nn_pred_03 == y_test)
nn_table_03["Yes", "Yes"] / sum(nn_table_03[, "Yes"])
nn_table_03["No", "No"] / sum(nn_table_03[, "No"])
