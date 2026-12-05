# Cleaning the Default of Credit Card Clients Dataset

library(dplyr)
library(janitor)

credit <- read.csv("credit_default.csv", skip = 1, header = TRUE)

# Same as in the exploration script
credit <- credit %>%
  rename(default = default.payment.next.month,
         PAY_1 = PAY_0) %>%
  select(-ID)

# No missing values were found in exploration, so no imputation or removal is needed here
sum(is.na(credit))

# ---- Fix EDUCATION codes ----
# Documentation: 1 = graduate school, 2 = university, 3 = high school, 4 = others
# The data also has 0, 5 and 6, which are not documented.
# They are a small number of rows, so they are grouped into 4 (others) rather than removed.
table(credit$EDUCATION)

credit <- credit %>%
  mutate(EDUCATION = ifelse(EDUCATION == 0 | EDUCATION == 5 | EDUCATION == 6, 4, EDUCATION))

table(credit$EDUCATION)

# ---- Fix undocumented MARRIAGE codes ----
# Documentation: 1 = married, 2 = single, 3 = others
# The data also has 0, which is not documented, so it is grouped into 3 (others)
table(credit$MARRIAGE)

credit <- credit %>%
  mutate(MARRIAGE = ifelse(MARRIAGE == 0, 3, MARRIAGE))

table(credit$MARRIAGE)

# ---- PAY variables ----
# Documentation: -1 = paid duly, 1-8 = months of delay, 9 = nine or more months
# The data also has -2 and 0, which are not documented. These are commonly read as
# -2 = no credit used that month and 0 = minimum payment made (revolving credit).
# All of -2, -1 and 0 mean the customer was not behind, and higher values mean more months late,
# so the PAY variables are kept as numeric (ordered) rather than changed.
table(credit$PAY_1)

# ---- Convert categorical variables to factors ----
# SEX, EDUCATION and MARRIAGE are categories, not numbers, so they are converted to factors.
# This means glm() creates dummy variables for them instead of treating them as continuous.
credit <- credit %>%
  mutate(SEX = factor(SEX, levels = c(1, 2), labels = c("Male", "Female")),
         EDUCATION = factor(EDUCATION, levels = c(1, 2, 3, 4),
                            labels = c("Graduate", "University", "HighSchool", "Other")),
         MARRIAGE = factor(MARRIAGE, levels = c(1, 2, 3),
                           labels = c("Married", "Single", "Other")))

# ---- Convert the response to a factor ----
# Classification functions like tree() and randomForest() need the response as a factor
# (like High in the Carseats lab). glm() also works with a factor response.
credit <- credit %>%
  mutate(default = factor(default, levels = c(0, 1), labels = c("No", "Yes")))

# ---- Check the cleaned data ----
str(credit)
summary(credit)
tabyl(credit, default)
tabyl(credit, EDUCATION)
tabyl(credit, MARRIAGE)

# ---- Save the cleaned data ----
# Saved as a CSV. The factor columns are saved as text, so when loading it back
# use read.csv("credit_clean.csv", stringsAsFactors = TRUE) to turn them back into factors
write.csv(credit, "credit_clean.csv", row.names = FALSE)