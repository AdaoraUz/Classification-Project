# Model Comparison
# Collects the test set results from every model script
# into one table so they can be compared side by side

library(dplyr)

# Numbers come from the Console output of each model script (test set of 9000)
model <- c("Logistic regression", "Logistic regression",
           "LDA", "LDA",
           "Classification tree (pruned)", "Classification tree (pruned)",
           "Classification tree (full)",
           "Neural network", "Neural network",
           "Random forest", "Random forest")

threshold <- c(0.5, 0.3,
               0.5, 0.3,
               0.5, 0.3,
               0.3,
               0.5, 0.3,
               0.5, 0.3)

accuracy <- c(80.9, 80.1,
              81.0, 80.1,
              81.8, 81.8,
              80.8,
              82.0, 79.5,
              81.8, 77.7)

sensitivity <- c(22.5, 46.5,
                 24.5, 44.9,
                 32.0, 32.0,
                 46.5,
                 32.5, 52.5,
                 36.5, 55.4)

specificity <- c(97.7, 89.7,
                 97.2, 90.2,
                 96.1, 96.1,
                 90.6,
                 96.1, 87.3,
                 94.7, 84.1)

comparison <- data.frame(model, threshold, accuracy, sensitivity, specificity)

comparison

# Baseline
# predicting No for everyone gets 6997 / 9000 right
baseline <- 6997 / 9000 * 100
baseline

# Sort by sensitivity
# shows which models catch the most defaulters
comparison %>% arrange(desc(sensitivity))

write.csv(comparison, "model_comparison.csv", row.names = FALSE)

