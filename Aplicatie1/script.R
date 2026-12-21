library(readr)
library(dplyr)
library(ggplot2)

set.seed(2024)

# Folderul scriptului, ca sa functioneze la fel din RStudio, Rscript sau source(),
# indiferent de working directory (root-ul proiectului sau Aplicatie1/)
gaseste_dir_script <- function() {
  if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
    p <- rstudioapi::getSourceEditorContext()$path
    if (nzchar(p)) return(dirname(normalizePath(p)))
  }
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- grep("^--file=", args, value = TRUE)
  if (length(file_arg) == 1) {
    return(dirname(normalizePath(sub("^--file=", "", file_arg))))
  }
  for (i in rev(seq_len(sys.nframe()))) {
    ofile <- sys.frame(i)$ofile
    if (!is.null(ofile) && nzchar(ofile)) return(dirname(normalizePath(ofile)))
  }
  getwd()
}
dir_script <- gaseste_dir_script()
cale_date  <- file.path(dir_script, "..", "date", "a1_cross_section.csv")
cale_out   <- file.path(dir_script, "outputs")
dir.create(cale_out, showWarnings = FALSE)  # folder pentru graficele exportate (infografic)

# Test Jarque-Bera (H0: distributie normala) - implementare manuala, fara pachete extra
jarque_bera <- function(x) {
  x <- x[is.finite(x)]
  n <- length(x)
  s <- mean((x - mean(x))^3) / sd(x)^3
  k <- mean((x - mean(x))^4) / sd(x)^4
  jb <- n / 6 * (s^2 + (k - 3)^2 / 4)
  c(JB = jb, p_value = pchisq(jb, df = 2, lower.tail = FALSE))
}


## Se citesc datele

a1 <- read_csv(cale_date, show_col_types = FALSE)
dim(a1)
head(a1)


## EDA

summary(a1) # statistici descriptive

colSums(is.na(a1)) #valori lipsa pe coloane

# distribuția randamentului bursier
ggplot(a1, aes(x = y_return)) +
  geom_histogram(bins = 20, fill = "blue", color = "white") +
  labs(title = "Randamentul bursier in 2024 (80 tari)",
       x = "Randament anual (%)", y = "Numar de tari")
ggsave(file.path(cale_out, "a1_hist_y_return.png"), width = 7, height = 4, dpi = 150)

# relatie dintre randament si stabilitate politica

ggplot(a1, aes(x = pol_stab, y = y_return)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE, color = "darkred") +
  labs(title = "Randament vs stabilitate politica",
       x = "Stabilitate politica (WGI)", y = "Randament anual (%)")
ggsave(file.path(cale_out, "a1_scatter_polstab.png"), width = 7, height = 4, dpi = 150)

# normalitatea randamentelor

shapiro.test(a1$y_return)
jarque_bera(a1$y_return)

qqnorm(a1$y_return)
qqline(a1$y_return, col = "red")

cor(a1[, c("y_return", "pol_stab", "gdp_growth", "inflation", "gdp_pc")],
    use = "pairwise.complete.obs")

# Modelul de regresie liniara (OLS)

# Y = randament bursier; X de interes = stabilitate politica; controale = macro
m1 <- lm(y_return ~ pol_stab + gdp_growth + inflation + gdp_pc, data = a1)
summary(m1)

# Validarea ipotezelor modelului

# Heteroscedasticitate (H0: varianța reziduurilor e constanta)
lmtest::bptest(m1)

# Multicoliniaritate (VIF > 10 = problema)
car::vif(m1)

# Normalitatea reziduurilor
shapiro.test(residuals(m1))
jarque_bera(residuals(m1))

# Daca bptest da p < 0.05 -> erori standard ROBUSTE:
lmtest::coeftest(m1, vcov = sandwich::vcovHC(m1, type = "HC1"))

# Extinderea modelului

# log pe PIB/locuitor: o creștere relativa conteaza, nu una absoluta de 1 USD
a1 <- a1 %>% mutate(log_gdp_pc = log(gdp_pc))
m2 <- lm(y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc, data = a1)
summary(m2)

# comparam modelele (AIC mai mic = mas compenseaza potrivire si complexitate)
AIC(m1, m2)

# Forma functionala polinomiala: termen patratic pe log(PIB/locuitor)
# (log-log pe Y nu e posibil: y_return are valori negative; testam neliniaritatea pe X)
m3 <- lm(y_return ~ pol_stab + gdp_growth + inflation +
           log_gdp_pc + I(log_gdp_pc^2), data = a1)
