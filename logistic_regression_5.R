source("clean_data_2.R")
cad_model <- glm(
  cad_present ~ I(age / 10) +
    sex_group +
    I(trestbps / 10) +
    I(chol / 10),
  data = heart_clean,
  family = binomial(link = "logit")
)

model_results <- data.frame(
  Variable = names(coef(cad_model)),
  
  Odds_Ratio = exp(coef(cad_model)),
  
  CI_Lower = exp(
    confint.default(cad_model)[, 1]
  ),
  
  CI_Upper = exp(
    confint.default(cad_model)[, 2]
  ),
  
  P_Value = summary(cad_model)$coefficients[, 4]
)

print(
  model_results,
  digits = 4,
  row.names = FALSE
)

heart_sensitivity <- heart_clean |>
  slice(-which.max(chol))

cad_model_sensitivity <- glm(
  cad_present ~ I(age / 10) +
    sex_group +
    I(trestbps / 10) +
    I(chol / 10),
  data = heart_sensitivity,
  family = binomial(link = "logit")
)

comparison <- data.frame(
  Variable = names(coef(cad_model)),
  Original_OR = round(exp(coef(cad_model)), 3),
  Sensitivity_OR = round(
    exp(coef(cad_model_sensitivity)), 3
  )
)

print(comparison)

cooks_d <- cooks.distance(cad_model)

threshold <- 4 / nobs(cad_model)

influence_summary <- data.frame(
  Observations = nobs(cad_model),
  Screening_Threshold = round(threshold, 4),
  Flagged_Observations = sum(cooks_d > threshold),
  Maximum_Cooks_Distance = round(max(cooks_d), 4)
)

print(influence_summary, row.names = FALSE)

age_spline_model <- glm(
  cad_present ~
    splines::ns(age, df = 3) +
    sex_group +
    I(trestbps / 10) +
    I(chol / 10),
  data = heart_clean,
  family = binomial(link = "logit")
)

anova(
  cad_model,
  age_spline_model,
  test = "Chisq"
)

AIC(cad_model, age_spline_model)

sum(duplicated(heart))

heart_clean |>
  summarise(
    patients = n(),
    
    missing_primary = sum(!complete.cases(
      age, sex_group, trestbps,
      chol, cad_present
    )),
    
    invalid_age = sum(
      age < 18 | age > 110,
      na.rm = TRUE
    ),
    
    invalid_bp = sum(
      trestbps <= 0,
      na.rm = TRUE
    ),
    
    invalid_chol = sum(
      chol <= 0,
      na.rm = TRUE
    ),
    
    invalid_outcome = sum(
      !(num %in% 0:4),
      na.rm = TRUE
    )
  )

range(heart_clean$age, na.rm = TRUE)
range(heart_clean$trestbps, na.rm = TRUE)
range(heart_clean$chol, na.rm = TRUE)

