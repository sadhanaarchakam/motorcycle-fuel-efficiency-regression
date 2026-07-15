
# import data set

calib_data <- read.table("C:\\Users\\sadha\\OneDrive\\Data101_R\\stat463\\mpg.txt", header = TRUE)

# create scatter plot

calib_scatter <-plot(calib_data$Speed, calib_data$MPG,
                      main = "MPG vs Speed of the Bike",
                      xlab = "Speed of Bike (mph)",
                      ylab = "MPG",
                      pch = 18, col = "pink")

# Q1: Is there a relationship bw the two variables? If so what is it?
# yes there is (check docx)

# Q2: NHTSA requires vehicles to provide ranges for what the mean MPG is at a variety of speeds
  #   MPG = response variable
  #   speed = explanatory variable
# fit this data to a polynomial model 
# if not, what must be done to address the deviations to fit to polynomial??

# checking assumptions for polynomial regression:
# 1. Linearity: scatter plot already shows that a SLM is not viable for this data, and polynomial (or greater power model) is needed to fit model
# 2. Homoscedasticity & Residuals: to check - fit an initial quad model to check resid & R2-adj:

# show that a SLM is not good for this data based on summary stats (R2 & adj is 0 )
mod0 <- lm(MPG ~ Speed_.mph., data = calib_data)

# this is an initial model to degree 2:
mod1_init <- lm(MPG ~ Speed_.mph. + I(Speed_.mph.^2), data = calib_data)

# creating residual plots for mod1: checks for heterosced. + irregular/influential points
par(mfrow = c(2,2))
plot(mod1_init)

# identify influential points using Cook's distance
# by grabbing whichever point most hurts model fit 
# (circular - not a real influence metric)

cooksd <- cooks.distance(mod1_init)
thresh <- 4 / nrow(calib_data) # common rule of thumb thresh
influential <- which (cooksd > thresh)

# inspect which points get flagged AND WHY before deleting
plot(cooksd, pch = 19, main = "Cook's Distance - mod1_init")
abline(h = thresh, col = "red", lty = 2)
calib_data[influential, ]

# NOTE: most of these points cluster near the curve's peak (~50-70 mph).
# This is a signal that mod1_init (quadratic) is *misspecified*, not that the data itself is bad
# a quadratic can't flatten near a plateau the
# way this relationship actually does. Confirmed below: fitting the
# quartic model on the FULL uncleaned data gives nearly identical R2adj
# to removing these 9 points first. Only one point (index 183, ~97 mph)
# remains influential even under the quartic - that's the one genuine
# outlier worth removing on its own merits.

calib_data_clean <- calib_data[-influential, ]
mod1_init_clean <- lm(MPG ~ Speed_.mph. + I(Speed_.mph.^2), data = calib_data_clean)
summary(mod1_init_clean)
# R^2-Adj improves substantially after removing Cook's-D flagged points (~0.96)

mod1_logx <- lm(MPG ~ (log(Speed_.mph. + I(Speed_.mph.^2))), data = calib_data_clean)
# really bad - not used any further 

# R^2 adj is still very significant, even though it is slightly lower than the original model
#   what makes it better than the original is that th residual plots are much more random, and significant (Explain more)
mod1_logy <- lm(log(MPG) ~ (Speed_.mph. + I(Speed_.mph.^2)), data = calib_data_clean )
summary(mod1_logy)
par(mfrow = c(2,2))
plot(mod1_logy)


# Q3: 1. fitting several polynomial models and compare them to find the best model
#     2. Explicitly write out the estimated model equation for the polynomial model you decided upon

#1. I'm only going to go up to 5 degrees
mod2 <- lm(log(MPG) ~ Speed_.mph. + I(Speed_.mph.^2) + I(Speed_.mph.^3), data = calib_data_clean)
mod3 <- lm(log(MPG) ~ Speed_.mph. + I(Speed_.mph.^2)+ I(Speed_.mph.^3)+ I(Speed_.mph.^4), data = calib_data_clean)
mod4 <- lm(log(MPG) ~ Speed_.mph. + I(Speed_.mph.^2)+ I(Speed_.mph.^3)+ I(Speed_.mph.^4)+ I(Speed_.mph.^5), data = calib_data_clean)

summary(mod2)
summary(mod3)
summary(mod4)

# ANOVA test comparing different models - formal nested model comparison
anova(mod2, mod3) # is 4-degree worth adding after 3rd?
anova(mod3, mod4) # is 5th degree worth adding?

