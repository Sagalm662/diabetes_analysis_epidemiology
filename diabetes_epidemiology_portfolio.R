# Diabetes epidemiology portfolio analysis
# Author: Replace with your name
# Purpose: Describe diabetes prevalence and estimate adjusted associations in the dataset.

# 1. Load packages ------------------------------------------------------------
library(readxl)
library(dplyr)
library(ggplot2)
library(broom)
library(forcats)

# 2. Read and inspect the data ------------------------------------------------
# Put this R script in the same folder as the Excel file, then run the full script.
input_file <- "diabetes_dataset 2.xlsx"
output_dir <- "outputs"
dir.create(output_dir, showWarnings = FALSE)

raw_data <- read_excel(input_file, sheet = "Sheet 1 - diabetes_dataset")

# Data-quality guardrails: stop early if the incoming file is not structured
# like the dataset used for this analysis.
required_variables <- c(
  "year", "gender", "age", "race:AfricanAmerican", "race:Asian",
  "race:Caucasian", "race:Hispanic", "race:Other", "hypertension",
  "heart_disease", "smoking_history", "bmi", "hbA1c_level",
  "blood_glucose_level", "diabetes"
)
stopifnot(all(required_variables %in% names(raw_data)))
stopifnot(all(raw_data$diabetes %in% c(0, 1)))
stopifnot(all(raw_data$hypertension %in% c(0, 1)))
stopifnot(all(raw_data$heart_disease %in% c(0, 1)))
race_columns <- c("race:AfricanAmerican", "race:Asian", "race:Caucasian", "race:Hispanic", "race:Other")
stopifnot(all(rowSums(raw_data[race_columns]) == 1))

# 3. Clean variables and create analysis-ready categories --------------------
diabetes_data <- raw_data %>%
  rename(
    race_african_american = `race:AfricanAmerican`,
    race_asian = `race:Asian`,
    race_caucasian = `race:Caucasian`,
    race_hispanic = `race:Hispanic`,
    race_other = `race:Other`
  ) %>%
  mutate(
    diabetes = as.integer(diabetes),
    hypertension = as.integer(hypertension),
    heart_disease = as.integer(heart_disease),
    gender = factor(gender),
    smoking_history = factor(smoking_history),
    race = case_when(
      race_african_american == 1 ~ "African American",
      race_asian == 1 ~ "Asian",
      race_caucasian == 1 ~ "Caucasian",
      race_hispanic == 1 ~ "Hispanic",
      race_other == 1 ~ "Other",
      TRUE ~ NA_character_
    ) %>% factor(),
    age_group = cut(age, breaks = c(-Inf, 17, 34, 49, 64, Inf),
                    labels = c("<18", "18–34", "35–49", "50–64", "65+")),
    bmi_group = cut(bmi, breaks = c(-Inf, 18.5, 25, 30, Inf), right = FALSE,
                    labels = c("Underweight", "Healthy weight", "Overweight", "Obesity")),
    hba1c_group = cut(hbA1c_level, breaks = c(-Inf, 5.7, 6.5, Inf), right = FALSE,
                      labels = c("Normal (<5.7%)", "Prediabetes (5.7–6.4%)", "Diabetes range (≥6.5%)")),
    glucose_group = cut(blood_glucose_level, breaks = c(-Inf, 140, 200, Inf), right = FALSE,
                        labels = c("<140 mg/dL", "140–199 mg/dL", "≥200 mg/dL"))
  )

# This documents data completeness before analysis. A value of 0 means no missing values.
missingness <- diabetes_data %>%
  summarise(across(everything(), ~ sum(is.na(.)))) %>%
  tidyr::pivot_longer(everything(), names_to = "variable", values_to = "missing_n") %>%
  mutate(missing_percent = 100 * missing_n / nrow(diabetes_data))
write.csv(missingness, file.path(output_dir, "01_missingness.csv"), row.names = FALSE)

# 4. Create portfolio-ready descriptive tables --------------------------------
overall_summary <- diabetes_data %>%
  summarise(
    participants = n(),
    diabetes_cases = sum(diabetes),
    diabetes_prevalence_percent = 100 * mean(diabetes),
    mean_age_years = mean(age),
    mean_bmi = mean(bmi),
    hypertension_percent = 100 * mean(hypertension),
    heart_disease_percent = 100 * mean(heart_disease)
  )
write.csv(overall_summary, file.path(output_dir, "02_overall_summary.csv"), row.names = FALSE)

prevalence_by_group <- function(data, group_var) {
  data %>%
    group_by({{ group_var }}) %>%
    summarise(
      participants = n(),
      diabetes_cases = sum(diabetes),
      diabetes_prevalence_percent = 100 * mean(diabetes),
      .groups = "drop"
    ) %>%
    arrange(desc(diabetes_prevalence_percent))
}