summary(m3)
AIC(m2, m3)        # m3 merita doar daca AIC scade clar
anova(m2, m3)      # test F pentru termenul patratic
lmtest::coeftest(m3, vcov = sandwich::vcovHC(m3, type = "HC1"))

# semnificativ? verificam si robustetea fara Argentina (un singur outlier poate schimba concluzia)
# m1 fara ARG - pentru comparatie cu m1 (inflația devine nesemnificativa: p = 0.76 HC1)
m1b <- lm(y_return ~ pol_stab + gdp_growth + inflation + gdp_pc,
          data = filter(a1, country_iso3 != "ARG"))
lmtest::coeftest(m1b, vcov = sandwich::vcovHC(m1b, type = "HC1"))

# m2 fara ARG - pentru comparatie cu m2 (inflația: p = 0.68 HC1)
m2b <- lm(y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc,
          data = filter(a1, country_iso3 != "ARG"))
lmtest::coeftest(m2b, vcov = sandwich::vcovHC(m2b, type = "HC1"))

# Evaluare predictiva (train/test)

set.seed(2024)  # reproductibilitate

# impartim cele 80 de tari: 70% pentru antrenare, 30% pentru testare
idx_train <- sample(1:nrow(a1), size = round(0.7 * nrow(a1)))
train <- a1[idx_train, ]
test  <- a1[-idx_train, ]

# antrenam OLS pe train si prezicem pe test (tari pe care modelul NU le-a vazut)
m_ols <- lm(y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc, data = train)
pred_ols <- predict(m_ols, newdata = test)

# metrici de eroare
rmse <- function(real, pred) sqrt(mean((real - pred)^2))
mae  <- mean(abs(test$y_return - pred_ols))
c(RMSE = rmse(test$y_return, pred_ols), MAE = mae)

# Regularizare: Ridge, Lasso, Elastic Net
library(glmnet)

form <- y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc
x_train <- model.matrix(form, data = train)[, -1]
x_test  <- model.matrix(form, data = test)[, -1]
y_train <- train$y_return

set.seed(2024)
cv_ridge <- cv.glmnet(x_train, y_train, alpha = 0)    # Ridge (L2)
cv_lasso <- cv.glmnet(x_train, y_train, alpha = 1)    # Lasso (L1)
cv_enet  <- cv.glmnet(x_train, y_train, alpha = 0.5)  # Elastic Net

# predictii pe test
pred_ridge <- predict(cv_ridge, newx = x_test, s = "lambda.min")
pred_lasso <- predict(cv_lasso, newx = x_test, s = "lambda.min")
pred_enet  <- predict(cv_enet,  newx = x_test, s = "lambda.min")

# comparatie RMSE pe acelasi set de test
c(OLS = rmse(test$y_return, pred_ols),
  Ridge = rmse(test$y_return, pred_ridge),
  Lasso = rmse(test$y_return, pred_lasso),
  ElasticNet = rmse(test$y_return, pred_enet))

# metrici comparative pe test: RMSE, MAE, R2 out-of-sample
metrici_test <- function(real, pred) {
  pred <- as.numeric(pred)
  c(RMSE = sqrt(mean((real - pred)^2)),
    MAE  = mean(abs(real - pred)),
    R2   = 1 - sum((real - pred)^2) / sum((real - mean(real))^2))
}
tab_ml <- rbind(
  OLS        = metrici_test(test$y_return, pred_ols),
  Ridge      = metrici_test(test$y_return, pred_ridge),
  Lasso      = metrici_test(test$y_return, pred_lasso),
  ElasticNet = metrici_test(test$y_return, pred_enet)
)
print(tab_ml)
write.csv(data.frame(model = rownames(tab_ml), tab_ml, row.names = NULL),
          file.path(cale_out, "a1_tabel_comparatie_ml.csv"), row.names = FALSE)

# ce coeficienti pastreaza Lasso? (cei adusi la 0 au fost eliminati)
coef(cv_lasso, s = "lambda.min")

# k-fold CV pentru OLS (comparatie corecta cu ML)

set.seed(2024)
k <- 10
folds <- sample(rep(1:k, length.out = nrow(a1)))   # eticheta fiecare tari cu un fold

