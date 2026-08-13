# Diabetes epidemiology portfolio: presentation script

## Opening (about 30 seconds)

“For this project, I conducted a cross-sectional analysis of a diabetes dataset containing 100,000 records. My aim was to estimate the prevalence of diabetes, describe how it differed across demographic and clinical groups, and assess which factors were independently associated with diabetes.”

## Data and preparation (about 45 seconds)

“The outcome variable was diabetes, coded as 1 for diabetes and 0 for no diabetes. The dataset included age, gender, race, smoking history, BMI, hypertension, heart disease, HbA1c, and blood-glucose level. I first checked data completeness; there were no missing values. I then created clinically interpretable age groups and BMI categories. For example, BMI was categorized as underweight, healthy weight, overweight, and obesity.”

## Descriptive findings (about 60 seconds)

“Overall, 8,500 of 100,000 participants had diabetes, for a prevalence of 8.5%. Prevalence increased strongly with age: it was 1.7% in people aged 18 to 34, 14.0% in those aged 50 to 64, and 20.5% in those aged 65 and older. I also observed a clear gradient by BMI: diabetes prevalence was 3.9% in the healthy-weight group and 18.0% in the obesity group. Prevalence was also higher among people with hypertension, at 27.9%, and people with heart disease, at 32.1%.”

## Regression method (about 45 seconds)

“To account for several factors at the same time, I used multivariable logistic regression. The model estimated adjusted odds ratios for diabetes by age group, gender, race, BMI category, smoking history, hypertension, and heart disease. I did not include HbA1c or blood glucose in this explanatory model because they are closely related to diagnosing diabetes; including them could blur the distinction between a predictor and the outcome definition.”

## Adjusted results (about 60 seconds)

“After adjustment, age remained the strongest association. Compared with participants aged 18 to 34, those aged 65 or older had 11.28 times the odds of diabetes, with a 95% confidence interval from 10.06 to 12.64. Compared with healthy weight, obesity was associated with 3.82 times the odds of diabetes. Hypertension and heart disease were each associated with about twice the odds of diabetes: 2.16 and 2.22, respectively. Current smoking was associated with a smaller increase, with an adjusted odds ratio of 1.17.”

## Limitations and close (about 30 seconds)

“The most important limitation is that this is cross-sectional data. I can describe prevalence and adjusted associations, but I cannot say that these factors caused diabetes or that they predict future diabetes. Overall, the analysis shows that diabetes burden is concentrated among older adults and is strongly associated with obesity, hypertension, and heart disease. These patterns can help identify groups that may benefit from targeted prevention and screening.”

## Likely questions and concise answers

**Why logistic regression?**

“The outcome is binary—diabetes yes or no—so logistic regression is appropriate. It lets me estimate adjusted odds ratios while accounting for several variables at once.”

**What does an odds ratio of 3.82 mean?**

“After adjusting for the other variables in my model, the obesity group had 3.82 times the odds of diabetes compared with the healthy-weight group. It is an odds comparison, not a statement of risk or causation.”

**Why are the confidence intervals important?**

“They show the precision around each estimate. For example, the obesity estimate was 3.82 with a 95% confidence interval of 3.52 to 4.14, which is precise and does not include 1.”

**Why not include HbA1c and glucose in the regression?**

“Those measures are central to diabetes classification, so including them as explanatory variables could amount to using diagnostic information to explain the diagnosis itself. I focused the adjusted model on demographic, behavioral, and comorbidity factors instead.”
