# Predicting Optimal Fuel Efficiency for a New Motorcycle Line Using Polynomial Regression

**By: Sadhana Archakam**

## Executive Summary

Rocket Motors' new Speed Demon motorcycle was tested across 200 calibration runs at varying speeds to understand how fuel efficiency (MPG) changes with speed. Using polynomial regression, I found that MPG follows a non-linear, inverted-U pattern where efficiency peaks around 63 mph at ~38 MPG and declines sharply at both extreme low and high speeds. This model explains roughly 97% of the variation in log-MPG (~96% on the original MPG scale), and could inform engineering tuning, marketing claims, or route/usage recommendations.

**The Question:** Does speed have a statistically significant relationship with fuel efficiency, and if so, what speed maximizes it?

**Data:** 200 calibration runs of a single motorcycle at a professional-driven constant speed across a range of speeds, with MPG recorded per run.

## Methodology

**1. Exploratory analysis.** A scatterplot of MPG against speed showed a clear parabolic shape instead of a linear one, where MPG is low at very low and very high speeds and peaks somewhere in the middle. This ruled out a simple linear model and pointed toward a polynomial fit.

**2. Assumption checks and data cleaning.** The initial quadratic scatterplot showed heteroscedasticity (where residual spread grew at higher fitted values) and a few possible influential observations. I identified influential points using **Cook's distance** instead of removing whichever point had the largest residual — this latter method can lead to unnecessary data points being removed, since it removes whatever most hurts the current model's fit instead of identifying genuinely unusual observations that are important to the overall model.

Most of the points identified by running Cook's distance came from the curve's peak (50–70 mph). Further investigation showed this comes from model misspecification instead of being an issue with the data itself. A quadratic model can't represent the flatter, plateau-like shape near the true peak, so points in that region register as being highly influential under Cook's test. Only one observation was considered influential across model specifications and was removed from the final dataset.

**3. Addressing heteroscedasticity.** A log transformation of the response variable (MPG) created a more constant residual spread across fitted values, addressing the heteroscedasticity observed in the original, untransformed model.

**4. Model selection.** I fit polynomial models of degree 2 through 5 on log(MPG). Instead of judging additional terms by inspecting individual coefficient p-values in isolation, I used nested F-tests (`anova()` model comparisons) to test whether each additional polynomial term improved the fit. The degree-4 term added significant explanatory power over degree 3; the degree-5 term did not add anything meaningful over degree 4. The RSS (residual sum of squares) plateaued at a value of 0.85479 starting at the degree-4 model. This confirmed a quartic model as the best fit.

**5. Validation.** To check that the model generalizes rather than simply fitting the sample data it was trained on, I held out 20% of the data as a test set and compared prediction error (RMSE) on the training set versus the test set. The test RMSE (≈1.9 MPG) was close to the train RMSE (≈1.7 MPG), indicating that the model generalizes well to unseen data and is able to learn underlying patterns instead of just memorizing data.

**6. Back-transformation.** Because the response variable was log-transformed, I back-transformed all fitted values, confidence bands, and the R² calculation to the original MPG scale before drawing conclusions. The log-scale R² could exaggerate model performance on significant metrics like MPG.

## Significant Findings

- **Statistically significant relationship**: all polynomial coefficients were highly significant (p < 2e-16), and nested F-tests confirmed each meaningful term's contribution.
- **Peak efficiency**: the model predicts maximum fuel efficiency at approximately 63 mph, reaching roughly 38.3 MPG.
- **Model fit**: log-scale adjusted R² of 0.974; back-transformed (original MPG scale) R² of approximately 0.96.
- **Validated generalization**: test RMSE (≈1.9 MPG) closely mirrored train RMSE (≈1.7 MPG), suggesting the model isn't overfit to this sample.

## Recommendation

The Speed Demon's efficient operating range is approximately between 45–85 mph, with a clear peak close to 63 mph. This can support:

- **Marketing:** advertising a range of fuel-efficient options related to operating speeds, instead of a single peak number that may not reflect real-world use.
- **Engineering priorities**: investigating whether the sharp efficiency drop above ~100 mph can be improved, since that's where the model shows the steepest decline.
- **Rider guidance**: informing route or usage recommendations for fuel-conscious riders.

## Case Study Limitations

- Results come from a single vehicle and a single professional driver on a closed course; real-world riding conditions (traffic, terrain, rider behavior, weather) may shift the efficiency curve.
- The dataset covers one bike model in one test session, so the relationship may not generalize to other bikes in the line without further data.

## Model Detail

Final model:

**log(MPG_hat) = β₀ + β₁·Speed + β₂·Speed² + β₃·Speed³ + β₄·Speed⁴**

- All coefficients significant at p < 2e-16. Full R code, data, diagnostic plots, and validation steps available on GitHub.