rmse_cv <- sapply(1:k, function(i) {
  tr <- a1[folds != i, ]      # antrenare pe 9 fold-uri
  te <- a1[folds == i, ]      # test pe fold-ul i
  m  <- lm(form, data = tr)
  sqrt(mean((te$y_return - predict(m, newdata = te))^2))
})
rmse_cv          # eroarea pe fiecare fold
mean(rmse_cv)    # eroarea medie = estimarea stabila


# 8. Scenariu de prognoza

# valoarea tipica (baseline) a variabilelor explicative
# (medianele sunt mai robuste la outlieri decat mediile, ex. inflatia Argentinei)
baseline <- data.frame(
  pol_stab    = median(a1$pol_stab),
  gdp_growth  = median(a1$gdp_growth),
  inflation   = median(a1$inflation),
  log_gdp_pc  = median(a1$log_gdp_pc)
)

# scenariu: stabilitatea politica creste cu 0.5 puncte, restul raman la medie
scenariu <- baseline
scenariu$pol_stab <- baseline$pol_stab + 0.5

# prognoza cu interval de incredere 95%
predict(m2, newdata = baseline, interval = "confidence")
predict(m2, newdata = scenariu, interval = "confidence")


## 9. Sub-esantionul ESI (26 tari cu date ESI: 25 din UE + Turcia)
a1_esi <- a1 %>% filter(!is.na(esi))
nrow(a1_esi)                 # 26 tari (25 UE + TUR)

# corelatia bruta ESI - randament
cor(a1_esi$esi, a1_esi$y_return)

m_esi <- lm(y_return ~ esi + pol_stab + gdp_growth + inflation + log_gdp_pc,
            data = a1_esi)
summary(m_esi)
lmtest::coeftest(m_esi, vcov = sandwich::vcovHC(m_esi, type = "HC1"))

## 10. Sub-esantionul EPU (20 tari, aici 19 in A1)
a1_epu <- a1 %>% filter(!is.na(epu))
nrow(a1_epu)                 # 19 tari

cor(a1_epu$epu, a1_epu$y_return)

m_epu <- lm(y_return ~ epu + pol_stab + gdp_growth + inflation + log_gdp_pc,
            data = a1_epu)
summary(m_epu)
lmtest::coeftest(m_epu, vcov = sandwich::vcovHC(m_epu, type = "HC1"))

## 11. Dummy UE si termeni de interactiune

# lista tarilor UE-27 (pentru dummy)
eu_iso3 <- c("AUT", "BEL", "BGR", "HRV", "CYP", "CZE", "DNK", "EST", "FIN", "FRA",
             "DEU", "GRC", "HUN", "IRL", "ITA", "LVA", "LTU", "LUX", "MLT", "NLD",
             "POL", "PRT", "ROU", "SVK", "SVN", "ESP", "SWE")
a1 <- a1 %>% mutate(dummy_ue = as.integer(country_iso3 %in% eu_iso3))
table(a1$dummy_ue)

# dummy in model: difera randamentul mediu UE vs non-UE (toate celelalte constante)?
m_ue <- lm(y_return ~ pol_stab + dummy_ue + gdp_growth + inflation + log_gdp_pc,
           data = a1)
summary(m_ue)

# interactiune: efectul ESI depinde de stabilitatea politica? (tari cu ESI: 25 UE + TUR)
m_inter <- lm(y_return ~ esi * pol_stab + gdp_growth + inflation + log_gdp_pc,
              data = a1_esi)
summary(m_inter)
lmtest::coeftest(m_inter, vcov = sandwich::vcovHC(m_inter, type = "HC1"))

## 12. Metrici suplimentare pe setul de test (MAPE, R2 out-of-sample)

# ATENTIE: Y are valori negative si aproape de 0 -> MAPE e instabil/nedefinit semantic;
# il raportam pentru cerinta, dar il interpretam cu prudenta
mape    <- mean(abs((test$y_return - pred_ols) / test$y_return)) * 100
r2_test <- 1 - sum((test$y_return - pred_ols)^2) /
               sum((test$y_return - mean(test$y_return))^2)
c(RMSE = rmse(test$y_return, pred_ols), MAE = mae, MAPE = mape, R2_test = r2_test)

## 13. Grafice suplimentare EDA

