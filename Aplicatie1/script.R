# =============================================================================
# APLICATIA 1 - Modele de regresie pe date transversale si introducere in ML
# Determinanti ai performantei bursiere: incredere, risc politic si zgomot agregat
#
# Script integral in R, reproductibil 100%, fara setwd():
#   - Rscript Aplicatie1/script.R          (din radacina proiectului)
#   - Rscript script.R                     (din folderul Aplicatie1/)
#   - source("Aplicatie1/script.R")         (in RStudio, din orice working dir)
#
# Structura urmeaza LITERAL cele 6 puncte oficiale din PDF-ul de cerinte (A1):
#   1. Fundamentarea teoretica si contextualizarea aplicatiei
#   2. Analiza exploratorie a datelor
#   3. Modelare econometrica clasica
#   4. Extinderea modelului si scenarii de prognoza
#   5. Regularizare si integrarea tehnicilor ML
#   6. Discutii si validarea rezultatelor
#
# Reguli metodologice aplicate din Seminarul 7 ("Tutorial proiect") si Seminarul 8:
#   - literatura = studii cu date, metoda, rezultat si reper de magnitudine;
#     semne asteptate stabilite INAINTE de estimari, verdict final confirm/infirm;
#   - ipotezele OLS testate in ordine: forma functionala (RESET) -> influenta
#     (Cook, prag 4/n, fara eliminare automata) -> coliniaritate (VIF) ->
#     homoscedasticitate (BP / White) + erori robuste HC1 mereu raportate ->
#     normalitate (Shapiro-Wilk, Jarque-Bera, QQ-plot);
#   - PE DATE TRANSVERSALE NU testam autocorelarea (Durbin-Watson / Breusch-Godfrey
#     sunt pentru serii temporale; la cross-section erorile intre tari diferite nu
#     au o ordine temporala naturala - Seminar 7);
#   - prognoza: raportam AMBele intervale (interval pentru media conditionata
#     `confidence` si interval de predictie individuala `prediction`) si verificam
#     explicit daca punctul prognozat e in interiorul datelor sau extrapolare;
#   - predictiv: RMSE comparat cu sd(y) si cu modelul naiv (media lui y din train),
#     pe un singur split SI prin cross-validation / mai multe seed-uri (la N mic);
#     MAPE nu este metrica valida cand Y trece prin 0 (il aratam doar ca dovada a
#     invaliditatii lui); PDF-ul cere "RMSE, MAE, MAPE SAU R2 ajustat";
#   - extinderi (Seminar 8): efect marginal la termen patratic si la interactiune
#     (nu interpretam coeficientul brut din interactiune!), coliniaritate structurala
#     rezolvata prin CENTRARE (nu schimba R2 sau predictiile), test Chow / Wald pe
#     toate restrictiile pentru grupuri (UE vs non-UE).
# =============================================================================

## 0. PREGATIREA MEDIULUI SI FUNCTII AJUTATOARE ---------------------------------

# Incarcam doar pachetele folosite efectiv in script. Restul (lmtest, sandwich,
# car, stargazer) sunt apelate cu `pachet::functie`, deci nu poluam spatiul de nume.
library(readr)
library(dplyr)
library(ggplot2)
library(glmnet)

set.seed(2024)  # seed global initial; blocurile aleatoare au propriul set.seed mai jos

# Folderul scriptului, ca sa functioneze la fel din RStudio, Rscript sau source(),
# indiferent de working directory (radacina proiectului sau Aplicatie1/)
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
dir.create(cale_out, showWarnings = FALSE, recursive = TRUE)  # grafice + tabele pentru infografic

# Test Jarque-Bera (H0: distributie normala) - implementare manuala, fara pachete extra.
# Folosim sd(x) (cu n - 1 la numitor), de aceea pe reziduurile lui m1 obtinem
# JB = 10,78 (p = 0,0046), iar tseries::jarque.bera.test (care foloseste momente
# cu numitorul n) da X^2 = 12,16 (p = 0,0023) - ambele resping normalitatea clar.
jarque_bera <- function(x) {
  x <- x[is.finite(x)]
  n <- length(x)
  s <- mean((x - mean(x))^3) / sd(x)^3
  k <- mean((x - mean(x))^4) / sd(x)^4
  jb <- n / 6 * (s^2 + (k - 3)^2 / 4)
  c(JB = jb, p_value = pchisq(jb, df = 2, lower.tail = FALSE))
}

# Coeficienti OLS clasici / robusti HC1 in format lung (folositi la exporturi)
exporta_coef <- function(model, nume) {
  co <- as.data.frame(summary(model)$coefficients)
  names(co) <- c("estimate", "std_error", "t_value", "p_value")
  co$term <- rownames(co)
  co$model <- nume
  co[, c("model", "term", "estimate", "std_error", "t_value", "p_value")]
}

exporta_coef_hc1 <- function(model, nume) {
  ct <- lmtest::coeftest(model, vcov = sandwich::vcovHC(model, type = "HC1"))
  co <- as.data.frame(unclass(ct))   # coeftest are metoda proprie de as.data.frame
  names(co) <- c("estimate", "std_error", "t_value", "p_value")
  co$term <- rownames(co)
  co$model <- nume
  co[, c("model", "term", "estimate", "std_error", "t_value", "p_value")]
}

# Metrici de eroare pe esantion nefolosit la estimare (out-of-sample)
rmse <- function(real, pred) sqrt(mean((real - as.numeric(pred))^2))
mae  <- function(real, pred) mean(abs(real - as.numeric(pred)))
metrici_test <- function(real, pred) {
  pred <- as.numeric(pred)
  c(RMSE = sqrt(mean((real - pred)^2)),
    MAE  = mean(abs(real - pred)),
    R2   = 1 - sum((real - pred)^2) / sum((real - mean(real))^2))
}

# Testul White generalizat (H0: homoscedasticitate): regresia reziduurilor la
# patrat pe regresori + patratele lor + produsele incrucisate; statistica = n*R^2
# din regresia auxiliara, df = numarul regresorilor auxiliari (fara intercept).
# Implementare interna din model.frame(model): nu depinde de working directory.
test_white <- function(model) {
  raw_vars <- all.vars(delete.response(terms(model)))
  X <- model.matrix(~ ., data = model.frame(model)[, raw_vars, drop = FALSE])[, -1, drop = FALSE]
  nms <- colnames(X)
  cols <- list()
  for (j in seq_along(nms)) cols[[length(cols) + 1]] <- X[, j]
  for (j in seq_along(nms)) cols[[length(cols) + 1]] <- X[, j]^2
  if (length(nms) >= 2) {
    for (j in 1:(length(nms) - 1)) {
      for (k in (j + 1):length(nms)) cols[[length(cols) + 1]] <- X[, j] * X[, k]
    }
  }
  Z <- cbind(1, do.call(cbind, cols))   # intercept + regresori + patrate + cross-termeni
  u2 <- residuals(model)^2
  fit <- lm.fit(Z, u2)
  r2 <- 1 - sum(fit$residuals^2) / sum((u2 - mean(u2))^2)
  lm_stat <- length(u2) * r2
  df_w <- ncol(Z) - 1
  c(statistic = lm_stat, df = df_w,
    p_value = pchisq(lm_stat, df = df_w, lower.tail = FALSE))
}

# Efect marginal liniar combinat L' * beta cu eroare standard delta-method pe vcov
efect_liniar <- function(model, L, V = sandwich::vcovHC(model, type = "HC1")) {
  b <- stats::coef(model)
  L <- L[names(b)]
  L[is.na(L)] <- 0
  est <- as.numeric(sum(L * b))
  se  <- sqrt(as.numeric(t(L) %*% V %*% L))
  df  <- df.residual(model)
  tc  <- qt(0.975, df = df)
  c(estimate = est, se = se, t_value = est / se,
    p_value = 2 * pt(abs(est / se), df = df, lower.tail = FALSE),
    ci_low = est - tc * se, ci_high = est + tc * se)
}


## 1. FUNDAMENTAREA TEORETICA SI CONTEXTUALIZAREA APLICATIEI --------------------

# 1.a Formalizarea contextului pe baza teoriei economice si a literaturii recente
# Sinteza completa (texte integrale citite, tabele verificate, APA 7): ../LITERATURA.md
# Opt studii din ultimii 5 ani (2022-2026 dupa anul volumului tiparit; toate sunt
# oricum intre 2021 si 2026 si dupa anul online-first) + fundamentul clasic:
#   - Gaspar & Xu (2025), IREF 104, 104703: incredere consumatori vs randamente,
#     lunar 2007-2023 -> cauzalitate BIDIRECTIONALA in tarile dezvoltate (efect de
#     bogatie + sentiment), asimetrie in China. => risc de endogeneitate.
#   - Wang (2024), Eur. J. Finance 30(13), 1437-1469: sentiment vs randamente pe
#     30 piete -> relatie NEGATIVA in medie (mai puternica intraday), dar heterogene
#     intre piete (cultura, integritate). => semnul sentimentului nu e unic.
#   - Chiang (2022), JRFM 15(1), art. 28: GED-GARCH pe 16 indici, lunar 1990-2021 ->
#     TOTI cei 15 coeficienti pe nivelul EPU sunt negativi (-1,7804 SUA ... -0,1306
#     Columbia), DAR R2 doar 0,2% - 6,6%! In spec. extinsa (Tab. 4, dln EPU):
#     SUA -0,0484 (R2 adj 5%), World -0,0823 (R2 adj 11%). Semnificativ statistic
#     pe mii de luni NU inseamna putere explicativa mare!
#   - Elroukh (2026), Applied Economics Letters 33(20), 4028-4032: panel G7, Pooled
#     Dynamic CCE -> un soc exogen de +1 unitate in EPU reduce randamentul cu 2,1%
#     si EPU prezice randamentele (Granger panel).
#   - Salisu, Lasisi & Tchankam (2022), Eur. J. Finance 28(9), 889-906: G7+Elvetia,
#     peste un secol de date lunare GPR -> coeficiente GPR in general negative
#     (cu control: DE -0,1257, JP -0,0894, US -0,0687, dar IT +0,0162 si pe
#     amenintari GPRT UK +0,0350!), castiguri RMSFE out-of-sample fata de modelul fara GPR.
#   - Caldara & Iacoviello (2022), AER 112(4), 1194-1225: indice GPR din presa ->
#     GPR ridicat prevesteste investitii si ocupare mai mici si risc de rezultate negative.
#   - Li et al. (2024), Australian Economic Papers 63(1), 145-162: experiment natural
#     (racheta lansata gresit din Taiwan) -> scadere cauzala a preturilor actiunilor
#     legate de Taiwan, canalul fiind cresterea ratei cerute de randament.
#   - Ma et al. (2024), IJFS 12(2), art. 51: 23.677 obs. firma-an China (2011-2020),
#     FE firma + an -> risc politic perceput (CPR din MD&A) creste riscul de CRASH
#     (NCSKEW +0,0723, DUVOL +0,0440 cu controale; IV mai mari), NU media randamentului!
#   - Fundament clasic: Baker & Wurgler (2006), J. of Finance 61(4), 1645-1680 ->
#     sentimentul afecteaza mai mult titlurile greu de evaluat/arbitrat; efectele
#     medii se pot anula in cross-sectiune larga.

# Semne asteptate scrise INAINTE de a privi estimarile (Seminar 7):
#   beta_pol_stab   > 0  (stabilitate politica mai mare -> prima de risc mai mica ->
#                         randament cerut mai mic -> pret mai mare azi / randament
#                         mai mare, in logica Canalei riscului politic pretuit;
#                         daca privim pur randamentul asteptat ex-ante, o prima de
#                         risc MAI MICA ar putea chiar reduce randamentul asteptat
#                         in echilibru - discutam aceasta ambiguitate la 6.a!)
#   beta_esi        > 0  cu rezerva (Gaspar & Xu: efect de bogatie pozitiv, dar
#                         cauzalitate inversa; Wang: in unele piete sentimentul
#                         ridicat precede corectii -> relatie negativa)
#   beta_epu        < 0  (incertitudine de politica economica mai mare -> aversiune
#                         la risc / amanare investitii -> presiune negativa pe piata)
#   beta_interact   nespecificat a priori ferm: ESI ar putea conta mai mult cand
#                   stabilitatea politica e ridicata (increderea se traduce in
#                   investitii), deci interactiune ESI x pol_stab pozitiva ca ipoteza
#                   exploratorie, fara sustinere puternica in literatura.
#   Controale macro: gdp_growth > 0 (fundamentele profiturilor ciclul economic);
#   inflation ambiguu (semnal de cerere vs erodare a marjelor / dobanzi mai mari);
#   log_gdp_pc ambiguu (dezvoltare financiara vs maturitate randamente mai mici).

# 1.b Traducerea relatiilor teoretice in modele empirice + motivarea ML
# Y = y_return (randamentul anual al indicelui bursier principal, %, World Bank).
# Modelele estimate (exact ecuatiile din acest script - vezi sectiunile 3 si 4):
#   m1: y_return = b0 + b1*pol_stab + b2*gdp_growth + b3*inflation + b4*gdp_pc + e
#   m2: y_return = b0 + b1*pol_stab + b2*gdp_growth + b3*inflation + b4*log(gdp_pc) + e
# (Somajul si ratele dobanzii din CSV NU intra in modelele de baza din cauza valorilor
#  lipsa: somajul are 15 NA (raman 65 tari), rata dobanzii la imprumut lending_rate are
#  50 NA (raman doar 30 tari), iar rata dobanzii pe 3 luni interest_rate_3m are 73 NA
#  (raman doar 7 tari). Introducerea lor in modelul principal ar reduce drastic N si ar
#  selectiona un esantion puternic deplasat spre UE/EMURI dezvoltate. Sensibilitatea la
#  includerea somajului pe cele 65 de tari disponibile este testata separat la 4.b.)
# Extinderea cu ML (Ridge, Lasso, Elastic Net): nu inlocuieste inferenta OLS, ci testeaza
# daca regularizarea (penalizarea L2 / L1) gaseste structura predictiva out-of-sample
# atunci cand coeficientii OLS individuali sunt instabili la N = 80 si p = 4 regresori.


## 2. ANALIZA EXPLORATORIE A DATELOR (EDA) -------------------------------------

# 2.a Descrierea variabilelor (definitii, unitati, surse, periodicitate, colectare)
# Detalii complete si coduri API: ../../date/DICTIONAR_DATE.md (sau date/DICTIONAR_DATE.md)
# Eseantion: sectiune transversala (cross-section) de 80 tari, anul 2024 (1 obs./tara).
# Colectare: extragere automata prin API-uri publice (World Bank REST API, Eurostat
# JSON-stat API) si fisierul oficial All_Country_Data.xlsx de pe policyuncertainty.com,
# agregare pe an 2024 (pentru seriile lunare ESI si EPU s-a luat media celor 12 luni).
#   y_return    (%)          - World Bank CM.MKT.INDX.ZG (S&P Global Equity Indices,
#                             randament anual al indicelui principal al pietei)
#   pol_stab    (scor -2.5..+2.5) - World Bank GOV_WGI_PV.EST (WGI: stabilitate
#                             politica si absenta violentei/terorismului)
#   esi         (indice ~100) - Eurostat ei_bssi_m_r2 (Economic Sentiment Indicator,
#                             serie lunara ajustata sezonier -> media anuala 2024)
#   epu         (indice)      - Baker, Bloom & Davis (policyuncertainty.com), media
#                             lunara 2024 (frecventa originala: lunara)
#   gdp_growth  (% anual)     - World Bank NY.GDP.MKTP.KD.ZG (PIB real, ritm de crestere)
#   inflation   (% anual)     - World Bank FP.CPI.TOTL.ZG (inflatie IPC)
#   gdp_pc      (USD curenti) - World Bank NY.GDP.PCAP.CD (PIB pe locuitor)
# Periodicitate originala: anuala (WGI, Y, PIB, inflatie, PIB/loc) si lunara agregata
# la medie anuala (ESI, EPU). Frecventa de analiza in A1: anuala, un singur an.

a1 <- read_csv(cale_date, show_col_types = FALSE)
print(dim(a1))          # 80 randuri (tari) x coloane din CSV-ul sursa
print(head(a1))

# 2.b Analize statistice descriptive si grafice privind distributiile si corelatiile
print(summary(a1))
print(colSums(is.na(a1)))  # valori lipsa: esi 54 NA (26 tari au ESI), epu 61 NA (19 tari),
                           # unemployment 15 NA (65 tari), lending_rate 50 NA (30 tari),
                           # interest_rate_3m 73 NA (7 tari); variabilele de baza au 0 NA.

# Statistici descriptive (tabelul clasic exportat neschimbat pentru compatibilitate)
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
print(stat_desc)
write.csv(stat_desc, file.path(cale_out, "a1_statistici.csv"), row.names = FALSE)

# Histograma randamentelor
# Nota R: un `ggplot(...) + ...` neasignat la nivel superior este tiparit automat de
# Rscript pe device-ul implicit -> ar crea fisierul nedorit Rplots.pdf in working dir.
# De aceea fiecare grafic este asignat intr-un obiect p_* si dat explicit lui ggsave().
p_hist <- ggplot(a1, aes(x = y_return)) +
  geom_histogram(bins = 20, fill = "blue", color = "white") +
  labs(title = "Randamentul bursier in 2024 (80 tari)",
       x = "Randament anual (%)", y = "Numar de tari")
ggsave(file.path(cale_out, "a1_hist_y_return.png"), plot = p_hist, width = 7, height = 4, dpi = 150)

# Relatia bruta dintre randament si stabilitate politica (panta aproape zero/negativa)
p_scatter <- ggplot(a1, aes(x = pol_stab, y = y_return)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE, color = "darkred") +
  labs(title = "Randament vs stabilitate politica",
       x = "Stabilitate politica (WGI)", y = "Randament anual (%)")
ggsave(file.path(cale_out, "a1_scatter_polstab.png"), plot = p_scatter, width = 7, height = 4, dpi = 150)

# Boxplot: evidentiaza valorile extreme (Kenia +73,8%, Brazilia -31,4%, Liban etc.)
p_box <- ggplot(a1, aes(y = y_return)) +
  geom_boxplot(fill = "lightblue") +
  labs(title = "Boxplot - randamentul bursier 2024", y = "Randament anual (%)", x = NULL)
ggsave(file.path(cale_out, "a1_boxplot_y.png"), plot = p_box, width = 5, height = 4, dpi = 150)

# Matricea de corelatii (liniara Pearson) + heatmap ggplot2 (fara pachet suplimentar)
cor_m <- cor(a1[, c("y_return", "pol_stab", "gdp_growth", "inflation", "gdp_pc")],
             use = "pairwise.complete.obs")
print(cor_m)
p_heatmap <- ggplot(as.data.frame(as.table(cor_m)), aes(Var1, Var2, fill = Freq)) +
  geom_tile(color = "white") +
  geom_text(aes(label = round(Freq, 2))) +
  scale_fill_gradient2(low = "steelblue", mid = "white", high = "firebrick",
                       midpoint = 0, name = "r") +
  labs(title = "Matricea de corelatii", x = NULL, y = NULL) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave(file.path(cale_out, "a1_corr_heatmap.png"), plot = p_heatmap, width = 6, height = 5, dpi = 150)