# difference from mod2 -> mod3 shows a significantly lower RSS value showing that the additional degree is worth adding
# mod3 -> mod4 shows no significant RSS difference, mod4 additional degree not worth it
# confirms mod3 is optimal model

par(mfrow = c(2,2))
plot(mod3)
# Scale-Location and Residuals vs Fitted confirm improved, more constant variance

# estimated model equation: quartic model
#    log(Y_hat) = intercept + b1*Speed + b2*Speed^2 + b3*Speed^3 + b4*Speed^4
#    (see writeup for full coefficient values)

# train/test validation 
# to see if model generalizes well

set.seed(1)
train_idx <- sample(1:nrow(calib_data_clean), 0.8 * nrow(calib_data_clean))
train <- calib_data_clean[train_idx, ]
test  <- calib_data_clean[-train_idx, ]

mod3_train <- lm(log(MPG) ~ Speed_.mph. + I(Speed_.mph.^2) + I(Speed_.mph.^3) + I(Speed_.mph.^4), data = train)

pred_test  <- exp(predict(mod3_train, newdata = test))
rmse_test  <- sqrt(mean((test$MPG - pred_test)^2))

pred_train <- exp(predict(mod3_train))
rmse_train <- sqrt(mean((train$MPG - pred_train)^2))

rmse_train
rmse_test

# Q4: overlay the model chosen in Q3 and overlay on original data scatterplot

# original data scatterplot (unclean and untransformed):

calib_scatter <- plot(calib_data$Speed, calib_data$MPG,
                     main = "MPG vs Speed of the Bike",
                     xlab = "Speed of Bike (mph)",
                     ylab = "MPG",
                     pch = 19, col = "pink")

# smooth line to fit on original data:
speed_seq <- seq(min(calib_data$Speed_.mph.), max(calib_data$Speed_.mph.), length.out = 100)

# using mod3 w log(MPG)
pred_logMPG <- predict(mod3, newdata = data.frame(Speed_.mph. = speed_seq))
pred_MPG = exp(pred_logMPG)

lines(speed_seq, pred_MPG, col = "red", lwd = 2)


# Q5: is there reason to believe that the two variables have a statistically significant relationship?

# all coefficient p-values < 0.05 -> statistically significant relationship
# supported further by the anova() nested F-tests above


# Q6: calc the coefficient of determination for the model on the original measurement scale 
#     calc R^2 (use back transform on mod3)

pred_mpg <- exp(predict(mod3, newdata = calib_data))
real_mpg <- calib_data$MPG
resid_orig <- (real_mpg - pred_mpg)

sq_error <- sum(resid_orig^2)
sq_total <- sum((real_mpg - mean(real_mpg))^2)

R2_val <- 1 - (sq_error / sq_total)
R2_val # [1] 0.9629595

# Q7: find the point when speed has the highest MPG on avg
# using a numerical method since it is easier in comparison to 
# getting a sequence of data from the min to max stepped by scale of 0.1 (smooth data)
data_seq <- seq(min(calib_data$Speed_.mph.), max(calib_data$Speed_.mph.), by = 0.1)
seq_data <- data.frame(Speed_.mph. = data_seq)

# back transforming the model and predicting MPG for each speed based on mod3:
seq_data$predicted_logMPG <- predict(mod3, newdata = seq_data)
seq_data$predicted_MPG <- exp(seq_data$predicted_logMPG)

# finding the index and min/max mpg and speed
max_mpg_index <- which.max(seq_data$predicted_MPG)
optimal_speed <- seq_data$Speed[max_mpg_index]
optimal_mpg <- seq_data$predicted_MPG[max_mpg_index]

# optimal values:
optimal_mpg
#[1] 38.32054
optimal_speed
#[1] 63.10003


# Q8: using original, untransformed data: overlay 90% confidence bands for mean MPG as functions
#         of the speed (back transforms for confidence bands)

# get predictions of CI:
pred_CI <- predict(mod3, newdata = data.frame( Speed_.mph.= speed_seq), interval = "confidence", level = 0.90)

# lower and upper bounds:
lwr_bound <- pred_CI[, "lwr"]
upper_bound <- pred_CI[, "upr"]

# (utilize the same plot from part 4 of the scatterplot with regression line overlay of mod3)

# upper and lower bound dotted lines:
lines(speed_seq, exp(upper_bound), col= "purple", lty = 2, lwd = 2)
lines(speed_seq, exp(lwr_bound), col= "purple", lty = 2, lwd = 2)
