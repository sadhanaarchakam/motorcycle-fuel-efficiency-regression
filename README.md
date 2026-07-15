# Motorcycle Fuel Efficiency Modeling — Polynomial Regression Case Study

Predicting how fuel efficiency (MPG) varies with speed for a motorcycle manufacturer's new model line, using polynomial regression on calibration test data.

## Summary

A motorcycle manufacturer ran 200 closed-course calibration tests across a range of speeds (0–120 mph) to characterize how fuel efficiency changes with speed. This project fits and validates a polynomial regression model to answer two questions:

1. Is there a statistically significant relationship between speed and fuel efficiency?
2. At what speed is fuel efficiency maximized?

**Result:** Fuel efficiency follows a non-linear, inverted-U relationship with speed, peaking at approximately **63 mph (~38 MPG)**. A quartic polynomial model on log-transformed MPG explains **~97% of variance** on the log scale and **~96%** after back-transforming to the original MPG scale, validated with holdout testing to check the model isn't overfit.

## Methods

- **Exploratory analysis** — scatterplot inspection to identify the non-linear (parabolic) relationship and rule out a linear model.
- **Influence diagnostics** — Cook's distance used to identify genuinely influential observations, rather than removing whichever point has the largest residual.
- **Heteroscedasticity correction** — log transformation of the response variable, confirmed via residual diagnostic plots.
- **Model selection** — polynomial models of degree 2–5 compared using nested F-tests (`anova()`) rather than judging individual coefficients in isolation.
- **Validation** — 80/20 train/test split to check the selected model generalizes rather than just fitting the training sample.
- **Back-transformation** — all reported R², fitted values, and confidence bands are back-transformed to the original MPG scale, since the log-scale metrics alone would overstate real-world model performance.

## Repository Contents

```
├── README.md
├── mpg.txt                          # raw calibration data (Speed, MPG)
├── A4-code.R                        # full analysis: cleaning, modeling, validation, plots
├── fuel-efficiency-case-study.md    # written case study / findings report

```

## Key Results

| Metric | Value |
|---|---|
| Optimal speed | ~63 mph |
| Peak predicted MPG | ~38.3 |
| Adjusted R² (log scale) | 0.974 |
| R² (back-transformed, original MPG scale) | ~0.96 |
| Holdout RMSE | ~1.93 MPG |
| In-sample RMSE | ~1.69 MPG |

## Tools

R (`lm`, `cooks.distance`, `anova`, base plotting)

## Full Write-Up

See [`fuel-efficiency-case-study.md`](fuel-efficiency-case-study.md) for the complete methodology, findings, business recommendations, and limitations.