group_tables <- list(
  sex = prevalence_by_group(diabetes_data, gender),
  age = prevalence_by_group(diabetes_data, age_group),
  race = prevalence_by_group(diabetes_data, race),
  smoking = prevalence_by_group(diabetes_data, smoking_history),
  bmi = prevalence_by_group(diabetes_data, bmi_group),
  hypertension = prevalence_by_group(diabetes_data, hypertension),
  heart_disease = prevalence_by_group(diabetes_data, heart_disease)
)

for (table_name in names(group_tables)) {
  write.csv(group_tables[[table_name]],
            file.path(output_dir, paste0("03_prevalence_by_", table_name, ".csv")),
            row.names = FALSE)
}

# 5. Visualize the descriptive epidemiology ----------------------------------
plot_prevalence <- function(data, x_var, x_label, filename) {
  figure_data <- prevalence_by_group(data, {{ x_var }})
  p <- ggplot(figure_data,
              aes(x = fct_reorder(as.factor({{ x_var }}), diabetes_prevalence_percent),
                  y = diabetes_prevalence_percent)) +
    geom_col(fill = "#176B87") +
    geom_text(aes(label = sprintf("%.1f%%", diabetes_prevalence_percent)), vjust = -0.35, size = 3.5) +
    labs(x = x_label, y = "Diabetes prevalence (%)",
         title = paste("Diabetes prevalence by", x_label)) +
    coord_cartesian(ylim = c(0, max(figure_data$diabetes_prevalence_percent) * 1.15)) +
    theme_minimal(base_size = 12) +
    theme(axis.text.x = element_text(angle = 25, hjust = 1))
  ggsave(file.path(output_dir, filename), p, width = 8, height = 5, dpi = 300)
}

plot_prevalence(diabetes_data, age_group, "age group", "04_prevalence_by_age.png")
plot_prevalence(diabetes_data, bmi_group, "BMI category", "05_prevalence_by_bmi.png")
plot_prevalence(diabetes_data, smoking_history, "smoking history", "06_prevalence_by_smoking.png")

# 6. Estimate adjusted associations using logistic regression ----------------
# Odds ratios are adjusted for the other variables in this model. The outcome is diabetes (1 = yes).
analysis_data <- diabetes_data %>%
  # The "Other" gender category has 18 records and zero diabetes cases, which
  # causes unstable estimates (quasi-complete separation). Keep it in the
  # descriptive table but exclude it from the adjusted model transparently.
  filter(gender %in% c("Female", "Male"),
         !is.na(race), !is.na(age_group), !is.na(bmi_group), !is.na(smoking_history)) %>%
  mutate(
    age_group = relevel(age_group, ref = "18–34"),
    bmi_group = relevel(bmi_group, ref = "Healthy weight"),
    smoking_history = relevel(smoking_history, ref = "never"),
    race = relevel(race, ref = "Caucasian")
  )

model <- glm(
  diabetes ~ age_group + gender + race + bmi_group + smoking_history + hypertension + heart_disease,
  data = analysis_data,
  family = binomial()
)

model_information <- data.frame(
  model_participants = nrow(analysis_data),
  diabetes_cases = sum(analysis_data$diabetes),
  observations_excluded_for_sparse_gender_category = nrow(diabetes_data) - nrow(analysis_data)
)
write.csv(model_information, file.path(output_dir, "07a_model_information.csv"), row.names = FALSE)

# Calculate Wald 95% CIs explicitly. This is fast and reproducible for this
# large sample; `broom::tidy(..., conf.int = TRUE)` profiles the likelihood and
# can be needlessly slow here.
adjusted_odds_ratios <- tidy(model) %>%
  filter(term != "(Intercept)") %>%
  transmute(
    predictor = term,
    adjusted_odds_ratio = exp(estimate),
    ci_lower = exp(estimate - 1.96 * std.error),
    ci_upper = exp(estimate + 1.96 * std.error),
    p_value = p.value
  )
write.csv(adjusted_odds_ratios, file.path(output_dir, "07_adjusted_odds_ratios.csv"), row.names = FALSE)

# 7. Save cleaned, analysis-ready data ----------------------------------------
write.csv(diabetes_data, file.path(output_dir, "08_cleaned_diabetes_data.csv"), row.names = FALSE)

# 8. Print key results in the console -----------------------------------------
print(overall_summary)
print(group_tables$age)
print(group_tables$bmi)
print(adjusted_odds_ratios)

# Interpretation note:
# This is a cross-sectional, observational analysis. Associations do not prove
# causality, and the odds ratios should not be described as risk ratios.
