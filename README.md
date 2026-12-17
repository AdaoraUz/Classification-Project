# Predicting Credit Card Default - Classification Project

This project compares five classification models for predicting whether a credit card
customer will default on their payment next month: logistic regression, linear discriminant
analysis (LDA), a classification tree, a random forest and a neural network. The research
question is whether more complex models like neural networks perform well enough to justify
being harder to interpret than logistic regression.

## Data

The data analysed is the Default of Credit Card Clients dataset from the UCI Machine Learning
Repository (Yeh, 2009): https://doi.org/10.24432/C55S3H

It has 30,000 customers of a bank in Taiwan from April to September 2005, with 23
predictors and a binary response (default next month: yes or no).

- `credit_default.csv` is the original data, saved as a CSV from the UCI Excel file. It has
  an extra title row, so it is read in with `skip = 1`.
- `credit_clean.csv` is the cleaned data created by the cleaning script. All model scripts
  load this file.

## Files

| File | What it does |
|---|---|
| `Data Exploration.R` | Checks the data, class balance, undocumented codes and correlations |
| `Data Cleaning.R` | Renames variables, groups undocumented codes, sets factors, saves `credit_clean.csv` |
| `Logistic Regression.R` | Full GLM, stepAIC variable selection, odds ratios, results at 0.5 and 0.3 |
| `LDA.R` | Linear discriminant analysis, results at 0.5 and 0.3 |
| `Classification Tree.R` | Tree, cross-validation pruning, results at 0.5 and 0.3 |
| `Random Forest.R` | Random forest with variable importance, results at 0.5 and 0.3 |
| `Neural Network.R` | Neural network in keras, results at 0.5 and 0.3 |
| `Model Comparison.R` | Puts all the results in one table and saves `model_comparison.csv` |
| `model_comparison.csv` | Final comparison table |

## How to run it

1. Open `Classification-Project.Rproj` in RStudio so the working directory is set correctly.
2. Run `Data Exploration.R` (optional, it only explores the data).
3. Run `Data Cleaning.R` to create `credit_clean.csv`.
4. Run the model scripts in any order. Each one loads `credit_clean.csv` and uses the same
   train/test split (`set.seed(1)`, 70% training and 30% test), so the results are comparable.
5. Run `Model Comparison.R` to build the comparison table.

## Packages

R version 4.3. Install the packages with:

    install.packages(c("dplyr", "ggplot2", "janitor", "MASS", "tree", "randomForest", "keras", "reticulate"))

The neural network also needs Python and TensorFlow. This was set up once in the Console with:

    reticulate::install_python(version = "3.11")
    tensorflow::install_tensorflow(version = "2.15", envname = "r-tensorflow", python_version = "3.11")
    reticulate::virtualenv_install("r-tensorflow", "tf-keras==2.15.*")

`Neural Network.R` then connects to this environment with
`reticulate::use_virtualenv("r-tensorflow", required = TRUE)` at the top.

## Results

| Model | Threshold | Accuracy | Sensitivity | Specificity |
|---|---|---|---|---|
| Logistic regression | 0.5 | 80.9% | 22.5% | 97.7% |
| Logistic regression | 0.3 | 80.1% | 46.5% | 89.7% |
| LDA | 0.5 | 81.0% | 24.5% | 97.2% |
| LDA | 0.3 | 80.1% | 44.9% | 90.2% |
| Classification tree (pruned) | 0.5 and 0.3 | 81.8% | 32.0% | 96.1% |
| Neural network | 0.5 | 82.0% | 32.5% | 96.1% |
| Neural network | 0.3 | 79.5% | 52.5% | 87.3% |
| Random forest | 0.5 | 81.8% | 36.5% | 94.7% |
| Random forest | 0.3 | 77.7% | 55.4% | 84.1% |

All models had similar accuracy, only a few points above the 77.7% you get by predicting
"no default" for everyone. The neural network and random forest caught the most defaulters,
but lowering the threshold made a bigger difference than changing the model.

## Notes

- The neural network was trained without a fixed random seed, so its results change
  slightly each time it is run.
