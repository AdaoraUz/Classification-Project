# Exploring the Default of Credit Card Clients Dataset

library(dplyr)
library(ggplot2)
library(janitor)

# ---- Load the data ----
# The first row of the file is an extra title row (X1 to X23 and Y), so we skip it
credit <- read.csv("credit_default.csv", skip = 1, header = TRUE)

# ---- Check the data ----
# Checked the dimensions, column names, first 6 rows, structure, summary
# and the number of missing values in each column
dim(credit)
names(credit)
head(credit)
str(credit)
summary(credit)
colSums(is.na(credit))

# ---- Checking the categorical variables ----
# Question: are the values what the UCI documentation says they should be?
# SEX: 1 = male, 2 = female
# EDUCATION: 1 = graduate school, 2 = university, 3 = high school, 4 = others
# MARRIAGE: 1 = married, 2 = single, 3 = others
# PAY: -1 = paid duly, 1-8 = months of delay, 9 = nine or more months
# EDUCATION has 0, 5 and 6, MARRIAGE has 0, and PAY has -2 and 0, none of which are documented.
# These need handling before modelling (e.g. grouping into "other") - preprocessing section.
table(credit$SEX)
table(credit$EDUCATION)
table(credit$MARRIAGE)
table(credit$PAY_0)

# ---- Tidy up the column names ----
# default.payment.next.month is long, PAY_0 should be PAY_1 to match BILL_AMT1 and PAY_AMT1,
# and ID is just a row number so it is dropped
credit <- credit %>%
  rename(default = default.payment.next.month,
         PAY_1 = PAY_0) %>%
  select(-ID)
names(credit)

# ---- Distribution of the response variable ----
# Question: how balanced are defaulters vs non-defaulters?
# About 22% default, so the classes are imbalanced. A model that always predicts
# "no default" would already be about 78% accurate, so accuracy alone is misleading.
# This is why sensitivity, specificity and the confusion matrix will also be looked at.
table(credit$default)
tabyl(credit, default)

ggplot(credit, aes(x = factor(default))) +
  geom_bar() +
  labs(x = "Default next month (0 = no, 1 = yes)", y = "Count",
       title = "Distribution of default")

# ---- Default rate by most recent payment status ----
# Question: which variables look like strong predictors?
# Customers who are already months behind on payments default far more often.
# Gives an early idea of what the models should pick up, and a sanity check for the
# GLM coefficients later.
prop.table(table(credit$PAY_1, credit$default), 1)

credit %>%
  group_by(PAY_1) %>%
  summarise(default_rate = mean(default)) %>%
  ggplot(aes(x = factor(PAY_1), y = default_rate)) +
  geom_col() +
  labs(x = "PAY_1 (-2/-1/0 = paid or no use, 1+ = months late)",
       y = "Default rate",
       title = "Default rate by most recent payment status")

# ---- Credit limit by default status ----
# Question: do defaulters look different on a key numeric variable?
# Defaulters tend to have lower credit limits. 
ggplot(credit, aes(x = factor(default), y = LIMIT_BAL)) +
  geom_boxplot() +
  labs(x = "Default (0 = no, 1 = yes)", y = "Credit limit (NT$)",
       title = "Credit limit by default status")

# ---- Default rate by sex, education and marriage ----
# Question: could the model treat groups unfairly?
# If default rates differ by group, a model using these variables could disadvantage people
# because of who they are rather than how they pay.
prop.table(table(credit$SEX, credit$default), 1)
prop.table(table(credit$EDUCATION, credit$default), 1)
prop.table(table(credit$MARRIAGE, credit$default), 1)

# ---- Correlations ----
# Question: are any predictors more or less duplicates of each other?
# The six BILL_AMT columns are very highly correlated. In logistic
# regression this makes coefficients unstable and hard to interpret, which justifies
# trying lasso/ridge or variable selection with stepAIC() later.
round(cor(credit %>% select(starts_with("BILL_AMT"))), 2)

# Correlation of each variable with default - shows which single variables relate most to default
round(cor(credit)[, "default"], 3)