# Diagnostic "Gauss" pe randamente: distributie aproape normala? EMH / random walk?
# Ipoteza pietei eficiente (random walk pe log-preturi) ar implica randamente aproape
# de medie nula sau mica si zgomot apropiat de Gauss (clopot simetric, cozi subtiri).
# Verificam empiric: min = -31,38% (BRA), max = +73,82% (KEN), media = 5,92%,
# mediana = 3,40%, sd = 20,34 pp -> asimetrie puternica la dreapta (~1,02) si
# kurtosis Pearson ~5,22 (> 3 = cozi mai groase decat distributia normala).
skew_y <- mean((a1$y_return - mean(a1$y_return))^3) / sd(a1$y_return)^3
kurt_y <- mean((a1$y_return - mean(a1$y_return))^4) / sd(a1$y_return)^4
c(skewness_y = skew_y, kurtosis_pearson_y = kurt_y)
shapiro.test(a1$y_return)   # W = 0,9237, p = 0,000142 -> respingem normalitatea
jarque_bera(a1$y_return)    # JB = 30,27, p = 2,68e-7 -> aceeasi concluzie

# QQ-plot exportat EXPLICIT pe fisier (nu qqnorm liber, care ar crea Rplots.pdf
# in working directory atunci cand scriptul ruleaza fara dispozitiv grafic deschis)
png(file.path(cale_out, "a1_qq_y_return.png"), width = 1000, height = 800, res = 150)
qqnorm(a1$y_return, main = "QQ-plot normal - randament bursier 2024")
qqline(a1$y_return, col = "red", lwd = 2)
dev.off()

# 2.c Documentarea tuturor transformarilor aplicate datelor
# 1) Fara deflationare: randamentul bursier si inflatia/cresterea PIB sunt deja in %;
#    gdp_pc este in USD curenti, dar intra sub forma de LOGARITM (log(gdp_pc)), nu
#    ca nivel deflatat - interpretarea devine semielastica (o crestere cu 1% a
#    PIB/loc asociata cu b4/100 pp in randament).
# 2) Logaritmarea lui gdp_pc: log_gdp_pc = log(gdp_pc). Motiv: (i) PIB/loc variaza de
#    la ~600 USD la >80.000 USD (raport >100x), deci un efect de 1 USD ar fi ireal;
#    (ii) m1 (cu gdp_pc liniar) vs m2 (cu log_gdp_pc) sunt modele NEIMBRICATE - le
#    comparam prin AIC / R2 ajustat, nu prin test F pe modele imbricate.
# 3) Valori lipsa: NU imputam. Modelele pe esantionul complet folosesc doar coloane
#    fara NA (y_return, pol_stab, gdp_growth, inflation, gdp_pc/log_gdp_pc -> N = 80).
#    Pentru ESI (26 tari: 25 UE + Turcia) si EPU (19 tari) lucram pe sub-esantioane
#    explicite, fara a reduce artificial N = 80 la 19 tari in modelul principal.
# 4) Variabile binare / dummy: dummy_ue = 1 pentru tarile membre UE-27 prezente in
#    esantion (26 din 27 - lipseste Malta, MLT, din esantionul A1; 54 non-UE).
#    In sub-esantionul cu date ESI sunt 25 din cele 26 tari UE ale esantionului
#    (Letonia LVA are randament bursier in A1, dar nu intra in sub-esantionul ESI),
#    plus Turcia (TUR, non-UE) -> 25 UE + 1 non-UE = 26 tari.
# 5) Standardizarea (z-score): in glmnet standardizarea predictorilor se face INTERN
#    (implicit standardize = TRUE), iar coeficientii returnati de coef() sunt
#    retransformati pe scala originala a variabilelor. Pentru interpretarea efectelor
#    standardizate (+1 SD in X -> cate pp in Y) calculam explicit la 3.a si 4.
eu_iso3 <- c("AUT", "BEL", "BGR", "HRV", "CYP", "CZE", "DNK", "EST", "FIN", "FRA",
             "DEU", "GRC", "HUN", "IRL", "ITA", "LVA", "LTU", "LUX", "MLT", "NLD",
             "POL", "PRT", "ROU", "SVK", "SVN", "ESP", "SWE")
a1 <- a1 %>% mutate(
  log_gdp_pc = log(gdp_pc),
  dummy_ue   = as.integer(country_iso3 %in% eu_iso3)
)
cat("Tari UE-27 absente din esantionul A1:", paste(setdiff(eu_iso3, a1$country_iso3), collapse = ", "), "\n")
cat("Tari UE din esantion care raman fara ESI:", paste(setdiff(a1$country_iso3[a1$dummy_ue == 1], a1$country_iso3[!is.na(a1$esi)]), collapse = ", "), "\n")
cat("Tari din sub-esantionul ESI care sunt non-UE:", paste(a1$country_iso3[!is.na(a1$esi) & a1$dummy_ue == 0], collapse = ", "), "\n")
cat("Numar tari UE in esantion (dummy_ue = 1):", sum(a1$dummy_ue), " | non-UE:", sum(a1$dummy_ue == 0), "\n")

# 2.d Impartirea in set de antrenare (train) si set de testare (test) - split 70/30
# IMPORTANT pentru reproductibilitate: ordinea apelurilor RNG ramane exact cea
# originala (set.seed(2024) imediat inainte de sample). Blocul sta aici (in 2.d,
# cum cere PDF-ul), inainte de estimarea modelelor din sectiunea 3.
set.seed(2024)  # reproductibilitate

# impartim cele 80 de tari: 70% pentru antrenare (56 tari), 30% pentru testare (24 tari)
idx_train <- sample(1:nrow(a1), size = round(0.7 * nrow(a1)))
train <- a1[idx_train, ]
test  <- a1[-idx_train, ]
cat("Dimensiuni train / test:", nrow(train), "/", nrow(test), "\n")
cat("Media lui y in train:", mean(train$y_return), " | in test:", mean(test$y_return), "\n")
cat("sd(y) total:", sd(a1$y_return), " | sd(y) train:", sd(train$y_return),
    " | sd(y) test:", sd(test$y_return), "\n")

# 2.e (Optional) Tehnici exploratorii ML de tip clustering / PCA
# Nu sunt obligatorii (in PDF sunt marcate "Optional"); cu doar 4 regresori macro si
# N = 80 ne concentram pe modelarea econometrica, regularizare (sect. 5) si extinderile
# cerute la 4. (PCA/K-Means sau Random Forest raman extensii optionale discutate la 6.c.)


## 3. MODELARE ECONOMETRICA CLASICA (OLS) ---------------------------------------

# 3.a Identificarea principalilor determinanti prin modele de regresie multipla
# Y = randament bursier; X de interes = stabilitate politica; controale = macro
m1 <- lm(y_return ~ pol_stab + gdp_growth + inflation + gdp_pc, data = a1)
print(summary(m1))
lmtest::coeftest(m1, vcov = sandwich::vcovHC(m1, type = "HC1"))  # HC1 mereu raportat alaturi de OLS

# Interpretare economica m1 (ceteris paribus):
# - pol_stab: -4,316 -> +1 punct WGI de stabilitate politica se asociaza cu -4,32 pp
#   randament, CONTRAR semnului asteptat pozitiv! Dar p OLS = 0,247, p HC1 = 0,442
#   (SE HC1 = 5,57 -> IC 95% HC1 larg [-15,43; +6,80] pp) -> efect estimat cu
#   precizie foarte mica, NU putem distinge de 0; "nesemnificativ" NU inseamna "efect zero dovedit".
# - gdp_growth: +0,898 pp per +1 pp crestere PIB (p OLS = 0,410 / p HC1 = 0,355) - semnul
#   teoretic pozitiv e respectat, dar estimarea e imprecisa.
# - inflation: +0,0879 pp per +1 pp inflatie (p OLS = 0,348 / p HC1 = 0,0329; IC 95% HC1
#   [0,0073; 0,1684]) - aparent semnificativ doar sub HC1, dar vom vedea ca dispare
#   complet la eliminarea unui singur outlier (Argentina, inflatie 219,9% in 2024)!
# - gdp_pc: -4,55e-5 pp per 1 USD (p OLS = 0,630 / p HC1 = 0,538) - practic zero.
# - R2 = 7,77%, R2 ajustat = 2,85%, F(4,75) = 1,580 (p OLS = 0,1885): modelul in ansamblu
#   NU depaseste semnificativ la 5% ipoteza ca toate pantele sunt zero.

# log pe PIB/locuitor: o crestere relativa conteaza, nu una absoluta de 1 USD
m2 <- lm(y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc, data = a1)
print(summary(m2))
lmtest::coeftest(m2, vcov = sandwich::vcovHC(m2, type = "HC1"))

# Interpretare m2 (log_gdp_pc): coef -3,18 -> o crestere a PIB/loc cu 1% (log diff = 0,01)
# se asociaza cu -3,18 * 0,01 = -0,0318 pp in randament (semielasticitate), p HC1 = 0,217.
# pol_stab in m2: -1,90 pp per +1 punct WGI (SE OLS 4,28, p OLS = 0,658; SE HC1 5,27,
# p HC1 = 0,720; IC 95% HC1 [-12,40; +8,60] include 0 cu multa rezerva).
# Efecte standardizate (+1 SD in X -> efect in pp de randament, pe esantionul complet):
sd_x <- sapply(a1[c("pol_stab", "gdp_growth", "inflation", "log_gdp_pc")], sd)
efect_1sd <- coef(m2)[names(sd_x)] * sd_x
beta_std  <- efect_1sd / sd(a1$y_return)   # beta standardizat: cati SD din Y vine de la +1 SD din X
print(round(cbind(efect_pp_la_1SD_x = efect_1sd, beta_standardizat = beta_std), 4))
# -> pol_stab: -1,44 pp (beta_std = -0,071 SD din Y); inflation: +2,10 pp, dar SD-ul
#    inflatiei e 25,73 pp (umflat de Argentina!), deci efectul tipic e mult mai mic.

print(AIC(m1, m2))   # m1: 713,55 vs m2: 712,40 -> AIC mai mic pentru m2 (cu 1,15 puncte)
# Concluzie 3.a: m2 este specificatia principala (cea mai buna intre m1 si m2 dupa AIC
# si R2 ajustat 4,24% vs 2,85%), folosita la diagnosticul principal si la scenariul 4.b.
# ATENTIE: chiar m2 are AIC doar putin mai mic (diferenta 1,15 < 2, pragul uzual de
# distinctie practica in AIC) -> m1 si m2 sunt ambele slabe explicativ.


# 3.b Validarea modelului: ipoteze clasice in ordinea Seminarului 7
# Ordinea ceruta de profesoara: FORMA FUNCTIONALA -> OUTLIERI/INFLUENTA (Cook) ->
# MULTICOLINIARITATE (VIF) -> HOMOSCEDASTICITATE (BP/White + HC1) -> NORMALITATE.
# NU facem Durbin-Watson / Breusch-Godfrey pe cross-section (Seminar 7, l. 307).

# --- (1) Forma functionala: Ramsey RESET (H0: forma liniara in parametri e corecta,
#         fara termeni omititi necaptati de puteri ale valorilor prezise) ---
reset_m1 <- lmtest::resettest(m1)   # power = 2:3, type = "fitted" (default lmtest)
reset_m2 <- lmtest::resettest(m2)
print(reset_m1)   # RESET = 0,180 (df1=2, df2=73), p = 0,836 -> NU respingem forma liniara
print(reset_m2)   # RESET = 0,144 (df1=2, df2=73), p = 0,866 -> NU respingem forma liniara

# --- (2) Outlieri si influenta: distanta Cook pe m2, pragul empiric 4/n ---
# Seminar 7: Cook NU se elimina automat! Il folosim pentru diagnostic si testam
# apoi sensibilitatea rezultatelor (robustete), nu stergem tarile "ca sa iasa p < 0,05".
cook_m2   <- cooks.distance(m2)
prag_cook <- 4 / nobs(m2)                 # 4/80 = 0,05
tari_cook <- sort(a1$country_iso3[cook_m2 > prag_cook])
cat("Prag Cook 4/n =", round(prag_cook, 4), "->", sum(cook_m2 > prag_cook), "tari:", paste(tari_cook, collapse = ", "), "\n")
print(round(sort(cook_m2[cook_m2 > prag_cook], decreasing = TRUE), 4))
# Cele 9 tari peste 4/n: ARG, BGD, ISR, KEN, LBN, LKA, NGA, PAK, ZMB ( razboaie /
# crize monetare / inflatie extrema in 2024 -> variatii idiosincratice uriase).

# Grafic al distantelor Cook cu pragul 4/n marcat explicit (etichete pentru cele 9 tari)
df_cook <- data.frame(tara = a1$country_iso3, cook = cook_m2,
                      peste_prag = cook_m2 > prag_cook)
p_cook <- ggplot(df_cook, aes(x = reorder(tara, -cook), y = cook, fill = peste_prag)) +
  geom_col(show.legend = FALSE) +
  geom_hline(yintercept = prag_cook, linetype = "dashed", color = "red") +
  scale_fill_manual(values = c("grey70", "firebrick")) +
  labs(title = "Distanta Cook in modelul m2 (linia rosie: pragul 4/n = 0,05)",
       x = "Tara (ordonate descrescator dupa influenta)", y = "Distanta Cook") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, size = 6.5))
ggsave(file.path(cale_out, "a1_cook_m2.png"), plot = p_cook, width = 10, height = 4.5, dpi = 150)

# Test de sensibilitate: m2 fara cele 9 tari cu Cook > 4/n (NU il promovam ca model
# principal, il folosim doar ca proba de robustete - ca si m1b si m2b fara Argentina).
m2_fara_cook <- lm(y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc,
                   data = filter(a1, !(country_iso3 %in% tari_cook)))
print(lmtest::coeftest(m2_fara_cook, vcov = sandwich::vcovHC(m2_fara_cook, type = "HC1")))
# Rezultat socant pentru "semnal": fara cele 9 tari cu influenta mare, pol_stab trece
# de la -1,90 la +3,43 (isi SCHIMBA SEMNUL!, p HC1 = 0,407), gdp_growth devine
# semnificativ la 5% (1,68, p HC1 = 0,041), inflatia pica la p = 0,77, iar R2 ajustat
# SCADE de la 4,24% la 1,60% (F p = 0,285). Concluzie: nici "curatand" outlierii nu
# apare semnalul politic - semnul lui depinde de ce tari includem.

# Diagnostic grafic clasic pe 4 panouri pentru m1 (nerafinat, identic cu cel initial)
png(file.path(cale_out, "a1_residuals_m1.png"), width = 1200, height = 1000, res = 150)
par(mfrow = c(2, 2))
plot(m1)
par(mfrow = c(1, 1))
dev.off()

# --- (3) Multicoliniaritate: VIF (Variance Inflation Factor) ---
# VIF_j = 1 / (1 - R_j^2), unde R_j^2 e R2 din regresia lui X_j pe ceilalti regresori.
# Praguri uzuale: VIF > 10 problema serioasa, VIF > 5 precautie.
vif_m1 <- car::vif(m1)
vif_m2 <- car::vif(m2)
print(vif_m1)   # toate < 1,54 (max pol_stab = 1,540) -> zero probleme de coliniaritate
print(vif_m2)   # toate < 2,20 (max log_gdp_pc = 2,197) -> coliniaritate redusa

# --- (4) Homoscedasticitate: Breusch-Pagan si White (H0: Var(eps|X) = constanta) ---
bp_m1 <- lmtest::bptest(m1)
bp_m2 <- lmtest::bptest(m2)
white_m2 <- test_white(m2)
white_m1 <- test_white(m1)
print(bp_m1)      # BP = 21,95 (df = 4), p = 0,000205 -> respingem homoscedasticitatea
print(bp_m2)      # BP = 24,97 (df = 4), p = 5,09e-5  -> respingem homoscedasticitatea
cat("Test White m2: stat =", round(white_m2["statistic"], 4),
    "df =", white_m2["df"], "p =", signif(white_m2["p_value"], 4), "\n")
# White m2: stat = 40,98, df = 14, p = 0,000179 -> confirma puternic heteroscedasticitatea
# (chiar sub forma functionala neliniara si interactiuni intre regresori).
# De ce heteroscedasticitatea e plauzibila economic aici? Tarile emergente mici au
# volatilitate bursiera mult mai mare decat tarile dezvoltate mari, iar dispersia nu
# depinde doar liniar de X.

# Corectia standard pentru heteroscedasticitate in cross-section: erori standard
# robuste de tip sandwich (Huber-White), varianta HC1 (corectata cu n/(n-k)).
# vcovHC NU schimba coeficientii OLS (care raman consistenti la erori necorelate cu X),
# ci schimba DOAR matricea de covarianta -> SE, statistica t, p-value si intervalele de incredere.
ct_m1_hc1 <- lmtest::coeftest(m1, vcov = sandwich::vcovHC(m1, type = "HC1"))
ct_m2_hc1 <- lmtest::coeftest(m2, vcov = sandwich::vcovHC(m2, type = "HC1"))
print(ct_m1_hc1)
print(ct_m2_hc1)

# Testul F clasic al modelului presupune homoscedasticitate -> il insotim cu testul
# Wald global robust HC1 pe toate pantele simultan (car::linearHypothesis cu vcovHC).
wald_m1_hc1 <- car::linearHypothesis(m1, names(coef(m1))[-1],
                                     vcov. = sandwich::vcovHC(m1, type = "HC1"), test = "F")
wald_m2_hc1 <- car::linearHypothesis(m2, names(coef(m2))[-1],
                                     vcov. = sandwich::vcovHC(m2, type = "HC1"), test = "F")
print(wald_m1_hc1)  # F(4,75) = 2,476, p = 0,0513 (clasic p = 0,1885!)
print(wald_m2_hc1)  # F(4,75) = 2,134, p = 0,0848 (clasic p = 0,1238!)
# Sub HC1 modelul in ansamblu trece de pragul de 10% (p = 0,085), dar NU de 5%.
# Inflatia in m2 are p OLS = 0,380, dar p HC1 = 0,0476 (IC 95% HC1 [0,0009; 0,1624]) -
# tocmai de aceea nu ne oprim la p HC1: verificam robustetea fata de outlieri mai jos!

# --- (5) Normalitatea reziduurilor (H0: reziduurile provin din distributie normala) ---
# De ce conteaza? La N mic, normalitatea reziduurilor justifica exactitatea testelor t/F;
# la N = 80, Teorema Limita Centrala ofera aproximare rezonabila pentru distributia
# estimatorilor OLS, DAR cozile groase maresc incertitudinea predictiilor individuale
# si fac intervalele clasice de predictie prea optimiste.
shapiro_m1 <- shapiro.test(residuals(m1))
shapiro_m2 <- shapiro.test(residuals(m2))
jb_m1      <- jarque_bera(residuals(m1))
jb_m2      <- jarque_bera(residuals(m2))
print(shapiro_m1)   # W = 0,9459, p = 0,00203
print(shapiro_m2)   # W = 0,9509, p = 0,00387
print(jb_m1)        # JB = 10,78, p = 0,00457 (coerent cu README: p = 0,005)
print(jb_m2)        # JB = 8,79, p = 0,01232
# Concluzie: respingem normalitatea reziduurilor in ambele modele -> cozi groase /
# asimetrie (posibil asimetrie negativa de crash in unele tari, pozitiva in altele).
# Precizare teoretica: nenormalitatea reziduurilor NU invalideaza consistenta OLS,
# dar ne face sa tratam intervalele de predictie individuale cu precautie si sustine
# ipoteza ca randamentele NU sunt gaussiene simple (coada conteaza - cf. Ma et al., 2024).