# boxplot: evidentiaza valorile extreme
ggplot(a1, aes(y = y_return)) +
  geom_boxplot(fill = "lightblue") +
  labs(title = "Boxplot - randamentul bursier 2024", y = "Randament anual (%)", x = NULL)
ggsave(file.path(cale_out, "a1_boxplot_y.png"), width = 5, height = 4, dpi = 150)

# matricea de corelatii ca heatmap (fara pachet suplimentar)
cor_m <- cor(a1[, c("y_return", "pol_stab", "gdp_growth", "inflation", "gdp_pc")],
             use = "pairwise.complete.obs")
ggplot(as.data.frame(as.table(cor_m)), aes(Var1, Var2, fill = Freq)) +
  geom_tile(color = "white") +
  geom_text(aes(label = round(Freq, 2))) +
  scale_fill_gradient2(low = "steelblue", mid = "white", high = "firebrick",
                       midpoint = 0, name = "r") +
  labs(title = "Matricea de corelatii", x = NULL, y = NULL) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave(file.path(cale_out, "a1_corr_heatmap.png"), width = 6, height = 5, dpi = 150)

## 14. Diagnostic reziduuri (m1)

png(file.path(cale_out, "a1_residuals_m1.png"), width = 1200, height = 1000, res = 150)
par(mfrow = c(2, 2))
plot(m1)
par(mfrow = c(1, 1))
dev.off()

## 15. Export tabele pentru infografic

# coeficienti din model (OLS clasic)
exporta_coef <- function(model, nume) {
  co <- as.data.frame(summary(model)$coefficients)
  names(co) <- c("estimate", "std_error", "t_value", "p_value")
  co$term <- rownames(co)
  co$model <- nume
  co[, c("model", "term", "estimate", "std_error", "t_value", "p_value")]
}

# coeficienti cu erori robuste HC1
exporta_coef_hc1 <- function(model, nume) {
  ct <- lmtest::coeftest(model, vcov = sandwich::vcovHC(model, type = "HC1"))
  co <- as.data.frame(unclass(ct))   # coeftest are metoda proprie de as.data.frame
  names(co) <- c("estimate", "std_error", "t_value", "p_value")
  co$term <- rownames(co)
  co$model <- nume
  co[, c("model", "term", "estimate", "std_error", "t_value", "p_value")]
}

tabel_ols <- rbind(
  exporta_coef(m1, "m1"),
  exporta_coef(m2, "m2"),
  exporta_coef(m1b, "m1_fara_ARG"),
  exporta_coef(m2b, "m2_fara_ARG"),
  exporta_coef(m3, "m3_polinomial")
)
write.csv(tabel_ols, file.path(cale_out, "a1_tabel_ols.csv"), row.names = FALSE)

tabel_ols_hc1 <- rbind(
  exporta_coef_hc1(m1, "m1"),
  exporta_coef_hc1(m2, "m2"),
  exporta_coef_hc1(m1b, "m1_fara_ARG"),
  exporta_coef_hc1(m2b, "m2_fara_ARG"),
  exporta_coef_hc1(m3, "m3_polinomial")
)
write.csv(tabel_ols_hc1, file.path(cale_out, "a1_tabel_ols_hc1.csv"), row.names = FALSE)

tabel_subesantioane <- rbind(
  exporta_coef(m_esi, "m_esi_25UE_TUR"),
  exporta_coef(m_epu, "m_epu"),
  exporta_coef(m_ue, "m_ue"),
  exporta_coef(m_inter, "m_inter_esi_x_pol_stab")
)
write.csv(tabel_subesantioane, file.path(cale_out, "a1_tabel_subesantioane.csv"), row.names = FALSE)

# statistici descriptive pentru EDA
variabile_desc <- c("y_return", "pol_stab", "esi", "epu", "gdp_growth", "inflation", "gdp_pc")
stat_desc <- data.frame(
  variabila = variabile_desc,
  n = sapply(a1[variabile_desc], function(x) sum(!is.na(x))),
  medie = sapply(a1[variabile_desc], mean, na.rm = TRUE),
  median = sapply(a1[variabile_desc], median, na.rm = TRUE),
  sd = sapply(a1[variabile_desc], sd, na.rm = TRUE),
  min = sapply(a1[variabile_desc], min, na.rm = TRUE),
  max = sapply(a1[variabile_desc], max, na.rm = TRUE)
)
write.csv(stat_desc, file.path(cale_out, "a1_statistici.csv"), row.names = FALSE)
