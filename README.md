# Diabetes epidemiology portfolio project

## Research question

What is the prevalence of diabetes in this dataset, how does it vary across demographic and clinical groups, and which factors are independently associated with diabetes?

## What the R script does

1. Imports the Excel workbook.
2. Checks missing data and creates readable race, age, BMI, HbA1c, and glucose categories.
3. Calculates overall and subgroup-specific diabetes prevalence.
4. Produces three publication-style prevalence charts.
5. Fits a multivariable logistic-regression model and exports adjusted odds ratios (ORs) with 95% confidence intervals.
6. Saves all results in the `outputs` folder.

## How to run it in RStudio

1. Open RStudio and set the working directory to this project folder.
2. Open `diabetes_epidemiology_portfolio.R`.
3. If R reports that a package is missing, run this once:

```r
install.packages(c("readxl", "dplyr", "ggplot2", "broom", "forcats", "tidyr"))
```

4. Select all code and click **Run**, or run:

```r
source("diabetes_epidemiology_portfolio.R")
```

5. Open the files created in `outputs` to review your tables, plots, and regression results.

## How to describe the analysis in a portfolio

Use language like this after replacing the bracketed values with the exported results:

> I conducted a cross-sectional analysis of [N] records to describe diabetes prevalence and assess adjusted associations with demographic, behavioral, and clinical factors. Overall diabetes prevalence was [X]%. I calculated prevalence within age, sex, race, BMI, smoking, hypertension, and heart-disease groups. I then used multivariable logistic regression to estimate adjusted odds ratios and 95% confidence intervals. The analysis is observational and cross-sectional; therefore, associations should not be interpreted as causal effects or risks.

## Interpretation essentials

- **Prevalence** is the proportion of people with diabetes in a group: cases divided by total people in that group.
- **An odds ratio above 1** means higher adjusted odds of diabetes relative to the reference category; below 1 means lower adjusted odds.
- **The 95% confidence interval** shows the precision of an estimate. If it includes 1.00, the evidence is not conventionally statistically significant at the 0.05 level.
- **Reference groups** in the model are ages 18–34, healthy BMI, never smoking, and Caucasian race. All binary-condition comparisons use 0 = no as the reference.
- The 18 records coded as gender “Other” have zero diabetes cases. They remain in descriptive results but are excluded from the regression because sparse data would yield an unstable estimate.
- The dataset has no temporal ordering, so do not say a characteristic “caused” diabetes.