# Tabel comparativ de diagnostice pe m1, m2, m3 (m3 este estimat mai jos la 4.a; aici
# construim pentru m1 si m2, iar tabelul complet pe m1/m2/m3 se exporta la 4.b)
diag_rand <- function(mod, nume) {
  s <- summary(mod)
  bp <- lmtest::bptest(mod)
  wh <- test_white(mod)
  rs <- lmtest::resettest(mod)
  vi <- car::vif(mod)
  sh <- shapiro.test(residuals(mod))
  jb <- jarque_bera(residuals(mod))
  wald <- car::linearHypothesis(mod, names(coef(mod))[-1],
                                vcov. = sandwich::vcovHC(mod, type = "HC1"), test = "F")
  data.frame(
    model = nume, N = nobs(mod),
    R2 = s$r.squared, R2_ajustat = s$adj.r.squared, AIC = AIC(mod),
    F_OLS = s$fstatistic[1], p_F_OLS = pf(s$fstatistic[1], s$fstatistic[2], s$fstatistic[3], lower.tail = FALSE),
    F_Wald_HC1 = as.numeric(wald[2, "F"]), p_Wald_HC1 = as.numeric(wald[2, "Pr(>F)"]),
    RESET_stat = as.numeric(rs$statistic), RESET_p = rs$p.value,
    BP_stat = as.numeric(bp$statistic), BP_df = as.numeric(bp$parameter), BP_p = bp$p.value,
    White_stat = unname(wh["statistic"]), White_df = unname(wh["df"]), White_p = unname(wh["p_value"]),
    VIF_max = max(vi),
    Shapiro_W = unname(sh$statistic), Shapiro_p = sh$p.value,
    JB_stat = unname(jb["JB"]), JB_p = unname(jb["p_value"]),
    row.names = NULL
  )
}
diagnostice_12 <- rbind(diag_rand(m1, "m1"), diag_rand(m2, "m2"))

# Tabelul sinteza cerut de Seminarul 7: "ipoteza - test - statistica - p - decizie - masura luata"
# (pe modelul principal m2, plus referinte la m1 unde sunt relevante; fara autocorelare!)
tara_cook_txt <- paste(tari_cook, collapse = ", ")
ipoteze_sinteza <- data.frame(
  ordine = c(1, 2, 3, 4, 5, 6, 7, 8, 9),
  ipoteza = c(
    "Forma functionala liniara (absenta erorii de specificare)",
    "Absent outlierilor cu influenta excesiva",
    "Multicoliniaritate redusa",
    "Homoscedasticitate (varianta erorilor constanta)",
    "Homoscedasticitate (forma generala)",
    "Normalitatea reziduurilor",
    "Normalitatea reziduurilor (asimetrie + cozi)",
    "Normalitatea reziduurilor pe m1 (referinta EDA)",
    "Absent autocorelarii erorilor"
  ),
  test = c(
    "Ramsey RESET (m2, puteri 2 si 3 ale lui fitted)",
    "Distanta Cook maxima pe m2 (prag per tara 4/n = 0,05)",
    "Factorul de inflare a variantei VIF pe m2",
    "Breusch-Pagan pe m2 (BP = 24,97; pe m1 p = 0,0002)",
    "Test White generalizat pe m2 (regresori + patrate + produse)",
    "Shapiro-Wilk pe reziduurile m2",
    "Jarque-Bera (manual) pe reziduurile m2",
    "Shapiro-Wilk si Jarque-Bera pe reziduurile m1",
    "Durbin-Watson / Breusch-Godfrey: NETESTAT"
  ),
  statistica = c(
    as.numeric(reset_m2$statistic), max(cook_m2), max(vif_m2),
    as.numeric(bp_m2$statistic), unname(white_m2["statistic"]),
    unname(shapiro_m2$statistic), unname(jb_m2["JB"]), unname(shapiro_m1$statistic), NA_real_
  ),
  p_value = c(
    reset_m2$p.value, NA_real_, NA_real_, bp_m2$p.value, unname(white_m2["p_value"]),
    shapiro_m2$p.value, unname(jb_m2["p_value"]), shapiro_m1$p.value, NA_real_
  ),
  decizie = c(
    "Nu respingem H0 (p = 0,866): forma liniara e acceptata la 5% si 10%",
    paste0("9 tari peste 4/n: ", tara_cook_txt),
    "Nu respingem (VIF max 2,20 < 5): fara coliniaritate problematica",
    "RESPINGEM H0 (p = 5,09e-5): heteroscedasticitate",
    "RESPINGEM H0 (p = 1,79e-4): heteroscedasticitate confirmata",
    "RESPINGEM H0 (p = 0,0039): reziduuri nenormale",
    "RESPINGEM H0 (p = 0,0123): cozi mai groase decat Gauss",
    "RESPINGEM H0 si pe m1 (Shapiro p = 0,0020; JB p = 0,0046)",
    "Nu se aplica pe date transversale (fara ordine temporala intre tari)"
  ),
  masura_luata = c(
    "Pastrarea specificatiei liniare m2; termenul patratic testat separat la 4.a (nesemnificativ, AIC mai mare)",
    "NU eliminam automat tarile; raportam teste de sensibilitate (m2 fara ARG si fara cele 9 tari Cook) si concluzia de fragilitate",
    "Nu e nevoie de corectie pe m1/m2; la m3 si interactiuni aplicam CENTRAREA (sect. 4)",
    "Raportam mereu erori standard robuste HC1 (vcovHC) si test Wald F global HC1; nu schimbam coeficientii OLS",
    "Confirmare suplimentara pentru folosirea exclusiva a inferentei cu SE HC1",
    "Folosim SE robuste HC1; interpretam cu prudenta intervalele de predictie; TLC ajuta la N = 80, dar cozile raman",
    "Renuntam la MAPE si la ipoteza de Gauss pentru randamente; nu afirmam ca piata e 'normala'",
    "Diagnosticul 'Gauss' este infirmat empiric in acest esantion",
    "La cross-section endogeneitatea spatiala/contagiunea ar necesita modele spatiale sau FE de timp in serii/panel (directie viitoare)"
  )
)
print(ipoteze_sinteza[, c("ordine", "test", "statistica", "p_value")])
write.csv(ipoteze_sinteza, file.path(cale_out, "a1_ipoteze_sinteza.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")


# 3.c Evaluarea capacitatii predictive in afara esantionului (pe setul test din 2.d)
# Antrenam OLS pe train si prezicem pe test (tari pe care modelul NU le-a vazut).
# ATENTIE la distinctie: m_ols este estimat STRICT pe train (pentru evaluare onesta
# out-of-sample), pe cand m2 din 3.a/4.b e estimat pe toate cele 80 tari (pentru
# inferenta si scenariul de prognoza pe modelul ales - vezi explicatia de la 4.b).
form <- y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc
m_ols <- lm(form, data = train)
print(summary(m_ols))
pred_ols <- predict(m_ols, newdata = test)

# Benchmark-ul naiv (Seminar 7): un model predictiv are sens doar daca bate predictia
# banala = media lui y calculata pe TRAIN (fara nicio variabila explicativa), si daca
# RMSE e mai mic decat deviatia standard a lui y.
pred_naiv_test <- rep(mean(train$y_return), nrow(test))
rmse_naiv_test <- rmse(test$y_return, pred_naiv_test)
rmse_ols_test  <- rmse(test$y_return, pred_ols)
mae_ols        <- mae(test$y_return, pred_ols)

c(RMSE_OLS_test = rmse_ols_test, MAE_OLS_test = mae_ols,
  RMSE_naiv_test = rmse_naiv_test, sd_y_test = sd(test$y_return),
  sd_y_total = sd(a1$y_return),
  R2_OOS_vs_media_test = 1 - sum((test$y_return - pred_ols)^2) / sum((test$y_return - mean(test$y_return))^2),
  R2_OOS_vs_naiv = 1 - sum((test$y_return - pred_ols)^2) / sum((test$y_return - pred_naiv_test)^2),
  adj_R2_in_sample_m_ols_train = summary(m_ols)$adj.r.squared)

# MAPE (Mean Absolute Percentage Error) - DE CE NU ESTE METRICA VALIDA AICI (Seminar 7):
# MAPE imparte eroarea la |y_real|. Cand Y poate lua valori negative sau apropiate de 0
# (in test avem randamente negative si minimul |y_test| = 0,645%), impartirea la numere
# apropiate de zero face MAPE sa exploada (aici ~101,6% desi eroarea medie absoluta e
# 13,23 pp!). PDF-ul oficial cere "RMSE, MAE, MAPE SAU R2 ajustat" (disjunctiv!).
# De aceea MAPE este calculat mai jos DOAR ca ilustrare numerica a invaliditatii sale,
# iar evaluarea si selectia folosesc RMSE, MAE si R2 out-of-sample.
mape_ols_invalid <- mean(abs((test$y_return - pred_ols) / test$y_return)) * 100
cat("MAPE OLS pe test =", round(mape_ols_invalid, 2), "% (INVALID ca metrica: Y trece prin 0;",
    sum(abs(test$y_return) < 5), "din", nrow(test), "tari din test au |y| < 5 pp)\n")

## 4. EXTINDEREA MODELULUI SI SCENARII DE PROGNOZA -----------------------------

# 4.a Forma functionala alternativa, variabile dummy si termeni de interactiune
# (log-log pe Y nu e posibil direct: y_return are valori negative, iar log(y) ar fi
#  nedefinit pentru tarile cu randament < 0 - testam neliniaritatea pe X prin log si
#  termen patratic, conform PDF: "log-log, polinomial").

# --- Specificatia polinomiala m3 (ne-centrata, pastrata identic pentru comparatie) ---
m3 <- lm(y_return ~ pol_stab + gdp_growth + inflation +
           log_gdp_pc + I(log_gdp_pc^2), data = a1)
print(summary(m3))
print(AIC(m2, m3))        # m3 AIC = 713,00 > 712,40 (m2): forma mai complexa NU e preferata
print(anova(m2, m3))      # test F pe modele imbricate pentru termenul patratic: F = 1,304, p = 0,2571
ct_m3_hc1 <- lmtest::coeftest(m3, vcov = sandwich::vcovHC(m3, type = "HC1"))
print(ct_m3_hc1)          # p HC1 pentru patrat = 0,4465 (si mai mare decat p OLS = 0,257!)

# Test Wald robust HC1 specific pe termenul patratic (nu ne bazam pe F-ul clasic
# pe modele imbricate, deoarece am dovedit heteroscedasticitate la 3.b!):
lh_sq_hc1 <- car::linearHypothesis(m3, "I(log_gdp_pc^2) = 0",
                                   vcov. = sandwich::vcovHC(m3, type = "HC1"), test = "F")
print(lh_sq_hc1)          # F(1,74) = 0,5857, p HC1 = 0,4465 -> termenul patratic e nesemnificativ

# RESET si pe m3 / sub-esantioane: la m3 RESET include puterile 2 si 3 ale valorilor
# prezise (nu doar log_gdp_pc^2) -> p = 0,0708 (ar respinge doar la pragul de 10%, nu la 5%).
reset_m3 <- lmtest::resettest(m3)
print(reset_m3)

# VIF structural pe m3 NE-CENTRAT vs CENTRAT (Seminar 8):
# In m3, VIF pe termeni pentru log_gdp_pc si patratul lui sar la 262,9 si 254,7!
# De ce NU se vede asta in VIF "type = predictor"? Pentru ca GVIF grupeaza x si x^2
# intr-un singur bloc predictor (Df = 2) si testeaza coliniaritatea blocului cu
# CEILALTI regresori (GVIF^(1/2Df) = 1,23), NU coliniaritatea dintre x si x^2!
# Coliniaritatea dintre x si x^2 e STRUCTURALA (x variaza in jurul mediei ~10,07, nu
# in jurul lui 0 -> x si x^2 sunt aproape liniar dependente pe intervalul [8,5; 11,4]),
# iar ea face ca SE-urile lui beta4 si beta5 sa fie imense (estimari individuale instabile).
vif_m3_terms <- car::vif(m3)                            # vector numeric VIF pe termeni
vif_m3_pred  <- car::vif(m3, type = "predictor")        # GVIF pe blocuri de predictori
print(vif_m3_terms)
print(vif_m3_pred)

# CENTRAREA variabilei inainte de ridicare la patrat (Seminar 8):
# log_gdp_pc_c = log_gdp_pc - mean(log_gdp_pc). Centrarea este o reparametrizare
# liniara a aceleiasi specificatii -> schimba DOAR interpretarea interceptului si a
# termenului liniar (acum evaluat la MEDIA lui log_gdp_pc), dar NU schimba R2, AIC,
# coeficientul patratic sau valorile prezise (verificam numeric mai jos).
a1$log_gdp_pc_c <- a1$log_gdp_pc - mean(a1$log_gdp_pc)
m3_c <- lm(y_return ~ pol_stab + gdp_growth + inflation +
             log_gdp_pc_c + I(log_gdp_pc_c^2), data = a1)
cat("Verificare invariere la centrare (m3 vs m3_c):\n")
cat("  max diferenta fitted =", max(abs(fitted(m3) - fitted(m3_c))),
    " | diferenta R2 =", abs(summary(m3)$r.squared - summary(m3_c)$r.squared),
    " | diferenta AIC =", abs(AIC(m3) - AIC(m3_c)), "\n")
vif_m3c_terms <- car::vif(m3_c)
print(vif_m3c_terms)   # VIF scad de la 262,9 / 254,7 la 2,254 / 1,266 (toate < 2,26)!
print(lmtest::coeftest(m3_c, vcov = sandwich::vcovHC(m3_c, type = "HC1")))

# Efectul marginal in modelul patratic (Seminar 8): dY/d(log_gdp_pc) = b4 + 2*b5*x.
# NU interpretam b4 = -37,53 izolat: el e panta numai in punctul log_gdp_pc = 0
# (PIB/loc = 1 USD - inexistent in date!). Calculam efectul marginal la Q1, medie,
# mediana si Q3, cu SE robuste HC1 prin metoda delta (sqrt(L' * V_HC1 * L)), plus
# punctul de intoarcere x* = -b4 / (2*b5) unde curba isi schimba panta (efect = 0).
efecte_pol_list <- lapply(list(
  Q1 = unname(quantile(a1$log_gdp_pc, 0.25)),
  Media = mean(a1$log_gdp_pc),
  Mediana = median(a1$log_gdp_pc),
  Q3 = unname(quantile(a1$log_gdp_pc, 0.75))
), function(val) {
  L <- c("log_gdp_pc" = 1, "I(log_gdp_pc^2)" = 2 * val)
  c(x_log = val, pib_usd = exp(val), efect_liniar(m3, L))
})
df_em_pol <- data.frame(
  model = "m3",
  variabila_x = "log_gdp_pc",
  conditie = c("Q1 (25%)", "Media", "Mediana (50%)", "Q3 (75%)"),
  x_valoare = sapply(efecte_pol_list, function(z) z["x_log"]),
  pib_pc_usd = sapply(efecte_pol_list, function(z) z["pib_usd"]),
  estimare = sapply(efecte_pol_list, function(z) z["estimate"]),
  se_HC1 = sapply(efecte_pol_list, function(z) z["se"]),
  p_HC1 = sapply(efecte_pol_list, function(z) z["p_value"]),
  ci_low_HC1 = sapply(efecte_pol_list, function(z) z["ci_low"]),
  ci_high_HC1 = sapply(efecte_pol_list, function(z) z["ci_high"]),
  detalii = "Efect marginal dY/d(log_gdp_pc) in pp de randament, la celelalte X constante",
  row.names = NULL
)
print(df_em_pol[, c("conditie", "pib_pc_usd", "estimare", "p_HC1", "ci_low_HC1", "ci_high_HC1")])

tp_log <- unname(-coef(m3)["log_gdp_pc"] / (2 * coef(m3)["I(log_gdp_pc^2)"]))
tp_usd <- exp(tp_log)
pondere_sub_tp <- mean(a1$log_gdp_pc < tp_log)
cat(sprintf("Punct de intoarcere m3: log_gdp_pc = %.4f -> PIB/loc = %.0f USD; %.0f%% din tari sunt SUB punctul de intoarcere.\n",
            tp_log, tp_usd, 100 * pondere_sub_tp))
# Rezultat: punctul de intoarcere e la ~37.410 USD/loc (10,53 in log), iar 70% dintre
# tari se afla pe segmentul descrescator al parabolei - DAR panta in toate punctele
# evaluate (Q1, media, mediana, Q3) e nesemnificativa statistic (p HC1 intre 0,22 si 0,85).
# Deci "punctul de intoarcere" e doar un artefact al estimarii nesigure a unei curbe
# aplatizate, nu un prag economic real estimat precis. AIC si F/Wald confirma: m2 ramane optimul.

# Grafic al curbei estimate (celelalte regresori tinuti la medianele lor) cu IC 95%
grid_log <- seq(min(a1$log_gdp_pc), max(a1$log_gdp_pc), length.out = 120)
newd_m3 <- data.frame(
  log_gdp_pc = grid_log,
  pol_stab = median(a1$pol_stab),
  gdp_growth = median(a1$gdp_growth),
  inflation = median(a1$inflation)
)
pr_grid <- predict(m3, newdata = newd_m3, interval = "confidence")
df_grid <- data.frame(log_gdp_pc = grid_log, fit = pr_grid[, "fit"],
                      lwr = pr_grid[, "lwr"], upr = pr_grid[, "upr"])
p_m3 <- ggplot(df_grid, aes(x = log_gdp_pc, y = fit)) +
  geom_ribbon(aes(ymin = lwr, ymax = upr), fill = "steelblue", alpha = 0.2) +
  geom_line(color = "steelblue", linewidth = 1) +
  geom_point(data = data.frame(log_gdp_pc = a1$log_gdp_pc, fit = a1$y_return),
             aes(x = log_gdp_pc, y = fit), inherit.aes = FALSE, alpha = 0.5) +
  geom_vline(xintercept = tp_log, linetype = "dashed", color = "darkred") +
  labs(title = "Forma polinomiala m3: curb estimata cu IC 95% (X rest la mediana)",
       subtitle = "Puncte gri = datele observate; linia rosie punctata = punctul de intoarcere estimat",
       x = "log(PIB pe locuitor, USD)", y = "Randament prezis (%)") +
  theme(plot.subtitle = element_text(size = 8.5))
ggsave(file.path(cale_out, "a1_neliniaritate_m3.png"), plot = p_m3, width = 7, height = 4.5, dpi = 150)


# --- Sub-esantionul ESI si modelul de baza pe acest sub-esantion (pentru m_inter) ---
# Nota: m_esi si m_epu (proxy alternativi ESI si EPU) sunt estimati la 4.b (robustete
# la proxy). Aici lucram pe a1_esi pentru interactiunea incredere x stabilitate politica.
a1_esi <- a1 %>% filter(!is.na(esi))
cat("Sub-esantion ESI: n =", nrow(a1_esi), "tari (25 UE + Turcia); corelatie ESI-y =",
    round(cor(a1_esi$esi, a1_esi$y_return), 4), "\n")

# Interactiune: efectul ESI depinde de stabilitatea politica? (tari cu ESI: 25 UE + TUR)
m_inter <- lm(y_return ~ esi * pol_stab + gdp_growth + inflation + log_gdp_pc,
              data = a1_esi)
print(summary(m_inter))
ct_inter_hc1 <- lmtest::coeftest(m_inter, vcov = sandwich::vcovHC(m_inter, type = "HC1"))
print(ct_inter_hc1)

# CAPCANA CLASICA LA INTERACTIUNI (Seminar 8): niciun coeficient principal dintr-o
# interactiune necentrata nu este "efectul mediu" al variabilei respective:
# - coef `esi` = -1,2531 este efectul ESI numai cand pol_stab = 0 (in sub-esantionul
#   ESI pol_stab variaza intre -0,89 si 1,09, cu Q1 = 0,27 -> 0 e sub primul quartil);
# - coef `pol_stab` = -228,25 este efectul lui pol_stab numai cand esi = 0, iar ESI
#   observat variaza doar intre 86,3 si 107,3 (esi = 0 e EXTREM de departe de date!)!
# Interpretarea -228,25 ca "efect al stabilitatii politice" ar fi o eroare grava de
# extrapolare a valorii la origine. Efectul real pentru nivelurile observate este combinatia
# liniara b_esi + b_int*s (pentru ESI) sau b_pol + b_int*e (pentru pol_stab).
print(m_inter$coefficients[c("esi", "pol_stab", "esi:pol_stab")])

# VIF pe m_inter ne-centrat: doua perspective diferite (explicam diferenta la oral!):
# (i) type = "terms" (default): VIF al fiecarei COLOANE din matricea design -> esi,
#     pol_stab si esi:pol_stab au VIF uri mari (~7 si ~820 / ~792) pentru ca pol_stab
#     si produsul esi*pol_stab sunt puternic corelate (media lui esi e ~98, departe de 0).
#     suppressMessages ascunde doar mesajul informativ al functiei car::vif pe termeni.
vif_inter_terms <- suppressMessages(car::vif(m_inter, type = "terms"))
# (ii) type = "predictor": GVIF pe blocul comun {esi, pol_stab, esi:pol_stab} (Df = 3),
#      care rezulta IDENTIC inainte si dupa centrare (reparametrizare liniara a blocului):
#      GVIF^(1/(2*Df)) = 1,339 -> blocul de incredere/stabilitate in ansamblu NU e
#      coliniar cu controalele; problema VIF mare pe termeni e coliniaritatea INTERNA
#      dintre componentele x, z si x*z (se rezolva prin centrare, nu prin stergere).
vif_inter_pred  <- car::vif(m_inter, type = "predictor")
print(vif_inter_terms)
print(vif_inter_pred)

# CENTRAREA termenilor din interactiune (pe media sub-esantionului a1_esi):
a1_esi_c <- a1_esi %>% mutate(esi_c = esi - mean(esi), pol_stab_c = pol_stab - mean(pol_stab))
m_inter_c <- lm(y_return ~ esi_c * pol_stab_c + gdp_growth + inflation + log_gdp_pc,
                data = a1_esi_c)
cat("m_inter vs m_inter_c: diferenta R2 =",
    abs(summary(m_inter)$r.squared - summary(m_inter_c)$r.squared),
    " | diferenta coef interactiune =",
    abs(coef(m_inter)["esi:pol_stab"] - coef(m_inter_c)["esi_c:pol_stab_c"]), "\n")
vif_inter_c_terms <- suppressMessages(car::vif(m_inter_c, type = "terms"))
print(vif_inter_c_terms)   # VIF pe termeni scad la: esi_c 2,488; pol_stab_c 2,122; interactiune 1,521!
print(lmtest::coeftest(m_inter_c, vcov = sandwich::vcovHC(m_inter_c, type = "HC1")))
# In m_inter_c (centrat), coeficientul lui esi_c (-0,087, p HC1 = 0,850) SE POATE
# interpreta direct ca efectul ESI la valoarea MEDIE a stabilitatii politice din
# sub-esantion (pol_stab = 0,515), iar coeficientul lui pol_stab_c (-6,324, p HC1 = 0,439)
# SE POATE interpreta ca efectul stabilitatii politice la valoarea MEDIE a ESI-ului (98,06)
# - in locul lui -228,25 neinteligibil de la esi = 0. Coeficientul interactiunii ramane +2,263
# (p OLS = 0,226, p HC1 = 0,156) -> nesemnificativ: nu gasim dovada ca efectul ESI
# se intareste semnificativ cand stabilitatea politica creste.

# Efectul marginal al lui ESI in m_inter: b_esi + b_int * s, la Q1 / media / mediana / Q3
# ale lui pol_stab din sub-esantionul ESI (SE HC1):
p_q <- c("Q1 (25%)" = unname(quantile(a1_esi$pol_stab, 0.25)),
         "Media" = mean(a1_esi$pol_stab),
         "Mediana (50%)" = median(a1_esi$pol_stab),
         "Q3 (75%)" = unname(quantile(a1_esi$pol_stab, 0.75)))
df_em_esi <- do.call(rbind, lapply(seq_along(p_q), function(j) {
  val <- unname(p_q[j])
  el <- efect_liniar(m_inter, c("esi" = 1, "esi:pol_stab" = val))
  data.frame(model = "m_inter", variabila_x = "esi", conditie = names(p_q)[j],
             x_valoare = val, pib_pc_usd = NA_real_, estimare = unname(el["estimate"]),
             se_HC1 = unname(el["se"]), p_HC1 = unname(el["p_value"]),
             ci_low_HC1 = unname(el["ci_low"]), ci_high_HC1 = unname(el["ci_high"]),
             detalii = sprintf("Efect marginal al ESI la pol_stab = %.3f; evalueaza b_esi + b_int*s", val),
             row.names = NULL)
}))
print(df_em_esi[, c("conditie", "x_valoare", "estimare", "p_HC1")])
# La Q1 efectul ESI e -0,65 (p = 0,32), la median pune +0,16 (p = 0,73), la Q3 +0,55 (p = 0,35):
# semnul se schimba de la negativ la pozitiv, dar NICIO valoare nu e semnificativ diferita de 0.

# Unim efectele marginale si punctul de intoarcere intr-un singur CSV ordonat
df_tp_row <- data.frame(
  model = "m3", variabila_x = "log_gdp_pc", conditie = "Punct de intoarcere (efect marginal = 0)",
  x_valoare = tp_log, pib_pc_usd = tp_usd, estimare = 0, se_HC1 = NA_real_, p_HC1 = NA_real_,
  ci_low_HC1 = NA_real_, ci_high_HC1 = NA_real_,
  detalii = sprintf("x* = -b4/(2*b5); %.0f%% din tari au log_gdp_pc sub acest punct", 100 * pondere_sub_tp),
  row.names = NULL
)
efecte_marginale <- rbind(df_em_pol, df_tp_row, df_em_esi)
write.csv(efecte_marginale, file.path(cale_out, "a1_efecte_marginale.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")


# --- Variabila dummy UE si teste de tip Chow / Wald pentru egalitatea grupurilor ---
# dummy_ue este creat in 2.c (26 tari UE in esantion, 54 non-UE).
print(table(a1$dummy_ue))
# Diferenta bruta a mediilor: UE vs non-UE
medie_ue     <- mean(a1$y_return[a1$dummy_ue == 1])
medie_non_ue <- mean(a1$y_return[a1$dummy_ue == 0])
cat(sprintf("Media bruta a randamentului: UE (n=%d) = %.3f%% vs non-UE (n=%d) = %.3f%% (diferenta bruta UE - non-UE = %.2f pp)\n",
            sum(a1$dummy_ue == 1), medie_ue, sum(a1$dummy_ue == 0), medie_non_ue, medie_ue - medie_non_ue))
# Brut, tarile UE din esantion au avut randamente MAI MICI (0,39% vs 8,58% non-UE), dar
# dupa controale diferenta devine -2,64 pp si complet nesemnificativa. Vom testa si
# daca PANTELE grupului UE difera de cele non-UE (nu doar interceptul).

# dummy in model: difera randamentul mediu UE vs non-UE (toate celelalte constante)?
m_ue <- lm(y_return ~ pol_stab + dummy_ue + gdp_growth + inflation + log_gdp_pc,
           data = a1)
print(summary(m_ue))
print(lmtest::coeftest(m_ue, vcov = sandwich::vcovHC(m_ue, type = "HC1")))
# dummy_ue = -2,643 (p OLS = 0,629, p HC1 = 0,493): diferenta de intercept la X constant nu e semnificativa.

# Testul lui Chow = test F pe TOATE restrictiile de egalitate a coeficientilor intre grupuri
# (nu doar testul t pe dummy-ul de intercept, care verifica o singura restrictie!).
# Specificatia nestrictionata completeaza modelul cu interactiuni ale lui dummy_ue cu fiecare X:
m_ue_full <- lm(y_return ~ (pol_stab + gdp_growth + inflation + log_gdp_pc) * dummy_ue, data = a1)

# (1) Chow clasic complet: 5 restrictii (interceptul + cele 4 pante egale intre UE si non-UE)
chow_full <- anova(m2, m_ue_full)       # m2 = model restrictionat (pante si intercept comune)
print(chow_full)
# Verificare manuala a formulei F_Chow = [(RSS_R - RSS_U)/q] / [RSS_U / df_U]:
rss_r <- sum(residuals(m2)^2)
rss_u <- sum(residuals(m_ue_full)^2)
q_rest <- 5
F_chow_manual <- ((rss_r - rss_u) / q_rest) / (rss_u / df.residual(m_ue_full))
cat("Verificare Chow manual: F =", round(F_chow_manual, 4), " (egal cu anova: F =",
    round(as.numeric(chow_full[2, "F"]), 4), ") \n")

# (2) Chow doar pe pante: 4 restrictii (intercept diferit permis in m_ue, dar pante comune)
chow_pante <- anova(m_ue, m_ue_full)
print(chow_pante)

# (3) Varianta ROBUSTA la heteroscedasticitate: test Wald F cu vcovHC(..., "HC1")
# (Chow-ul clasic presupune varianta erorilor identica in ambele grupuri; aici am respins-o!)
wald_ue_all <- car::linearHypothesis(m_ue_full, th_all <- grep("dummy_ue", names(coef(m_ue_full)), value = TRUE),
                                     vcov. = sandwich::vcovHC(m_ue_full, type = "HC1"), test = "F")
wald_ue_slope <- car::linearHypothesis(m_ue_full, th_slope <- grep(":", th_all, value = TRUE),
                                       vcov. = sandwich::vcovHC(m_ue_full, type = "HC1"), test = "F")
print(wald_ue_all)    # F(5,70) = 0,7198, p = 0,6108
print(wald_ue_slope)  # F(4,70) = 0,8433, p = 0,5025

teste_grupuri <- data.frame(
  test = c("Chow clasic complet (intercept + pante)", "Chow clasic doar pante",
           "Wald robust HC1 complet (intercept + pante)", "Wald robust HC1 doar pante"),
  restrictii = c("dummy_ue = 0 si cele 4 interactiuni = 0", "cele 4 interactiuni cu dummy_ue = 0",
                 "dummy_ue = 0 si cele 4 interactiuni = 0", "cele 4 interactiuni cu dummy_ue = 0"),
  df_num = c(as.numeric(chow_full[2, "Df"]), as.numeric(chow_pante[2, "Df"]),
             as.numeric(wald_ue_all[2, "Df"]), as.numeric(wald_ue_slope[2, "Df"])),
  df_den = c(df.residual(m_ue_full), df.residual(m_ue_full),
             as.numeric(wald_ue_all[2, "Res.Df"]), as.numeric(wald_ue_slope[2, "Res.Df"])),
  F_stat = c(as.numeric(chow_full[2, "F"]), as.numeric(chow_pante[2, "F"]),
             as.numeric(wald_ue_all[2, "F"]), as.numeric(wald_ue_slope[2, "F"])),
  p_value = c(as.numeric(chow_full[2, "Pr(>F)"]), as.numeric(chow_pante[2, "Pr(>F)"]),
              as.numeric(wald_ue_all[2, "Pr(>F)"]), as.numeric(wald_ue_slope[2, "Pr(>F)"])),
  medie_y_UE = medie_ue, medie_y_non_UE = medie_non_ue,
  decizie = "Nu respingem egalitatea structurii intre UE si non-UE la niciun prag uzual",
  row.names = NULL
)
print(teste_grupuri[, c("test", "df_num", "df_den", "F_stat", "p_value")])
write.csv(teste_grupuri, file.path(cale_out, "a1_teste_grupuri.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")


# 4.b Beneficiile transformarilor, robustetea si scenariul de prognoza pe modelul optim

# --- Beneficiile transformarilor (sinteza comparativa) ---
# (i) log(gdp_pc) in loc de gdp_pc: reduce coliniaritatea (VIF max m2 = 2,20 vs 1,54 la m1),
#     face panta semielastica (elasticitate la PIB/loc mic vs mare) si imbunatateste usor
#     AIC (712,40 vs 713,55) si R2 ajustat (4,24% vs 2,85%). Limita: diferenta AIC de 1,15 e mica.
# (ii) Termenul patratic nu aduce beneficiu: AIC creste la 713,00, F si Wald HC1 dau
#      p > 0,25, VIF structural explodeaza fara centrare (263) -> m2 simplu e preferabil.
# (iii) Centrarea NU schimba calitatea de ajustare (R2, fitted identice), dar reduce
#      VIF structural de la 263/255 la 2,25/1,27 la polinom si de la 820/792 la 2,49/2,12
#      la interactiune -> face coeficientii liniari si principalii direct interpretabili
#      la mediile variabilelor. E un beneficiu de INTERPRETARE si PRECIZIE A COEFICIENTILOR,
#      nu un model predictiv nou (beneficiu de precizie a coeficientilor, nu de R2).
# (iv) Dummy UE si interactiunea ESI x pol_stab NU aduc semnificatie econometrica:
#      Chow/Wald pe grupuri dau p intre 0,50 si 0,94; interactiunea are p HC1 = 0,156,
#      iar R2 ajustat al lui m_inter este NEGATIV (-2,75%) -> modelul cu 5 regresori pe
#      n = 26 tari e mai slab decat media bruta dupa corectia gradelor de libertate!

# --- Robustete la proxy: sub-esantioanele ESI si EPU ---
# Proxy 1 pentru incredere: Economic Sentiment Indicator (ESI, Eurostat)
m_esi <- lm(y_return ~ esi + pol_stab + gdp_growth + inflation + log_gdp_pc,
            data = a1_esi)
print(summary(m_esi))
lmtest::coeftest(m_esi, vcov = sandwich::vcovHC(m_esi, type = "HC1"))
cat("RESET pe m_esi: p =", lmtest::resettest(m_esi)$p.value, "\n")

# De ce ESI nu are putere aici? Trei motive cantitative verificabile in date:
# (a) n = 26 tari si 5 regresori -> doar 20 grade de libertate reziduale, R2 ajustat
#     = -5,67% (model mai prost decat media!), F clasic p = 0,608;
# (b) putere statistica scazuta si variatie restransa a stabilitatii politice in UE/TUR:
#     sd(pol_stab) in a1_esi este doar ~0,427 fata de ~0,756 in intreg esantionul (-44%)
#     -> intr-un club de tari relativ stabile e mai greu sa identifici efectul politic;
# (c) proxy-ul ESI masoara increderea consumatorilor si a managerilor in economie
#     (indice agregat Eurostat), NU direct sentimentul investitorilor de pe piata de
#     capital (in literatura, Baker-Wurgler / sentiment bursier difera de increderea consumatorilor).
cat("sd(pol_stab) in a1_esi vs a1 complet:", sd(a1_esi$pol_stab), "vs", sd(a1$pol_stab), "\n")
b_esi_hc1 <- lmtest::coeftest(m_esi, vcov = sandwich::vcovHC(m_esi, type = "HC1"))
cat(sprintf("ESI: coef = %.4f, p OLS = %.4f, p HC1 = %.4f; efect la +1 SD ESI = %+.3f pp randament\n",
            coef(m_esi)["esi"], summary(m_esi)$coefficients["esi", 4], b_esi_hc1["esi", 4],
            coef(m_esi)["esi"] * sd(a1_esi$esi)))

# Proxy 2 pentru incertitudine: Economic Policy Uncertainty (EPU, policyuncertainty.com)
a1_epu <- a1 %>% filter(!is.na(epu))
cat("Sub-esantion EPU: n =", nrow(a1_epu), "tari; corelatie EPU-y =",
    round(cor(a1_epu$epu, a1_epu$y_return), 4), "\n")

m_epu <- lm(y_return ~ epu + pol_stab + gdp_growth + inflation + log_gdp_pc,
            data = a1_epu)
print(summary(m_epu))
b_epu_hc1 <- lmtest::coeftest(m_epu, vcov = sandwich::vcovHC(m_epu, type = "HC1"))
print(b_epu_hc1)
# EPU in m_epu: coef +0,026 (semn OPUS fata de cel negativ asteptat!), p OLS = 0,503,
# p HC1 = 0,385. R2 brut = 30,7% pare mare, dar R2 ajustat = doar 4,0% si F p = 0,384
# (semn ca R2 mare vine de la 5 regresori pe n = 19 observatii!). La +1 SD EPU,
# randamentul prezis creste cu +3,93 pp, dar estimarea e extrem de imprecisa.

# --- Tabel de robustete cu multe specificatii impreuna (regula Seminarului 7: minim 3) ---
# Modelele de sensibilitate fara Argentina (un singur outlier extrem la inflatie):
# m1b fara ARG -> inflatia HC1 p = 0,758 (in m1 cu ARG era p = 0,033); pol_stab p HC1 verificat mai jos.
# m2b fara ARG -> inflatia HC1 p = 0,677 (in m2 cu ARG era p = 0,048), adica devine nesemnificativa!
m1b <- lm(y_return ~ pol_stab + gdp_growth + inflation + gdp_pc,
          data = filter(a1, country_iso3 != "ARG"))
m2b <- lm(y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc,
          data = filter(a1, country_iso3 != "ARG"))
print(lmtest::coeftest(m1b, vcov = sandwich::vcovHC(m1b, type = "HC1")))
print(lmtest::coeftest(m2b, vcov = sandwich::vcovHC(m2b, type = "HC1")))

# Sensibilitate la controlul omis din baza: somajul (15 tari cu NA -> sub-esantion de 65)
m2_unemp <- lm(y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc + unemployment,
               data = filter(a1, !is.na(unemployment)))
print(lmtest::coeftest(m2_unemp, vcov = sandwich::vcovHC(m2_unemp, type = "HC1")))
# Rezultat (n = 65): pol_stab iar isi schimba semnul - trece la +6,14 (p OLS = 0,162,
# p HC1 = 0,315, deci tot nesemnificativ!), unemployment = +0,43 (p HC1 = 0,194, NS),
# adj R2 = 1,20%. A patra specificatie in care semnul lui pol_stab variaza (-5,50 fara ARG
# in m1; -1,90 in m2; -3,05 fara ARG in m2; +3,43 fara Cook9; +6,14 cu somaj).

# Colectam TOATE specificatiile relevante intr-un singur tabel ordonat, cu coeficientii
# OLS, SE robuste HC1, p OLS si p HC1 side-by-side, N, R2, R2 ajustat si AIC:
lista_rob <- list(
  list(m1, "m1_baza_gdp_pc"),
  list(m2, "m2_baza_log_gdp_pc"),
  list(m1b, "m1_fara_ARG"),
  list(m2b, "m2_fara_ARG"),
  list(m2_unemp, "m2_plus_somaj_65tari"),
  list(m2_fara_cook, "m2_fara_Cook9"),
  list(m3, "m3_polinom_necentrat"),
  list(m3_c, "m3_c_polinom_centralizat"),
  list(m_ue, "m_ue_dummy_UE"),
  list(m_inter, "m_inter_ESIxpol_necentrat"),
  list(m_inter_c, "m_inter_c_centralizat")
)

rob_list_df <- lapply(lista_rob, function(el) {
  mod <- el[[1]]; nm <- el[[2]]
  tab_o <- summary(mod)$coefficients
  tab_h <- lmtest::coeftest(mod, vcov = sandwich::vcovHC(mod, type = "HC1"))
  data.frame(
    model = nm,
    N = nobs(mod),
    term = rownames(tab_o),
    estimate = tab_o[, "Estimate"],
    se_OLS = tab_o[, "Std. Error"],
    p_OLS = tab_o[, "Pr(>|t|)"],
    se_HC1 = tab_h[, "Std. Error"],
    p_HC1 = tab_h[, "Pr(>|t|)"],
    R2 = summary(mod)$r.squared,
    adj_R2 = summary(mod)$adj.r.squared,
    AIC = AIC(mod),
    row.names = NULL
  )
})
robustete <- do.call(rbind, rob_list_df)
rownames(robustete) <- NULL
print(robustete[robustete$term %in% c("pol_stab", "inflation", "gdp_growth", "esi", "esi_c", "epu", "dummy_ue", "esi:pol_stab"),
                c("model", "term", "estimate", "p_OLS", "p_HC1", "adj_R2")])
write.csv(robustete, file.path(cale_out, "a1_robustete.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")

# Print stargazer (daca pachetul este instalat - optional, nu blocheaza rularea fara el)
if (requireNamespace("stargazer", quietly = TRUE)) {
  cat("\n--- Tabel de robustete format stargazer (coeficienti OLS, SE intre paranteze) ---\n")
  print(stargazer::stargazer(
    m1, m2, m2b, m2_fara_cook, m3_c,
    type = "text",
    column.labels = c("m1", "m2", "m2 fara ARG", "m2 fara Cook9", "m3 centrat"),
    dep.var.labels = "Randament bursier 2024 (%)",
    omit.stat = c("f", "ser"), digits = 3
  ))
}
# ATENTIE la citirea tabelelor stargazer standard: implicit stargazer afiseaza SE OLS
# intre paranteze (de aceea in CSV-ul nostru a1_robustete.csv punem EXPLICIT p_OLS si
# p_HC1 separat). Concluzia de robustete ("ce e robust vs ce e fragil"):
#   ROBUST: (1) stabilitatea politica (pol_stab) NU are semnificatie la 5% in NICIO
#   specificatie (m1, m2, fara ARG, fara Cook9, centrat, UE) - chiar isi schimba semnul
#   de la -4,32 la +3,43; (2) log_gdp_pc / PIB/loc nu e semnificativ in nicio specificatie
#   la 5%; (3) termenul patratic si interactiunea ESI x pol_stab sunt nesemnificative in
#   toate variantele; (4) forma functionala liniara nu e respinsa de RESET (m1, m2).
#   FRAGIL: (1) semnificatia inflatiei sub HC1 in m1 (p=0,033) si m2 (p=0,048) DISPARA
#   complet fara Argentina (p HC1 = 0,76 respectiv 0,68) sau fara cele 9 tari Cook
#   (p HC1 = 0,77); (2) semnul coeficientului pol_stab depinde de tarile incluse;
#   (3) concluziile pe sub-esantioane ESI (n=26) si EPU (n=19) au putere statistica mica
#   (intervaluri largi), deci "nesemnificativ" acolo inseamna lipsa dovezilor, nu efect zero.

# --- Scenariul concret de prognoza pe modelul optim validat anterior: m2 ---
# Ipoteze de lucru explicate clar:
#   - Modelul ales pentru scenariu este m2 (cel mai bun AIC = 712,40 intre m1, m2, m3),
#     estimat pe TOATE cele 80 de tari pentru a folosi toata informatia disponibila la
#     inferenta. (Pentru evaluarea predictiva comparativa din 3.c si 5.b am folosit in
#     schimb m_ols estimat STRICT pe train (56 tari), ca testul sa ramana necontaminat.)
#   - Profilul de referinta (baseline) = o tara "tipica" avand fiecare X la valoarea sa
#     MEDIANA in 2024 (medianele sunt robuste la outlieri precum inflatia Argentinei).
#   - Scenariul: imbunatatirea stabilitatii politice cu +0,5 puncte pe scara WGI
#     (ex. de la aprox. -0,5 la 0,0 - jumatate dintr-un abatere standard e ~0,38;
#      0,5 puncte WGI reprezinta o imbunatatire moderata-semnificativa a guvernarii),
#     cu celelalte conditii macro (PIB real, inflatie, PIB/loc) NESCHIMBATE (ceteris paribus).
baseline <- data.frame(
  pol_stab    = median(a1$pol_stab),
  gdp_growth  = median(a1$gdp_growth),
  inflation   = median(a1$inflation),
  log_gdp_pc  = median(a1$log_gdp_pc)
)

# scenariu: stabilitatea politica creste cu 0.5 puncte, restul raman la mediana
scenariu <- baseline
scenariu$pol_stab <- baseline$pol_stab + 0.5

# Prognoza clasica cu interval de incredere 95% pentru MEDIA conditionata (`confidence`)
pr_b_conf <- predict(m2, newdata = baseline, interval = "confidence")
pr_s_conf <- predict(m2, newdata = scenariu, interval = "confidence")
# SI intervalul de predictie pentru O TARA INDIVIDUALA cu aceste caracteristici (`prediction`)
pr_b_pred <- predict(m2, newdata = baseline, interval = "prediction")
pr_s_pred <- predict(m2, newdata = scenariu, interval = "prediction")
print(pr_b_conf)   # baseline: fit = 4,318, IC 95% medie clasica [-0,339; 8,974]
print(pr_s_conf)   # scenariu: fit = 3,368, IC 95% medie clasica [-3,194; 9,929]

# IC 95% robust HC1 pentru media conditionata (manual, prin matricea de covarianta HC1:
# Var(x0' * beta_hat) = x0' * V_HC1 * x0; cuantila t cu df = n - k = 75)
V_m2_hc1 <- sandwich::vcovHC(m2, type = "HC1")
ic_medie_hc1 <- function(mod, newd) {
  X0 <- model.matrix(~ pol_stab + gdp_growth + inflation + log_gdp_pc, data = newd)
  fit <- as.numeric(X0 %*% coef(mod))
  se  <- sqrt(as.numeric(diag(X0 %*% V_m2_hc1 %*% t(X0))))
  tc  <- qt(0.975, df = df.residual(mod))
  cbind(fit_hc1 = fit, lwr_hc1 = fit - tc * se, upr_hc1 = fit + tc * se)
}
ic_hc1_scen <- rbind(ic_medie_hc1(m2, baseline), ic_medie_hc1(m2, scenariu))
print(round(ic_hc1_scen, 4))
# Rezultat: baseline IC 95% medie HC1 = [0,648; 7,987]; scenariu IC 95% medie HC1 = [-2,553; 9,288].

# Verificarea extrapolarii vs interiorului datelor (Seminar 7):
# Comparam fiecare valoare din `scenariu` cu intervalul [min, max] observat in a1.
# (O verificare doar pe margini min/max nu prinde si coliniaritatea combinatiilor de X,
#  dar la mediane pentru 3 din 4 X si un pol_stab interior ne situam in centrul datelor.)
in_interval_b <- sapply(names(baseline), function(v) {
  baseline[[v]] >= min(a1[[v]]) && baseline[[v]] <= max(a1[[v]])
})
in_interval_s <- sapply(names(scenariu), function(v) {
  scenariu[[v]] >= min(a1[[v]]) && scenariu[[v]] <= max(a1[[v]])
})
este_interior_b <- all(in_interval_b)
este_interior   <- all(in_interval_s)
cota_sub_pol_stab_scen <- mean(a1$pol_stab <= scenariu$pol_stab)
cat(sprintf("Scenariul pol_stab = %.3f se afla in intervalul observat [%.3f; %.3f]? %s | %.1f%% din tari au pol_stab <= scenariu\n",
            scenariu$pol_stab, min(a1$pol_stab), max(a1$pol_stab), este_interior, 100 * cota_sub_pol_stab_scen))

delta_prognoza <- as.numeric(pr_s_conf[1, "fit"] - pr_b_conf[1, "fit"])
delta_teoric   <- 0.5 * unname(coef(m2)["pol_stab"])
cat(sprintf("Modificarea punctului prognozat: %+.4f pp (verificare 0,5 * beta_pol_stab = %+.4f pp)\n",
            delta_prognoza, delta_teoric))

# Interpretarea diferentei dintre cele doua tipuri de intervale (Seminar 7 - oral!):
# - interval = "confidence": incertitudinea asupra MEDIEI randamentelor unei clase
#   (grup) de tari identice caracteristicilor baseline. Latime mica (+/- 4,66 pp clasica).
# - interval = "prediction": incertitudinea pentru randamentul unei SINGURE tari
#   concrete cu aceste caracteristici -> include si varianta reziduala sigma^2 a
#   zgomotului individual (formula: x0'Vx0 + sigma_hat^2), de aceea e ~8,5 ori mai larg
#   (+/- 39,92 pp -> interval [-35,60; +44,24]!). O singura tara poate avea practic orice
#   randament intre -36% si +44% la acest nivel de predictibilitate.
#   In plus, cele doua intervale se suprapun masiv intre baseline si scenariu -> cresterea
#   cu +0,5 WGI nu produce o schimbare distincta de prognoza (efectul -0,95 pp are p HC1 = 0,72).

scenariu_prognoza <- data.frame(
  model = "m2 (estimat pe toate cele 80 de tari)",
  caz = c("Baseline (toate X la mediana)", "Scenariu: pol_stab +0,5 puncte, restul X la mediana"),
  pol_stab = c(baseline$pol_stab, scenariu$pol_stab),
  gdp_growth = c(baseline$gdp_growth, scenariu$gdp_growth),
  inflation = c(baseline$inflation, scenariu$inflation),
  log_gdp_pc = c(baseline$log_gdp_pc, scenariu$log_gdp_pc),
  fit = c(pr_b_conf[1, "fit"], pr_s_conf[1, "fit"]),
  ic95_medie_OLS_low = c(pr_b_conf[1, "lwr"], pr_s_conf[1, "lwr"]),
  ic95_medie_OLS_high = c(pr_b_conf[1, "upr"], pr_s_conf[1, "upr"]),
  ic95_medie_HC1_low = ic_hc1_scen[, "lwr_hc1"],
  ic95_medie_HC1_high = ic_hc1_scen[, "upr_hc1"],
  predictie_ind_OLS_low = c(pr_b_pred[1, "lwr"], pr_s_pred[1, "lwr"]),
  predictie_ind_OLS_high = c(pr_b_pred[1, "upr"], pr_s_pred[1, "upr"]),
  pol_stab_min_obs = min(a1$pol_stab),
  pol_stab_max_obs = max(a1$pol_stab),
  in_interiorul_datiilor = c(este_interior_b, este_interior),
  cota_tari_sub_pol_stab_pct = 100 * c(mean(a1$pol_stab <= baseline$pol_stab), cota_sub_pol_stab_scen),
  row.names = NULL
)
write.csv(scenariu_prognoza, file.path(cale_out, "a1_scenariu_prognoza.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")

# Pentru claritate: ce ar prezice pe acelasi profil modelul m_ols estimat doar pe train?
cat("Punct prezis pe baseline: m2 (80 tari) =", round(as.numeric(pr_b_conf[1, "fit"]), 3),
    "| m_ols (56 tari train) =", round(as.numeric(predict(m_ols, newdata = baseline)), 3), "\n")


# --- Exporturile CSV clasice pentru infografic (NENUMERICE NESCHIMBATE: aceleasi
#     nume de fisiere, coloane si ordine a liniilor ca in scriptul initial) ---
# (a1_statistici.csv a fost deja exportat in 2.b; a1_tabel_comparatie_ml.csv se
#  exporta in 5.b, exact ca in original.)

# coeficienti din model (OLS clasic) - tabel_ols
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

# CSV nou: tabelul de diagnostice pe m1, m2 si m3 (toate pe esantionul complet N = 80)
a1_diagnostice <- rbind(diagnostice_12, diag_rand(m3, "m3_polinomial"))
write.csv(a1_diagnostice, file.path(cale_out, "a1_diagnostice.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")


## 5. REGULARIZARE SI INTEGRAREA TEHNICILOR ML ----------------------------------

# 5.a Aplicarea tehnicilor de regularizare (Ridge, Lasso, Elastic Net) pe modelul multifactorial
# Modelul multifactorial considerat este cel din specificatia principala m2 / m_ols
# (form = y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc), antrenat pe
# acelasi set train (56 tari) ca sa putem compara corect predictiile pe acelasi test (24 tari).
x_train <- model.matrix(form, data = train)[, -1]
x_test  <- model.matrix(form, data = test)[, -1]
y_train <- train$y_return

# Penalizarile (pierderea + lambda * penalizare):
# - Ridge (L2, alpha = 0): lambda * sum(beta_j^2) -> contracteaza toti coeficientii spre 0,
#   nu ii anuleaza exact; ideal cand multi predictori contribuie modest; standardizeaza X intern.
# - Lasso (L1, alpha = 1): lambda * sum(|beta_j|) -> poate aduce coeficienti EXACT la 0
#   (selectie automata de variabile, modele sparse mai interpretabile).
# - Elastic Net (combinat, alpha = 0.5): 0,5*L1 + 0,5*L2 -> combina selectia Lasso cu
#   stabilitatea Ridge atunci cand predictorii sunt corelati.
# lambda (intensitatea penalizarii) se alege prin cross-validation INTERN pe x_train
# (cv.glmnet foloseste implicit 10 fold-uri pe train, minimizand eroarea CV MSE).
# glmnet scaleaza INTERN coloanele la abatere standard 1 (standardize = TRUE), deci
# penalizarea nu depinde de unitatile de masura (ex. gdp_pc vs log_gdp_pc).

set.seed(2024)
cv_ridge <- cv.glmnet(x_train, y_train, alpha = 0)    # Ridge (L2)
cv_lasso <- cv.glmnet(x_train, y_train, alpha = 1)    # Lasso (L1)
cv_enet  <- cv.glmnet(x_train, y_train, alpha = 0.5)  # Elastic Net

# predictii pe test la lambda optim (`lambda.min` = lambda care minimizeaza MSE in CV)
pred_ridge <- predict(cv_ridge, newx = x_test, s = "lambda.min")
pred_lasso <- predict(cv_lasso, newx = x_test, s = "lambda.min")
pred_enet  <- predict(cv_enet,  newx = x_test, s = "lambda.min")

# comparatie RMSE pe acelasi set de test
c(OLS = rmse(test$y_return, pred_ols),
  Ridge = rmse(test$y_return, pred_ridge),
  Lasso = rmse(test$y_return, pred_lasso),
  ElasticNet = rmse(test$y_return, pred_enet))

# ce coeficienti pastreaza Lasso? (cei adusi la 0 au fost eliminati)
coef(cv_lasso, s = "lambda.min")
print(coef(cv_ridge, s = "lambda.min"))
print(coef(cv_enet, s = "lambda.min"))

# DE CE Lasso/Ridge/EN au predictii identice aici? Inspectam lambda.min pe grila default:
# lambda.min = 2492,27 (Ridge), 2,49 (Lasso), 4,98 (EN) este la INDEXUL 1 al grilei
# implicite de 100 de valori lambda -> adica CHIAR cel mai MARE lambda testat
# (max(lambda))! Pentru Lambda atat de mare, coeficientii de panta sunt:
# - Lasso si ElasticNet: EXACT 0 (interceptul ramane mean(y_train) = 4,8769%);
# - Ridge: ~1e-36 (practic zero).
# Prin urmare, TOATE cele 3 modele ML produc predictii CONSTANTE = media trainului,
# identice cu modelul naiv! Nu e o eroare de cod: cross-validation-ul a descoperit ca
# in aceste fold-uri de antrenare orice panta liniara creste eroarea de predictie fata
# de simpla medie -> solutia optimala penalizata este contractia totala spre 0.
# Graficul curbei de CV cu xvar = "lambda" are axa x = log(lambda), crescatoare de la
# stanga la dreapta: cele doua linii verticale punctate (lambda.min si lambda.1se)
# coincid in extremul DIN DREAPTA, exact la cel mai mare lambda din grila.
png(file.path(cale_out, "a1_cv_lasso.png"), width = 1100, height = 850, res = 150)
plot(cv_lasso, xvar = "lambda")
dev.off()

coef_ml_rows <- function(cv_obj, nume) {
  m <- as.matrix(coef(cv_obj, s = "lambda.min"))
  data.frame(model = nume, term = rownames(m), coef_lambda_min = m[, 1],
             lambda_min = cv_obj$lambda.min, lambda_1se = cv_obj$lambda.1se,
             lambda_max_grila = max(cv_obj$lambda),
             lambda_min_este_capat_maxim_grila = (cv_obj$lambda.min == max(cv_obj$lambda)),
             max_abs_panta_model = max(abs(as.matrix(coef(cv_obj, s = "lambda.min"))[-1, 1])),
             row.names = NULL)
}
coef_ml <- rbind(coef_ml_rows(cv_ridge, "Ridge"), coef_ml_rows(cv_lasso, "Lasso"),
                 coef_ml_rows(cv_enet, "ElasticNet"))
print(coef_ml[coef_ml$term != "(Intercept)", ])
write.csv(coef_ml, file.path(cale_out, "a1_coeficienti_ml.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")


# 5.b Comparatii intre performantele modelelor ML, modelul econometric optim si benchmark-ul naiv

# Metrici comparative pe test: RMSE, MAE, R2 out-of-sample (raportat la media TESTULUI)
# tab_ml original: pastram EXACT aceste 4 randuri si coloanele pentru CSV-ul clasic.
tab_ml <- rbind(
  OLS        = metrici_test(test$y_return, pred_ols),
  Ridge      = metrici_test(test$y_return, pred_ridge),
  Lasso      = metrici_test(test$y_return, pred_lasso),
  ElasticNet = metrici_test(test$y_return, pred_enet)
)
print(tab_ml)
write.csv(data.frame(model = rownames(tab_ml), tab_ml, row.names = NULL),
          file.path(cale_out, "a1_tabel_comparatie_ml.csv"), row.names = FALSE)

# Verificam identitatea predictiilor ML cu modelul naiv (media trainului)
max_diff_ridge_naiv <- max(abs(as.numeric(pred_ridge) - mean(y_train)))
max_diff_lasso_naiv <- max(abs(as.numeric(pred_lasso) - mean(y_train)))
max_diff_enet_naiv  <- max(abs(as.numeric(pred_enet)  - mean(y_train)))
cat("Diferenta maxima fata de predictia naiva (media train) - Ridge / Lasso / EN:\n")
print(c(Ridge = max_diff_ridge_naiv, Lasso = max_diff_lasso_naiv, ElasticNet = max_diff_enet_naiv))
tab_naiv_test <- metrici_test(test$y_return, pred_naiv_test)
cat("Metrici model naiv pe test (prezice mean(y_train) =", round(mean(y_train), 4), "%):\n")
print(tab_naiv_test)
# De ce modelul naiv (care nu foloseste NICIO variabila!) are R2 OOS = -0,0307 si nu 0?
# Pentru ca formula R2 out-of-sample pe test foloseste SST calculat in jurul MEDIEI
# TESTULUI (mean(y_test) = 8,346%), pe cand predictorul naiv foloseste MEDIA TRAINULUI
# (4,877%). Cand media train difera de media test (in test au intrat mai multe tari cu
# randamente mari), prezicerea cu media train produce eroare sistematica fata de media
# test -> R2 negativ mic. De aceea raportam SI `R2_OOS_vs_naiv` = 1 - SSE_model/SSE_naiv
# (criteriul Campbell-Thompson): fata de benchmark-ul naiv, naivul are R2 = 0 prin
# constructie, ML-urile au 0 (sunt identice cu naivul), iar OLS are +0,073 pe acest split.

# k-fold CV pentru OLS (comparatie corecta cu ML)
set.seed(2024)
k <- 10
folds <- sample(rep(1:k, length.out = nrow(a1)))   # eticheta fiecare tara cu un fold

rmse_cv <- sapply(1:k, function(i) {
  tr <- a1[folds != i, ]      # antrenare pe 9 fold-uri
  te <- a1[folds == i, ]      # test pe fold-ul i
  m  <- lm(form, data = tr)
  sqrt(mean((te$y_return - predict(m, newdata = te))^2))
})
print(rmse_cv)          # eroarea pe fiecare fold (intre 10,81 si 29,27!)
cat("Media RMSE-urilor celor 10 fold-uri (mean(rmse_cv)) =", mean(rmse_cv), "\n")
# mean(rmse_cv) = 20,41 este MEDIA simpla a RMSE-urilor pe fold; atentie, nu e identica
# cu RMSE-ul "pooled" calculat pe toate cele 80 de predictii out-of-fold concatenate
# (sqrt din media globala a patratelor erorilor = 20,96 la OLS) - le raportam pe amandoua
# explicat, ca sa nu confundam formulele la oral.

cv_ols_df <- data.frame(fold = 1:k, n_obs_fold = sapply(1:k, function(i) sum(folds == i)),
                        rmse_OLS_fold = as.numeric(rmse_cv), row.names = NULL)
write.csv(cv_ols_df, file.path(cale_out, "a1_cv_ols.csv"), row.names = FALSE)

# --- CV imbricata (nested) pe EXACT ACELEASI folduri pentru OLS, Ridge, Lasso, EN si Naiv ---
# Regula de aur anti-scurgere de informatie (data leakage): lambda optim pentru ML in
# fiecare fold extern se alege prin cv.glmnet DOAR pe cele 9 fold-uri de antrenare ale
# pasului respectiv, NU pe tot esantionul (altfel testul ar influenta alegerea hiperparametrului).
# Salvam si restauram `.Random.seed` ca aceste apeluri cv.glmnet interne sa nu modifice
# fluxul generatorului aleator global (si le dau un set.seed fix propriu pentru reproductibilitate).
seed_global_salvat <- .Random.seed
set.seed(2024)
p_oof <- list(OLS = numeric(nrow(a1)), Ridge = numeric(nrow(a1)),
              Lasso = numeric(nrow(a1)), ElasticNet = numeric(nrow(a1)),
              Naiv_medie = numeric(nrow(a1)))
for (i in 1:k) {
  idx_tr <- folds != i
  idx_te <- folds == i
  tr_i <- a1[idx_tr, ]
  te_i <- a1[idx_te, ]
  x_tr_i <- model.matrix(form, data = tr_i)[, -1]
  x_te_i <- model.matrix(form, data = te_i)[, -1]
  y_tr_i <- tr_i$y_return

  p_oof$OLS[idx_te] <- as.numeric(predict(lm(form, data = tr_i), newdata = te_i))
  cv_r_i <- cv.glmnet(x_tr_i, y_tr_i, alpha = 0)
  cv_l_i <- cv.glmnet(x_tr_i, y_tr_i, alpha = 1)
  cv_e_i <- cv.glmnet(x_tr_i, y_tr_i, alpha = 0.5)
  p_oof$Ridge[idx_te]      <- as.numeric(predict(cv_r_i, newx = x_te_i, s = "lambda.min"))
  p_oof$Lasso[idx_te]      <- as.numeric(predict(cv_l_i, newx = x_te_i, s = "lambda.min"))
  p_oof$ElasticNet[idx_te] <- as.numeric(predict(cv_e_i, newx = x_te_i, s = "lambda.min"))
  p_oof$Naiv_medie[idx_te] <- mean(y_tr_i)   # benchmark-ul naiv re-estimat pe fold-ul de train
}
.Random.seed <- seed_global_salvat

y_all <- a1$y_return
sse_naiv_oof <- sum((y_all - p_oof$Naiv_medie)^2)
cv_comp <- do.call(rbind, lapply(names(p_oof), function(nm) {
  p <- p_oof[[nm]]
  # pentru testul simplu 70/30 atasam metricile corespunzatoare de pe acelasi test:
  p_test <- switch(nm, OLS = pred_ols, Ridge = pred_ridge, Lasso = pred_lasso,
                   ElasticNet = pred_enet, Naiv_medie = pred_naiv_test)
  mt <- metrici_test(test$y_return, p_test)
  data.frame(
    model = nm,
    RMSE_OOF_10fold = rmse(y_all, p),
    MAE_OOF_10fold = mae(y_all, p),
    R2_OOF_vs_media_globala = 1 - sum((y_all - p)^2) / sum((y_all - mean(y_all))^2),
    R2_OOF_vs_naiv = 1 - sum((y_all - p)^2) / sse_naiv_oof,
    RMSE_test_70_30 = unname(mt["RMSE"]),
    MAE_test_70_30 = unname(mt["MAE"]),
    R2_test_vs_media_test = unname(mt["R2"]),
    adj_R2_in_sample_OLS_train = if (nm == "OLS") summary(m_ols)$adj.r.squared else NA_real_,
    sd_y_test = sd(test$y_return),
    row.names = NULL
  )
}))
print(round(cv_comp[, c("RMSE_OOF_10fold", "MAE_OOF_10fold", "R2_OOF_vs_naiv",
                        "RMSE_test_70_30", "MAE_test_70_30")], 4))
rownames(cv_comp) <- NULL
write.csv(cv_comp, file.path(cale_out, "a1_cv_comparatie.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
# Concluzie CV (pe 80 de tari, predictii out-of-fold fara scurgere):
# Naivul (media fold-ului de train) are RMSE = 20,55 si MAE = 14,83; OLS are RMSE = 20,96
# (mai RAU decat naivul, R2 vs naiv = -0,040). Dintre modelele ML, Ridge e practic EGAL
# cu naivul (RMSE 20,52 vs 20,55 - o diferenta de doar 0,03 pp, adica 0,14%, neglijabila!),
# in timp ce Lasso (21,07) si ElasticNet (20,92) sunt mai slabe decat naivul.
# Niciun model nu demonstreaza capacitate predictiva reala peste benchmark-ul banal!

# Exportam metricile curate pe test (fara MAPE ca metrica de performanta!)
metrici_test_clean <- cv_comp[, c("model", "RMSE_test_70_30", "MAE_test_70_30",
                                  "R2_test_vs_media_test", "sd_y_test",
                                  "adj_R2_in_sample_OLS_train")]
# Adaugam si R2 OOS raportat la benchmark-ul naiv de pe test (Campbell-Thompson):
sse_naiv_test <- sum((test$y_return - pred_naiv_test)^2)
metrici_test_clean$R2_OOS_vs_naiv_test <- sapply(names(p_oof), function(nm) {
  p_test <- switch(nm, OLS = pred_ols, Ridge = pred_ridge, Lasso = pred_lasso,
                   ElasticNet = pred_enet, Naiv_medie = pred_naiv_test)
  1 - sum((test$y_return - as.numeric(p_test))^2) / sse_naiv_test
})
metrici_test_clean <- metrici_test_clean[, c("model", "RMSE_test_70_30", "MAE_test_70_30",
                                             "R2_test_vs_media_test", "R2_OOS_vs_naiv_test",
                                             "sd_y_test", "adj_R2_in_sample_OLS_train")]
names(metrici_test_clean) <- c("model", "RMSE_test", "MAE_test", "R2_OOS_vs_media_test",
                              "R2_OOS_vs_naiv", "sd_y_test", "adj_R2_in_sample_m_ols_train")
# MAPE doar ca ilustrare a invaliditatii sale (coloana separata, nume explicit INVALID):
metrici_test_clean$MAPE_OLS_doar_ilustrativ_INVALID <- NA_real_
metrici_test_clean$MAPE_OLS_doar_ilustrativ_INVALID[metrici_test_clean$model == "OLS"] <- mape_ols_invalid
metrici_test_clean$nota_MAPE <- ifelse(metrici_test_clean$model == "OLS",
                                      "INVALID pentru selectie: Y trece prin 0 (Seminar 7); PDF cere RMSE, MAE, MAPE SAU R2 ajustat",
                                      NA_character_)
print(metrici_test_clean)
write.csv(metrici_test_clean, file.path(cale_out, "a1_metrici_test.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")

# Grafic comparativ RMSE pe test vs deviatia standard a lui y in test (sd(y) = 20,21)
df_rmse_plot <- data.frame(
  model = c(rownames(tab_ml), "Naiv (media train)"),
  rmse  = c(tab_ml[, "RMSE"], tab_naiv_test["RMSE"]),
  tip   = c("OLS", rep("ML regularizat", 3), "Benchmark naiv")
)
p_rmse <- ggplot(df_rmse_plot, aes(x = model, y = rmse, fill = tip)) +
  geom_col(width = 0.65, show.legend = TRUE) +
  geom_hline(yintercept = sd(test$y_return), linetype = "dashed", color = "red", linewidth = 0.8) +
  geom_text(aes(label = round(rmse, 2)), vjust = -0.4, size = 3.5) +
  annotate("text", x = 0.75, y = sd(test$y_return) + 0.9, label = "sd(y) test = 20,21",
           color = "red", hjust = 0, size = 3.5) +
  scale_fill_manual(values = c("OLS" = "steelblue", "ML regularizat" = "darkorange",
                               "Benchmark naiv" = "grey50")) +
  ylim(0, max(df_rmse_plot$rmse) + 3) +
  labs(title = "Eroarea de predictie pe testul de 24 tari (RMSE mai mic = mai bine)",
       x = NULL, y = "RMSE (puncte procentuale din randament)", fill = NULL) +
  theme(axis.text.x = element_text(angle = 20, hjust = 1), legend.position = "top")
ggsave(file.path(cale_out, "a1_comparatie_rmse_ml.png"), plot = p_rmse, width = 7.5, height = 4.5, dpi = 150)


# --- Stabilitatea splitului pe mai multe seed-uri (Seminar 7: la N mic, un singur
#     split 70/30 poate fi norocos sau nefericit!) ---
# Testam 10 seed-uri diferite pentru impartirea 70/30 si comparam OLS cu modelul naiv.
# Acest bloc este plasat DUPA toate apelurile RNG originale si isi restaureaza seed-ul.
seed_global_salvat2 <- .Random.seed
seed_uri <- c(1, 42, 123, 2023, 2024, 7, 99, 100, 500, 1000)
stab_list <- lapply(seed_uri, function(s) {
  set.seed(s)
  idx_s <- sample(1:nrow(a1), size = round(0.7 * nrow(a1)))
  tr_s <- a1[idx_s, ]
  te_s <- a1[-idx_s, ]
  m_s <- lm(form, data = tr_s)
  p_ols_s <- predict(m_s, newdata = te_s)
  p_naiv_s <- rep(mean(tr_s$y_return), nrow(te_s))
  r_ols <- rmse(te_s$y_return, p_ols_s)
  r_naiv <- rmse(te_s$y_return, p_naiv_s)
  data.frame(seed = s, n_train = nrow(tr_s), n_test = nrow(te_s),
             rmse_OLS = r_ols, rmse_naiv = r_naiv,
             mae_OLS = mae(te_s$y_return, p_ols_s), mae_naiv = mae(te_s$y_return, p_naiv_s),
             rmse_diferenta_OLS_minus_naiv = r_ols - r_naiv,
             ols_bate_naiv = r_ols < r_naiv, row.names = NULL)
})
.Random.seed <- seed_global_salvat2
stabilitate_split <- do.call(rbind, stab_list)
print(stabilitate_split)
write.csv(stabilitate_split, file.path(cale_out, "a1_stabilitate_split.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")

cat(sprintf("\nStabilitate pe cele 10 seed-uri - RMSE OLS: medie = %.2f, sd = %.2f, min = %.2f, max = %.2f\n",
            mean(stabilitate_split$rmse_OLS), sd(stabilitate_split$rmse_OLS),
            min(stabilitate_split$rmse_OLS), max(stabilitate_split$rmse_OLS)))
cat(sprintf("Stabilitate pe cele 10 seed-uri - RMSE naiv: medie = %.2f, sd = %.2f\n",
            mean(stabilitate_split$rmse_naiv), sd(stabilitate_split$rmse_naiv)))
cat(sprintf("Frecventa cu care OLS bate modelul naiv: %.0f%% (%d din %d split-uri)\n",
            100 * mean(stabilitate_split$ols_bate_naiv),
            sum(stabilitate_split$ols_bate_naiv), nrow(stabilitate_split)))
# REZULTATUL CHEIE: pe splitul nostru cu seed = 2024, OLS pare castigator (19,33 vs 20,09),
# dar pe cele 10 seed-uri RMSE-ul mediu OLS este 23,60 (sd 4,61, de la 18,84 pana la 31,74),
# mult peste modelul naiv (20,13 in medie)! OLS bate naivul doar in 4 din 10 split-uri (40%),
# iar 19,33 de la seed-ul 2024 este chiar al doilea cel mai bun rezultat OLS dintre cele 10!
# Un singur split ar fi produs o concluzie FALSA de predictibilitate OLS.


# 5.c Modele explicative vs modele predictive (discutie teoretica legata de rezultate)
# - Modelele EXPLICATIVE (OLS in `lm`): scopul principal este estimarea parametrilor
#   structurali / de asociere (beta) si testarea ipotezelor economice. Ne intereseaza:
#   semnul, magnitudinea economica, eroarea standard (de aici si importanta HC1 sub
#   heteroscedasticitate), semnificatia si intervalele de incredere. Coeficientul OLS
#   este nedeplasat (unbiased, fara eroare sistematica) sub exogeneitatea lui X si liniaritate; NU optimizam
#   direct eroarea out-of-sample. De exemplu, pentru pol_stab OLS raporteaza -1,90
#   cu IC 95% HC1 [-12,40; +8,60] - putem discuta marimea posibila a efectului, chiar
#   daca nu respingem 0. Limitare: la N = 80 cu regresori corelati sau outlieri, OLS
#   are VARIANGA mare in estimarea coeficientilor (si predictiilor inregistrate).
# - Modelele PREDICTIVE prin regularizare (Ridge / Lasso / Elastic Net): scopul principal
#   este minimizarea erorii de predictie pe date nevazute (acuratete out-of-sample).
#   Mecanismul central este compromisul BIAS-VARIANTA (bias-variance trade-off):
#   acceptam o contractie (bias) a coeficientilor spre 0 pentru a reduce puternic
#   varianta lor si, ideal, sa reducem eroarea de predictie. Lasso adauga selectia de
#   variabile (sparse -> usor de comunicat), Ridge pastreaza toti predictorii cu
#   coeficienti micsorati. PIERDEM insa interpretarea structurala directa: coeficientii
#   penalizati sunt intentionat deplasati (biased) si nu au intervale de incredere OLS clasice.
# - In cazul nostru, convergenta este remarcabila si foarte educativa: ambele paradigme
#   arata LIPSA unui semnal robust. OLS nu gaseste coeficienti semnificativi robust la
#   outlieri (iar F global HC1 e p = 0,085), iar regularizarea penelizeaza toti coeficientii
#   pana la zero (model = media trainului), confirmand independent faptul ca variatia
#   randamentelor intre tari e dominata de zgomot. Aparentul avantaj OLS pe splitul 2024
#   (RMSE 19,33 vs 20,09) este o iluzie statistica a unui singur esantion mic de test
#   (demonstrat de CV imbricata si de variatia pe cele 10 seed-uri).


# 5.d Optional: alte metode de regresie avansata (Random Forest, Gradient Boosting, SVR)
# Sunt explicit OPTIONALE in PDF ("d. Optional, se pot explora..."). Nu le rulam aici
# pentru a nu introduce dependente de pachete suplimentare care nu sunt instalate pe
# toate calculatoarele echipei si pentru ca la N = 80 (train = 56 observatii) arborii
# si SVR au putere si mai mica de invatare si risc ridicat de supraajustare. Le includem
# explicit in directiile viitoare de cercetare de la 6.c, cu justificarea metodologica.


## 6. DISCUTII SI VALIDAREA REZULTATELOR ---------------------------------------

# 6.a Interpretarea rezultatelor in raport cu ipotezele initiale si literatura

# (1) Ipotezele initiale (semnele scrise in sectiunea 1 INAINTE de estimare):
#   H_pol_stab > 0 -> INFIRMATA in semnul punctual (-4,32 in m1; -1,90 in m2, +3,43 fara
#      cele 9 tari Cook), dar NICIODATA semnificativ negativa (p OLS 0,25/0,66, p HC1
#      0,44/0,72). Formulare riguroasa: nu am gasit semnul teoretic asteptat si nici
#      nu putem afirma ca stabilitatea politica are efect negativ; putem afirma ca
#      NU exista un semnal transversal robust identificabil cu acesti predictori.
#   H_esi > 0 (cu rezerva) -> coeficient brut +0,0278 in m_esi (p OLS = 0,971, p HC1 =
#      0,958): semnul pozitiv exista, dar estimarea e practic ZERO (un punct de ESI nu
#      misca randamentul decat cu +0,028 pp, adica +1 SD ESI de 5,62 puncte -> +0,156 pp
#      fata de sd(y) = 12,96 pp in sub-esantion -> doar 1,2% din deviatia standard!).
#      In interactiunea m_inter, efectul ESI e -0,09 la media pol_stab (p HC1 = 0,85) si
#      +0,16 la mediana pol_stab (p HC1 = 0,73) - toate efectele marginale au p HC1 > 0,32.
#   H_epu < 0 -> INFIRMATA in semn (+0,0261 in m_epu), DAR nesemnificativa (p OLS = 0,503,
#      p HC1 = 0,385) pe n = 19 tari -> neconcludent ca magnitudine, opus ca semn punctual.
#   H_gdp_growth > 0 -> respectat in m2 (+0,64 pp per +1 pp crestere PIB), dar p OLS =
#      0,564 / p HC1 = 0,488 -> imprecis; devine semnificativ HC1 (+1,68, p = 0,041) doar
#      daca excludem cele 9 tari Cook, unde totusi R2 ajustat scade la 1,6%!

# Tabel programatic de validare a fiecarui fir de literatura cu rezultatele proprii
# (exportat in a1_validare_literatura.csv -> baza directa pentru sectiunea 5 Discutii
# din infografic: comparatia "confirma / infirma" pe fiecare reper stiintific).
ct_m2_h <- lmtest::coeftest(m2, vcov = sandwich::vcovHC(m2, type = "HC1"))
ic_m2_pol_h <- confint(ct_m2_h)["pol_stab", ]
ct_cook_h <- lmtest::coeftest(m2_fara_cook, vcov = sandwich::vcovHC(m2_fara_cook, type = "HC1"))
ct_esi_h  <- lmtest::coeftest(m_esi, vcov = sandwich::vcovHC(m_esi, type = "HC1"))
ct_epu_h  <- lmtest::coeftest(m_epu, vcov = sandwich::vcovHC(m_epu, type = "HC1"))
ct_inter_h <- lmtest::coeftest(m_inter, vcov = sandwich::vcovHC(m_inter, type = "HC1"))

r2_oof_naiv <- cv_comp$RMSE_OOF_10fold[cv_comp$model == "Naiv_medie"]
r2_oof_ols  <- cv_comp$RMSE_OOF_10fold[cv_comp$model == "OLS"]
r2_oof_ridge <- cv_comp$RMSE_OOF_10fold[cv_comp$model == "Ridge"]
freq_bate_naiv <- mean(stabilitate_split$ols_bate_naiv)

validare_literatura <- data.frame(
  element = c(
    "Stabilitate politica (pol_stab) - semn si nivel",
    "Stabilitate politica - robustete la influenta outlierilor",
    "Incredere economica (ESI) - efect direct",
    "Incertitudine politicii economice (EPU) - efect direct",
    "Interactiunea incredere x stabilitate politica (ESI x pol_stab)",
    "Structura specifica UE vs non-UE (dummy_ue + Chow/Wald)",
    "Puterea explicativa in esantion (R2 si R2 pe variatii de piata)",
    "Predictibilitate out-of-sample (OOS) vs benchmark naiv",
    "Risc de crash / asimetrie de coada (Nu randamentul mediu)",
    "Sentiment bursier si eterogeneitate cross-sectiune (arbitrage/cultura)"
  ),
  semn_asteptat_literatura = c(
    "> 0 (stabilitate mai mare -> randamente mai mari / prima de risc mai mica)",
    "> 0 stabil indiferent de tarile extreme incluse",
    "> 0 cu rezerva (efect de bogatie) SAU < 0 (sentiment ridicat -> corectie), bidirectional",
    "< 0 (incertitudine mai mare -> presiune negativa pe randamente)",
    "Ambiguu a priori; exploratoriu > 0 daca increderea se traduce in randamente mai ales in tari stabile",
    "Grupurile cu institutii diferite pot avea intercept/pante diferite (sau integrare europeana -> identice)",
    "R2 mic: chiar cand semnul e negativ robust, EPU explica doar o fractiune minuscula din varianta",
    "Modelul cu risc/incertitudine bate benchmark-ul fara aceste variabile (castig RMSFE)",
    "Riscul politic perceput mareste asimetria negativa (riscul de crash), nu neaparat media",
    "Relatie medie negativa intre sentiment si randamente ulterioare, dar cu semn/magnitudine variabile intre piete si titluri"
  ),
  reper_magnitudine_literatura = c(
    "Coef GPR cu control: US -0,0687, DE -0,1257, JP -0,0894 per unitate indice GPR (dar IT +0,0162); risc politic pretuit prin rata ceruta de randament",
    "Efectul GPR difera intre amenintari (GPRT) si materializare (GPRA): pe GPRT UK are semn OPUS (+0,0350 fata de DE -0,1808)",
    "Cauzalitate bidirectionala in tarile dezvoltate (efect de bogatie + sentiment); in China asimetrie (increderea prezice randamentele)",
    "Chiang: 15/15 coeficienti pe nivelul EPU negativi (-1,7804 ... -0,1306), dar R2 doar 0,2%-6,6%. Elroukh: -2,1% randament per +1 unitate soc exogen EPU",
    "Literatura nu ofera un coeficient direct pentru ESI x WGI; combine efectele sentimentului cu dependenta institutionala",
    "Integrare financiara in UE vs fragmentare; heterogenitate institutionala intre state",
    "Chiang Tabel 1: R2 intre 0,004 (0,4% Franta) si 0,066 (6,6% India) chiar cu t = -48,97 (SUA); Tabel 4: R2 ajustat 5% (SUA) si 11% (World)",
    "Salisu et al.: castiguri RMSFE out-of-sample (orizonturi 6-24 luni) fata de modelul fara GPR, in special FR, DE, CH, US",
    "Ma et al.: CPR -> NCSKEW +0,0723 si DUVOL +0,0440 (p < 1%), IV 1,4067 / 1,0534; CPR x implicare politica -0,1499 / -0,1017",
    "Wang: relatie negativa global (mai puternica intraday), dar heterogeneitate ridicata intre cele 30 de piete; Baker & Wurgler: efect mai mare pe titlurile greu de arbitrat"
  ),
  sursa = c(
    "Salisu, Lasisi & Tchankam (2022); Li et al. (2024); Caldara & Iacoviello (2022)",
    "Salisu, Lasisi & Tchankam (2022) (heterogenitate GPRT vs GPRA)",
    "Gaspar & Xu (2025)",
    "Chiang (2022); Elroukh (2026)",
    "Extensie proprie inspirata din Gaspar & Xu (2025) si Wang (2024)",
    "Caldara & Iacoviello (2022) (risc macro-institutional)",
    "Chiang (2022) (Tabelele 1 si 4, verificate pe textul integral)",
    "Salisu, Lasisi & Tchankam (2022)",
    "Ma, Wei & Gao (2024)",
    "Wang (2024); Baker & Wurgler (2006)"
  ),
  estimare_proprie = c(
    sprintf("m2: %+.2f pp randament per +1 punct WGI; m1: %+.2f (IC 95%% HC1 m2: [%+.2f; %+.2f])",
            coef(m2)["pol_stab"], coef(m1)["pol_stab"], ic_m2_pol_h[1], ic_m2_pol_h[2]),
    sprintf("Fara cele 9 tari Cook (>4/n): coef pol_stab = %+.2f (fata de %+.2f in m2); fara ARG: %+.2f",
            coef(m2_fara_cook)["pol_stab"], coef(m2)["pol_stab"],
            coef(m2b)["pol_stab"]),
    sprintf("m_esi (n = %d): coef esi = %+.4f; efect la +1 SD ESI = %+.3f pp (R2 ajustat = %.2f%%)",
            nobs(m_esi), coef(m_esi)["esi"], coef(m_esi)["esi"] * sd(a1_esi$esi),
            100 * summary(m_esi)$adj.r.squared),
    sprintf("m_epu (n = %d): coef epu = %+.4f (semn opus!); efect la +1 SD EPU = %+.2f pp",
            nobs(m_epu), coef(m_epu)["epu"], coef(m_epu)["epu"] * sd(a1_epu$epu)),
    sprintf("m_inter (n = %d): coef interactiune = %+.3f; efect ESI la mediana pol_stab = %+.3f pp per 1 punct ESI",
            nobs(m_inter), coef(m_inter)["esi:pol_stab"], df_em_esi$estimare[df_em_esi$conditie == "Mediana (50%)"]),
    sprintf("dummy_ue = %+.2f pp (media bruta UE %.2f%% vs non-UE %.2f%%)",
            coef(m_ue)["dummy_ue"], medie_ue, medie_non_ue),
    sprintf("m2 R2 = %.2f%%, R2 ajustat = %.2f%%; Shapiro pe y p = %.2e, pe reziduuri p = %.4f; JB reziduuri p = %.4f",
            100 * summary(m2)$r.squared, 100 * summary(m2)$adj.r.squared,
            shapiro.test(a1$y_return)$p.value, shapiro_m2$p.value, unname(jb_m2["p_value"])),
    sprintf("CV imbricat 10-fold RMSE: OLS %.2f, Ridge %.2f, Naiv %.2f; pe 10 seed-uri OLS bate naivul in %.0f%% din split-uri (medie RMSE %.2f vs %.2f)",
            r2_oof_ols, r2_oof_ridge, r2_oof_naiv, 100 * freq_bate_naiv,
            mean(stabilitate_split$rmse_OLS), mean(stabilitate_split$rmse_naiv)),
    sprintf("Nu am estimat regresie pe NCSKEW/DUVOL; am gasit insa nenormalitate si cozi non-Gauss (Shapiro W = %.4f, JB = %.2f pe m1)",
            unname(shapiro_m1$statistic), unname(jb_m1["JB"])),
    sprintf("Interactiune ESI x pol_stab p HC1 = %.3f; Chow UE p OLS = %.3f (Wald HC1 p = %.3f)",
            ct_inter_h["esi:pol_stab", 4], as.numeric(chow_full[2, "Pr(>F)"]),
            as.numeric(wald_ue_all[2, "Pr(>F)"]))
  ),
  p_HC1_sau_metrica = c(
    sprintf("p HC1 = %.3f (p OLS = %.3f)", ct_m2_h["pol_stab", 4], summary(m2)$coefficients["pol_stab", 4]),
    sprintf("p HC1 = %.3f fara Cook9 (p OLS = %.3f)", ct_cook_h["pol_stab", 4],
            summary(m2_fara_cook)$coefficients["pol_stab", 4]),
    sprintf("p HC1 = %.3f (p OLS = %.3f); R2 aj = %.3f", ct_esi_h["esi", 4],
            summary(m_esi)$coefficients["esi", 4], summary(m_esi)$adj.r.squared),
    sprintf("p HC1 = %.3f (p OLS = %.3f)", ct_epu_h["epu", 4], summary(m_epu)$coefficients["epu", 4]),
    sprintf("p HC1 interactiune = %.3f (p OLS = %.3f); p HC1 efect ESI la mediana = %.3f",
            ct_inter_h["esi:pol_stab", 4], summary(m_inter)$coefficients["esi:pol_stab", 4],
            df_em_esi$p_HC1[df_em_esi$conditie == "Mediana (50%)"]),
    sprintf("p HC1 dummy = %.3f (p OLS = %.3f); Wald Chow HC1 p = %.3f",
            lmtest::coeftest(m_ue, vcov = sandwich::vcovHC(m_ue, type = "HC1"))["dummy_ue", 4],
            summary(m_ue)$coefficients["dummy_ue", 4], as.numeric(wald_ue_all[2, "Pr(>F)"])),
    sprintf("Wald F global HC1 p = %.4f (F clasic p OLS = %.4f); R2 aj = %.4f",
            as.numeric(wald_m2_hc1[2, "Pr(>F)"]), pf(summary(m2)$fstatistic[1], summary(m2)$fstatistic[2], summary(m2)$fstatistic[3], lower.tail = FALSE),
            summary(m2)$adj.r.squared),
    sprintf("Metrici OOS: RMSE OOF vs naiv (%+.2f pp); frecventa OLS > naiv pe 10 seed-uri = %.0f%%",
            r2_oof_ols - r2_oof_naiv, 100 * freq_bate_naiv),
    "Metrici de distributie (Shapiro p = 0,0020 pe rez. m1; p = 0,00014 pe y) - NU test de medie",
    sprintf("Metrici de egalitate structurala: p OLS Chow = %.3f, p HC1 Wald = %.3f",
            as.numeric(chow_full[2, "Pr(>F)"]), as.numeric(wald_ue_all[2, "Pr(>F)"]))
  ),
  verdict = c(
    ifelse(coef(m2)["pol_stab"] < 0 & ct_m2_h["pol_stab", 4] > 0.1,
           "INFIRMA semnul pozitiv in nivel transversal anual, DAR fara efect negativ semnificativ (lipsa semnalului robust, nu dovada a unui efect opus). NU infirma reactia la socuri macro/geopolitice din experimentele lui Li (2024) sau cauzala - lit. masoara altceva.",
           "Semn conform asteptarii in estimarea punctuala; de verificat semnificatia."),
    ifelse(sign(coef(m2_fara_cook)["pol_stab"]) != sign(coef(m2)["pol_stab"]),
           "CONFIRMA heterogenitatea/instabilitatea raportata de Salisu et al. (contraexemplul UK pe GPRT): semnul depinde de sub-esantion si de frecventa (anual intre tari vs lunar in timp).",
           "Semn stabil pe sub-esantioanele testate."),
    ifelse(ct_esi_h["esi", 4] > 0.1,
           "PARTIAL COMPATIBIL cu Wang (2024) (relatie negativa/heterogena pe piete) si Gaspar & Xu (2025) (endogeneitate/efect de bogatie), dar INFIRMA o relatie pozitiva simpla si predictiva a increderii macro asupra randamentelor anuale in UE.",
           "Relatie pozitiva intre incredere si randament prezenta in estimare."),
    ifelse(coef(m_epu)["epu"] > 0 & ct_epu_h["epu", 4] > 0.1,
           "INFIRMA relatia negativa simpla in nivel anual intre tari pe sub-esantionul EPU (semn punctual pozitiv, nesemnificativ, n = 19). NU infirma efectul socurilor EPU din Chiang (R2 minuscul 0,2-6,6%) sau Elroukh (-2,1% per soc exogen): orizont si unitate diferite.",
           "Semn negativ prezent; de verificat semnificatia."),
    ifelse(ct_inter_h["esi:pol_stab", 4] > 0.1,
           "Nu gasim sustinere pentru amplificarea institutionala a increderii; efectele ESI difera de la o tara la alta fara tipar robust - convergent cu heterogenitatea din Wang (2024).",
           "Interactiune semnificativa: efectul increderii depinde de stabilitatea politica."),
    ifelse(as.numeric(wald_ue_all[2, "Pr(>F)"]) > 0.1,
           "Compatibil cu integrarea financiara europeana (structura comuna UE/non-UE dupa controale), dar diferenta bruta de medie se explica prin compozitia macro/outlieri, nu prin apartenenta UE in sine.",
           "Diferenta structurala semnificativa intre grupul UE si non-UE."),
    "CONFIRMA puternic concluzia implicita a lui Chiang (2022) ca variatia bursiera e in mare parte NEEXPLICATA de risc/EPU la nivel agregat (noi R2 aj = 4,2%, Chiang R2 = 0,2-6,6%). Distributia NU e gaussiana (cozi groase).",
    ifelse(freq_bate_naiv < 0.5 & r2_oof_ols > r2_oof_naiv,
           "INFIRMA predictibilitatea liniara robusta out-of-sample la frecventa anuala cross-section (nici OLS, nici ML nu bat naivul in mod sistematic; ML colapseaza exact la naiv). Difera de Salisu et al. (orizont 6-24 luni, serii lungi >100 ani, variatii temporale GPR).",
           "Exista unele castiguri OOS fata de naiv pe acest esantion."),
    "NU TESTAT DIRECT (alt obiectiv: coada distributiei vs media) si NU INFIRMAT. Constatarea noastra ca reziduurile au cozi mai groase decat normala e CONSISTENTA cu ideea ca riscul politic actioneaza pe evenimente extreme/coada (cf. Ma et al.), nu pe media liniara.",
    "CONFIRMA partea de heterogenitate a literaturii: esecul unei relatii medii unice intre incredere/risc si randament in cross-sectiune larga este exact ce ar predice Baker & Wurgler (2006, efecte dependente de caracteristicile activelor) si Wang (2024, heterogeneitate intre piete)."
  ),
  row.names = NULL
)
print(validare_literatura[, c("element", "p_HC1_sau_metrica")])
write.csv(validare_literatura, file.path(cale_out, "a1_validare_literatura.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")

# Discutia integrata a convergentelor si discrepantelor fata de literatura (de preluat in
# sectiunea 5 "Discutii" din infografic):
# - UNDE CONFIRMAM LITERATURA:
#   (i) Variana randamentelor este in marea majoritate neexplicata de factorii politici si
#       de incredere la nivel agregat: R2 ajustat 4,24% in m2 (si doar 1,60% dupa eliminarea
#       celor 9 tari cu influenta mare). Asta NU contrazice pe Chiang (2022), ci il confirma:
#       chiar pe serii lunare de peste 30 de ani cu t-statistici de -49, R2 pe nivelul EPU
#       este de numai 0,2%-6,6%!
#   (ii) Heterogenitatea semnelor: Salisu et al. (2022) gasesc UK cu coeficient pozitiv pe
#        amenintari geopolitice (GPRT +0,0350 vs DE -0,1808), iar noi gasim ca semnul lui
#        pol_stab trece de la -1,90 la +3,43 intre esantionul complet si cel fara cele 9 tari
#        cu influenta mare. Prin urmare, prezenta semnelor opuse nu ne infirma neaparat
#        literatura - o confirma pe partea de heterogenitate institutionala si de esantion.
#   (iii) Cozile groase si nenormalitatea: Shapiro p = 0,0020 si JB p = 0,0046 pe reziduurile
#         lui m1 arata ca distributia randamentelor anuale NU este gaussiana. Aceasta este
#         compatibila cu ideea din Ma et al. (2024) ca riscul politic se manifesta prin
#         evenimente de coada (crash risk, asimetrie), mai degraba decat printr-o deplasare
#         liniara a mediei - desi noi nu testam direct NCSKEW/DUVOL aici (ramane directie viitoare).
# - UNDE DIFERIM / INFIRMAM SI DE CE (explicatia discrepantelor):
#   (i) Frecventa si orizontul: literatura cu rezultate negative semnificative (Chiang,
#       Elroukh, Salisu) foloseste date LUNARE (sau peste un secol de observatii lunare) si
#       masoara reactia la VARIATIA (dln EPU, soc exogen EPU, indice GPR lunar) la orizonturi
#       de 1-24 luni. Noi folosim UN SINGUR AN (2024), medii anuale si comparatii INTRE tari
#       (variatie between-country, nu within-country in timp). Pe orizont anual, schimbul de
#       preturi pare sa absoarba rapid informatia politica (eficienta informationala semi-tare):
#       o tara cu WGI slab are adesea deja preturile mici (multe bursieri emergente), iar un
#       an puternic de revenire bursiera poate coincida cu stabilitate inca scazuta (ex. KEN +73,8%
#       cu pol_stab negativ, ARG +26,8% cu inflatie de 220% si pol_stab ~0,01 - fenomenul
#       "bad news is good news" pentru activele deja la discount!).
#   (ii) Unitatile si proxy-ul: +1 punct WGI (scara -2,5...+2,5, deviatie standard 0,76) NU
#        este 1 unitate de indice EPU (media ~100) sau 1 unitate de indice GPR, nici 1 unitate
#        de soc exogen EPU (reziduu structural dintr-un model VAR/factor, nu nivelul brut).
#        De aceea nu comparam coeficientul nostru (-1,90) direct numeric cu -2,1% al lui Elroukh
#        sau -0,0484 al lui Chiang, ci compararea se face pe SEMN, semnificatie si PUTERE EXPLICATIVA.
#   (iii) Proxy-ul de incredere: ESI Eurostat masoara increderea consumatorilor si a managerilor
#        in economia reala, nu sentimentul speculator al investitorilor institutionali de pe
#        burse (pentru care Baker & Wurgler folosesc fluxuri, IPO-uri, discount la fonduri inchise,
#        volumul tranzactiilor). ESI poate creste in tandem cu piata (cauzalitate inversa - cf.
#        Gaspar & Xu), anuland corelatia predictiva cross-section a anului curent.
#   (iv) Efectul de soc unic (Li et al., 2024): experimentul natural (racheta din Taiwan) arata
#        un efect CAUZAL net pe preturile firmelor direct expuse la eveniment, pe fereastra
#        imediata a evenimentului. Modelul nostru transversal anual pentru 80 de tari nu are
#        nici fereastra de eveniment, nici variatia bruta de expunere - infirmam doar afirmatia
#        ca NIVELUL mediu anual de risc politic explica mecanic randamentul anual al fiecarei tari.

# Intrebarea centrala a proiectului: semnal (incredere + risc politic) sau zgomot agregat?
# Raspunsul empiric al A1 este NUGAT, cu o precizare metodologica esentiala de oral:
# (a) Daca prin "semnal" intelegem o relatie liniara stabila, semnificativa si predictiva
#     out-of-sample intre incredere/risc politic si randamentul anual al tarilor, datele
#     noastre NU o confirma -> prevaleaza variatia idiosincratica / zgomotul (neexplicat
#     de X-urile analizate). Criterii independente converg:
#     - OLS: p HC1 > 0,40 pentru pol_stab in toate modelele de baza, interval [-12,4; +8,6] pp;
#     - regularizarea ML: lambda.min ales chiar la maximul grilei -> coeficienti 0 -> media;
#     - benchmark-ul naiv (media simpla) nu este batut robust (CV imbricata, 10 seed-uri).
# (b) ATENTIE: "zgomot" NU inseamna obligatoriu "distributie normala (Gauss)"! Chiar daca
#     ipoteza de piata eficienta in sens slab (random walk / imprevizibilitate) nu cere ca
#     randamentele sa fie perfect gaussiene, variantele clasice ale zgomotului presupun
#     adesea normalitate. La noi Shapiro si Jarque-Bera RESING normalitatea (p < 0,005),
#     asimetria e pozitiva (~1,02), kurtosis Pearson ~5,22 (>3). Deci varianta exacta a
#     raspunsului este: predominanta unui "zgomot" agregat NE-GAUSSIAN (cu cozi groase,
#     evenimente extreme si volatilitate heterogena intre tari), imprevizibil liniar pe
#     baza increderii si riscului politic, si nu al unei relatii semnal puternic de tip
#     Gauss-random walk. Aceasta distinctie (imprevizibilitate != normalitate) este un
#     argument matur si foarte apreciat la discutia teoretica din infografic.

# 6.b Convergentele si discrepantele intre rezultatele econometrice (OLS) si metodele ML

# CONVERGENTE (ambele familii spun acelasi lucru fundamental):
# 1) Absenta unei structuri liniare predictiva exploatabila:
#    - In OLS, modelul estimat STRICT pe train (m_ols, 56 tari) are R2 ajustat in-sample
#      NEGATIV (-0,0294 adica -2,94%) -> in esantionul de antrenare, modelul cu 4 regresori
#      e mai prost decat simpla medie dupa corectarea gradelor de libertate!
#    - ML (Ridge, Lasso, ElasticNet) alege lambda.min la capatul maxim al grilei default,
#      adica contractie aproape totala a tuturor pantelor la zero -> predictie = mean(y_train)
#      = 4,877% pentru toate cele 24 de tari din test.
#    Atat OLS (ajustat dupa df) cat si regularizarea L1/L2 spun ca pantele estimate pe train
#    nu merita incredere pentru predictia generala: ML le sterge explicit, OLS le lasa in
#    model dar cu SE mari si R2 ajustat negativ. Convergenta arata ca fenomenul este in date,
#    nu un artefact al unei singure metode de estimare.
# 2) Acelasi pe cross-validation imbricata (10 fold-uri, fara scurgere de informatie):
#    niciun model (OLS, Ridge, Lasso, EN) nu obtine un RMSE semnificativ sub cel al naivului;
#    singurul care se apropie e Ridge (20,52 fata de 20,55 - diferenta de 0,03 pp).

# DISCREPANTE APARENTE (si cum le explicam riguros, nu ascunzandu-le!):
# 1) Pe testul unic cu seed = 2024 (24 tari), OLS are RMSE = 19,33, mai mic decat Ridge/
#    Lasso/EN/Naiv (toate 20,09) si decat sd(y_test) = 20,21 -> R2 OOS fata de media testului
#    = +0,045 (4,5%). Ar parea ca "OLS bate ML-ul si modelul naiv"!
#    DE CE E O DISCREPANTA APARENTA (iluzie de esantion)? Pentru ca:
#    - OLS nu a eliminat variabilele cu pante slabe (pol_stab are in m_ols coef -2,24 pe train),
#      iar din intamplare in cei 24 de respondenti de test raportul dintre y si combinatia
#      liniara a acestor X s-a potrivit putin mai bine decat media trainului (care era 4,88%,
#      pe cand media testului era mult mai mare: 8,35%!).
#    - Verificarea pe CV OOF infirma generalizarea: cand media naiva e calculata corect
#      in fiecare fold (nu o singura medie train cu 4,88%), RMSE-ul OLS urca la 20,96 (> naiv
#      20,55). Pe splitul 2024 parte din castigul OLS fata de naiv vine tocmai din faptul ca
#      interceptul OLS estimat pe train poate compensa partial shiftul de medie dintre train
#      si test prin pante norocoase.
#    - Verificarea multi-seed confirma varianta de esantionare: pe 10 seed-uri diferite OLS
#      are RMSE mediu 23,60 (sd 4,61; intre 18,84 si 31,74!) si bate naivul doar de 4 ori din 10
#      (40%). Pe acelasi rand de seed-uri naivul are RMSE mediu 20,13 (sd 2,24). Cu alte cuvinte,
#      varianta estimatorului OLS (5 parametri estimati pe 56 de tari cu outlieri precum ARG)
#      este atat de mare incat eroarea lui OOS oscileaza violent de la un split la altul, pe
#      cand naivul (un singur parametru - media) e mult mai stabil. Aceasta este ilustrarea
#      empirica perfecta a compromisului BIAS-VARIANTA: OLS are bias mic in teorie, dar
#      varianta mare la N mic; regularizarea L1/L2 reduce varianta la extrem reducand bias-ul
#      spre modelul naiv.
# 2) Diferenta intre R2 in-sample ajustat si R2 out-of-sample:
#    Pe test, tab_ml raporteaza R2 OOS fata de media TESTULUI: OLS = +0,045, Naiv = -0,031.
#    Daca in schimb raportam la media TRAINULUI (modelul naiv, R2_OOS_vs_naiv), OLS obtine
#    1 - SSE_OLS/SSE_naiv = 1 - (19,33/20,09)^2 = +0,073, naivul = 0 (prin definitie) si
#    ML-urile = 0 (fiind identice cu naivul). Cele doua R2-uri masoara lucruri diferite si
#    niciunul nu justifica o selectie pe un singur split fara validare multi-fold/multi-seed.
# 3) ML "sparsity" (Lasso): teoretic Lasso face selectie de variabile (aduce unii coeficienti
#    la 0, dar nu pe toti), iar aici Lasso a dus TOTI la 0. Nu inseamna ca Lasso "nu functioneaza":
#    inseamna ca pentru aceste date si acest train, penalizarea care minimizeaza eroarea
#    prevazuta in CV este suficient de mare incat solutia fara nicio variabila (doar interceptul)
#    are cea mai mica eroare cross-validata. Este un rezultat empiric despre informatia
#    continuta in X, nu o deficienta a algoritmului glmnet.

# 6.c Limitarile studiului (date, metode, bias) si directii pentru cercetari viitoare

# A. LIMITARI DE DATE SI DE ESANTION:
# 1) Un singur an (2024) si date transversale (N = 80 tari): un an economic particular
#    (primele reduceri de dobanzi dupa socul inflationist 2022-2023, alegeri in SUA/India/
#    Franta, conflicte la Gaza/Ucraina) nu permite generalizarea la regimuri macro diferite.
#    Un singur an nu separa efectele structurale de socurile temporare globale comune.
# 2) Putere statistica redusa si imprecizie a estimarilor: N = 80 cu 4-6 regresori (n = 26
#    pentru ESI si n = 19 pentru EPU -> doar 20, respectiv 13 grade de libertate reziduale!).
#    La EPU (n = 19, 5 regresori), un singur coeficient cu p = 0,38 are un interval de
#    incredere foarte larg: nu putem exclude nici efecte negative moderate, nici pozitive.
#    Regula de baza la oral: "p mare != efect zero" (absence of evidence != evidence of absence).
# 3) Sub-esantioane nespecific reprezentative pentru ESI (25 UE + Turcia) si EPU (19 tari):
#    tarile cu ESI sunt majoritar din UE -> variatia lui pol_stab e mult mai mica
#    (SD = 0,427 vs 0,756 in esantionul complet, deci -44%!), iar corelatia institutionala
#    dintre tarile europene reduce independenta observatiilor. Pentru EPU, cele 19 tari
#    sunt piete mari dezvoltate/emergente cu indici de presa construiti pentru ele (bias
#    de selectie al disponibilitatii indicilor EPU).
# 4) Calitatea proxy-urilor si eroarea de masurare (measurement error / attenuation bias!):
#    - pol_stab (WGI, GOV_WGI_PV.EST) este un indice sintetic construit prin agregarea unor
#      indici de PERCEPTIE (sondaje si evaluari de experti), cu marja proprie de eroare!
#      Cand o variabila explicativa X contine eroare de masurare aleatoare (X_obs = X* + u),
#      eroarea u devine parte din reziduu, iar cov(X_obs, e) != 0 -> estimatorul OLS este
#      DEPLASAT SPRE ZERO (atenuare spre zero). Astfel, un coeficient mic si nesemnificativ
#      pentru pol_stab poate subestima partial efectul "adevarat" al stabilitatii politice
#      (endogeneitate de tip errors-in-variables, diferita de cauzalitatea inversa!).
#    - EPU se bazeaza pe numarul de articole de presa (frecventa cuvintelor cheie) -> masoara
#      intensitatea discursului publicistic asupra incertitudinii politicii, nu riscul
#      politic real perceput uniform de investitori (chiar Chiang arata ca socurile EPU
#      explica doar 5%-11% din varianta randamentelor lunare).
#    - ESI este incredere economica generala (consumatori + manageri), nu sentiment de bursa.
# 5) Comparabilitatea randamentelor intre piete: y_return este randamentul procentual al
#    indicelui principal local (S&P Global Equity Indices), dar compozitia sectoriala a
#    indicelui difera drastic intre tari (ex. pondere mare a bancilor si materiilor prime
#    in pietele emergente vs tehnologie in SUA) si randamentul in moneda locala vs USD poate
#    diferi prin deprecierea/aprecierea cursului de schimb (o moneda care se depreciaza cu
#    20% fata de USD poate transforma un randament local pozitiv in randament negativ in USD
#    pentru investitorul international - vezi BRA, ARG, TUR).

# B. LIMITARI DE METODA SI BIAS (bias de specificare, endogeneitate, distributie):
# 1) Endogeneitate si cauzalitate inversa: OLS estimeaza ASOCIERI conditionate, nu efecte
#    cauzale, daca E(eps|X) != 0. Cand stabilitatea politica scade sau riscul politic creste,
#    piata bursiera poate reacciona instant, DAR si invers: o criza bursiera profunda poate
#    genera instabilitate politica (proteste, caderea guvernului) -> simultaneitate. De asemenea,
#    ciclul economic (gdp_growth) influenteaza si perceptia politica (WGI are componenta de
#    perceptie), si increderea consumatorilor (Gaspar & Xu arata explicit causalitate bidirectionala
#    in tarile dezvoltate). Fara instrumente exogene (IV) sau un design quasi-experimental /
#    de serie temporala, nu putem semna relatiile cauzale.
# 2) Variabile omise (omitted variable bias): nu am inclus (pentru acoperire sau disponibilitate):
#    - nivelul de evaluare a pietei la inceputul anului (P/E, P/B, dividend yield  -  control
#      crucial chiar la Chiang 2022, unde dividend yield-ul logaritmat cu 1 an lag intra in model!
#      Randamentele viitoare depind mult de cat de scumpie/ieftine erau actiunile la 1 ian 2024);
#    - ratele dobanzilor fara risc si prima de risc a ratelor (curba randamentelor, politica
#      FED/BCE  -  dobanda a conteaza prin actualizarea fluxurilor viitoare de cash-flow);
#    - rata de schimb valutara si diferentele de inflatie intre state;
#    - indici globali de sentiment / VIX (volatilitatea implicita S&P 500) si randamentul pietei
#      mondiale (modelul CAPM multivariat international: R_i - R_f = alpha + beta_i*(R_M - R_f) + ...
#      -> o mare parte din varianta bursiera a fiecarei tari e beta pietei globale!). Absenta
#      unui control pentru piata mondiala inseamna ca eroarea contine socul global comun,
#      ceea ce explica partial si nenormalitatea reziduurilor.
# 3) Heteroscedasticitate si nenormalitate: BP si White resping homoscedasticitatea, Shapiro/JB
#    resping normalitatea. Erorile HC1 corecteaza inferenta pentru variantele coeficientilor,
#    DAR (i) intervalele de predictie individuale din predict(..., interval="prediction") se
#    bazeaza in continuare pe presupuneri de varianta homogena si normalitate (la N = 80 si
#    heteroscedasticitate puternica, latimea de +/-40 pp trebuie inteleasa ca ordin de marime),
#    si (ii) testele F clasice de model (anova, F din summary) nu sunt exacte - de aceea am
#    raportat intotdeauna alaturi testele Wald cu HC1.
# 4) Forma functionala pur liniara (in X, cu exceptia testului patratic pe log_gdp_pc):
#    relatiile dintre risc politic, incredere si randamente pot fi NELINIARE si ASIMETRICE
#    (efectul conteaza doar in crize, sau doar cand incertitudinea depaseste un prag). Un
#    coeficient liniar mediu poate masca efecte mari in cozi sau in sub-perioade de stres.
#    In plus, predictia la un singur split si selectia variabilelor facute pe acelasi set
#    (m1/m2/m3 comparate si pe tot esantionul) comporta un mic risc de optimism ex-post daca
#    am folosi acelasi test si pentru selectia modelului (aici m_ols pe test a folosit specificatia
#    fixata dinainte, m2, ceea ce limiteaza acest risc).

# C. DIRECTII PENTRU CERCETARI VIITOARE (extensii posibile pornind de la A1):
# 1) Extindere la panel multi-anual (strict CA DIRECTIE VIITOARE, nu parte a rezultatelor A1):
#    folosirea acelorasi tari pe mai multi ani (ex. 2015-2024) ar permite:
#    - efecte fixe de TARA (country FE): elimina heterogenitatea institutionala, culturala si
#      de dezvoltare financiara CONSTANTA in timp (care acum polueaza comparatia intre tari!);
#    - efecte fixe de AN (time FE): absorb toate socurile globale comune (crize mondiale, ciclul
#      FED, pandemii) -> ramane doar variatia specifica a fiecarei tari fata de media anului;
#    - valori intarziate (lag-uri) ale predictorilor (X_{i,t-1} sau socuri EPU lunare in t -> Y in t+1):
#      reduce simultaneitatea/cauzalitatea inversa contemporana si testeaza predictibilitatea
#      ex-ante reala (ca la Salisu et al., cu orizonturi h = 6, 12, 24 luni). Precizare onesta:
#      WGI are persistenta foarte ridicata in timp (se schimba incet), deci efectele fixe de tara
#      ar reduce si variatia utila a lui pol_stab  -  de aceea in panel s-ar folosi si indicati
#      mai volatili, cum sunt EPU lunar, indici GPR lunari sau schimbarile din sondaje de incredere.
#    - erori standard clusterizate pe tara (pentru a trata autocorelarea seriilor interne si
#      heteroscedasticitatea simultan)  -  spre deosebire de cross-section-ul nostru unde DW nu are sens.
# 2) Frecventa lunara sau trimestriala si analiza de eveniment (event study): pentru a capta
#    reactiile rapide la socurile de risc politic/geopolitic (canalul identificat cauzal de
#    Li et al., 2024 si efectele pe randamente lunare din Chiang 2022 si Elroukh 2026), cu
#    identificarea socurilor exogene (instrumente narrative de politica sau stiri planificate/
#    neplanificate) si controllarea dividend yield-ului si dobanzilor fara risc.
# 3) Modelarea cozii distributiei, nu doar a mediei (legatura directa cu Ma et al., 2024):
#    - regresie CUANTILICA (quantile regression la tau = 0,05, 0,10, 0,25, 0,50, 0,75, 0,90, 0,95)
#      cu erori standard robuste (bootstrapped) -> testeaza daca riscul politic sau EPU prevad
#      caderea in cozile proaste ale distributiei randamentelor chiar daca nu prevad media!
#    - estimarea directa a riscului de CRASH (NCSKEW, DUVOL sau indicatorul binar al unui crash
#      trimestrial/anual -> model Logit/Probit cu erori robuste), sau modele GARCH/GED multivariate
#      pe serii de indici (asa cum face Chiang cu GED-GARCH(1,1)).
# 4) Enrichirea setului de variabile: scoruri de evaluare a pietei la inceputul perioadei
#    (P/E, P/B, dividend yield), VIX si randamentul indicelui global (pentru a modela beta-ul
#    fata de piata mondiala si a izola componenta locala a randamentelor), rata dobanzii
#    suverane pe 10 ani, cursul valutar real efectiv, plus indicatori mai specifici de
#    sentiment bursier (Baker-Wurgler index pentru pietele mari, fluxuri de capital, discount
#    ETF) in locul/proximitatea ESI-ului de incredere in economie.
# 5) Extinderi de machine learning non-liniar (raspuns la 5.d optional si la A1.6.c):
#    - Random Forest (ansamblu de arbori decororelati prin bagging si sub-esantionarea predictorilor
#      la fiecare split): capteaza nativ interactiuni neliniare, praguri si efecte asimetrice
#      (ex. efectul EPU apare doar peste un anumit prag, fara sa presupunem forma functiei),
#      rezistent la outlieri;
#    - Gradient Boosting (ex. xgboost / gbm / LightGBM): construieste arbori secvential pentru
#      a corecta erorile precedentilor, cu regularizare prin learning rate si shrinkage;
#    - SVR (Support Vector Regression cu kernel RBF sau liniar): regresie robusta bazata pe
#      margine epsilon-insensitiva (nu penalizeaza erorile mici, folosita cu regularizare C si
#      hiperparametri gamma/C alesi prin CV imbricata);
#    - tehnici de dimensionare/clustering optional (A1.2.e): analiza in componente principale
#      (PCA) pe factorii macro (PIB, inflatie, dobanda, EPU, WGI) pentru a extrage factori
#      latenti de "stare macro" mai putin zgomotosi decat proxy-urile singulare, si K-Means /
#      clustering ierarhic pentru a grupa tarile in regimuri institutionale (apoi test Chow
#      intre clustere).
#    - REGULA DE AUR pentru toate aceste extinderi ML la N mic: validare STRICT nested cross-validation
#      (hiperparametrii optimizati doar in interiorul fiecarui fold de antrenare), comparatie
#      obligatorie cu benchmark-ul naiv si verificare a stabilitatii pe multe seed-uri; fara aceste
#      precautii, un RMSE mic pe un singur test de 24 de tari poate fi pur si simplu supraajustare.
cat("\n=== SECTIUNEA 6 incheiata: tabele de validare, CV, scenariu si diagnostic exportate. ===\n")
