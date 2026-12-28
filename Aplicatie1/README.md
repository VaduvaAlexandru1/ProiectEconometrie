# Aplicația 1 — Regresie pe date transversale + introducere în ML

## Scop

Explicăm **de ce diferă performanța bursieră între țări** într-un singur an (**2024**), folosind încrederea investitorilor/economice, riscul politic și controale macroeconomice. Apoi comparăm modelul econometric clasic (OLS) cu modele de regularizare ML (Ridge, Lasso, Elastic Net), pentru a evidenția diferența dintre **scopul explicativ/inferențial** și **scopul predictiv**.

**Întrebarea centrală a proiectului:** evoluția bursei e explicată de încredere și risc politic (*semnal*), sau randamentele se comportă preponderent ca *zgomot agregat*?

---

## Decizii de eșantion (fixate pentru claritate)

- **Unitate de analiză:** **țară** — **80 țări** în eșantionul transversal, din `date/a1_cross_section.csv` (definiții, unități și coduri exacte în `../date/DICTIONAR_DATE.md`).
- **Perioadă:** un singur an — **2024** (fixat; nu se mai discută 2023 ca alternativă).
- **Sub-eșantion ESI (încredere):** **26 țări** (25 țări UE + Turcia) cu date ESI non-lipsă.
- **Sub-eșantion EPU (incertitudine):** **19 țări** din eșantionul nostru au indice EPU (celelalte **61 au NA**) — îl tratăm exclusiv ca **analiză de robustețe pe sub-eșantion separat**, nu îl amestecăm în regresia de bază.
- **Evaluare out-of-sample:** split **train/test (70/30)** (`set.seed(2024)`, 56 țări train / 24 țări test) + **10-fold cross-validation** clasic pe OLS + **CV imbricat (nested CV) out-of-fold** pentru toate modelele + **stabilitatea pe 10 seed-uri diferite** (esențial la N = 80, unde un singur split de 24 de țări poate fi pur norocos!).

---

## Variabile și surse

| Tip | Variabilă în R | Sursă / Cod verificat | N non-NA în A1 (din 80) | Rol în modele |
|---|---|---|---|---|
| **Y** | `y_return` | World Bank `CM.MKT.INDX.ZG` — variația anuală a indicelui S&P BMI în **USD (price change, fără dividende)** (% YoY) | **80** (0 NA) | Variabila dependentă (include efectul cursului valutar față de USD! `GFDD.OM.02` e înghețat la 2021, nu îl folosim) |
| **X interes** | `pol_stab` | World Bank WGI `GOV_WGI_PV.EST` — stabilitate politică (scor ≈ −2,5 … +2,5) | **80** (0 NA) | În `m1`, `m2` și toate extensiile |
| **X interes** | `esi` | Eurostat `ei_bssi_m_r2` — Economic Sentiment Indicator (media anuală a celor 12 luni SA) | **26** (**54 NA**) | În A1 sunt **26 de țări UE** (lipsește doar **Malta**); sub-eșantionul ESI = **25 UE + Turcia** (Letonia LVA e în A1, dar fără ESI). Folosit doar în sub-eșantion și interacțiune |
| **X interes** | `epu` | `policyuncertainty.com` (`All_Country_Data.xlsx`, Baker–Bloom–Davis) — media anuală | **19** (**61 NA**) | Doar robustețe pe sub-eșantion de 19 țări |
| **Control** | `gdp_growth` | World Bank `NY.GDP.MKTP.KD.ZG` — creștere PIB real (% anual) | **80** (0 NA) | În toate modelele de bază |
| **Control** | `inflation` | World Bank `FP.CPI.TOTL.ZG` — inflație CPI (% anual) | **80** (0 NA) | În toate modelele de bază (sd = 25,73 pp din cauza ARG de 219,9%) |
| **Control** | `gdp_pc` / `log_gdp_pc` | World Bank `NY.GDP.PCAP.CD` — PIB pe locuitor (USD) și logaritmul lui | **80** (0 NA) | `gdp_pc` în `m1`; `log_gdp_pc = log(gdp_pc)` în `m2` (log-log pe Y nu se poate, Y are valori negative!) |
| **Control (robustețe)** | `unemployment` | World Bank `SL.UEM.TOTL.NE.ZS` — rata șomajului (%) | **65** (**15 NA**) | **Exclus din baza modelului din cauza celor 15 NA** (ar reduce N de la 80 la 65); testat separat în `m2_unemp` pe 65 țări |
| **Control (nefolosit)** | `lending_rate` / `interest_rate_3m` | WB `FR.INR.LEND` / Eurostat `irt_st_m` — rate ale dobânzii | **30** (**50 NA**) / **7** (**73 NA**) | **Nefolosite:** acoperire mult prea slabă (doar 30, respectiv doar **7 țări** cu date) |
| **Dummy** | `dummy_ue` | Construit în script (`eu_iso3`, vector cu cele 27 de coduri ISO ale UE-27) | **80** (**26** cu valoarea 1) | În `m_ue`, `m_ue_full` (test Chow / Wald) |

*Transformări documentate în script:* `log_gdp_pc = log(gdp_pc)`; `dummy_ue` binar; centrarea pe medie `log_gdp_pc_c`, `esi_c`, `pol_stab_c` pentru modelele cu pătrat/interacțiune; **standardizarea z-score internă a lui `glmnet`** (calculată strict pe foldurile de train la `cv.glmnet`); tratarea explicită a NA prin filtrare pentru sub-eșantioane (niciodată prin mediere a NA).

---

## Cerințele oficiale din PDF și pașii în R (mapare exactă cu secțiunile din `script.R`)

Structura subpunctelor din `script.R` folosește **exact literele din PDF** (1.a–1.b, 2.a–2.e, 3.a–3.c, 4.a–4.b, 5.a–5.d, 6.a–6.c):

1. **Fundamentare teoretică și contextualizare (`1.a`, `1.b`)**
   - **5–10 articole științifice din ultimii 5 ani** + fundament clasic separat → **8 articole 2022–2026** (Chiang 2022; Salisu et al. 2022; Caldara & Iacoviello 2022; Wang 2024; Li et al. 2024; Ma et al. 2024; Gaspar & Xu 2025; Elroukh 2026) + **Baker & Wurgler (2006)** ca fundament teoretic clasic separat. Toate sunt detaliate cu **date, metodă, magnitudini și verdict „confirmă / infirmă”** în **[`../LITERATURA.md`](../LITERATURA.md)** (secțiunile 2, 3 și 5).
   - Semnele așteptate sunt formulate **înainte** de rezultate; ecuațiile empirice exacte și **motivarea ML** sunt în `script.R` la `1.a` și `1.b` (și în `LITERATURA.md` §3.4).
2. **Analiza exploratorie a datelor (EDA) (`2.a`–`2.e`)**
   - Descrierea variabilelor (definiții, unități, surse, periodicitate, număr de NA).
   - Statistici descriptive (`a1_statistici.csv`), histograme, boxplot (valori extreme), **matrice de corelații cu heatmap în `ggplot2`** (`geom_tile`, nu `corrplot` — `corrplot` nu e necesar).
   - Documentarea transformărilor și crearea variabilelor auxiliare (`log_gdp_pc`, `dummy_ue`) **înainte** de split.
   - **Split train/test 70/30** + **diagnostic „Gauss”** (Shapiro–Wilk și **Jarque–Bera cu funcția noastră manuală `jarque_bera()`** — nu `moments::jarque.test` — pe randamente și pe reziduuri + QQ-plot salvat explicit pe fișier; discuție EMH / random walk / cozi non-gaussiene).
   - `2.e` *(PCA / clustering — opțional)* este explicat în script, **nerulat** pentru a păstra modelul simplu și ușor de explicat la oral.
3. **Modelare econometrică clasică (OLS) (`3.a`–`3.c`)**
   - Estimare `m1` și `m2` cu `lm()` + interpretare economică a coeficienților și diferență dintre specificațiile cu `gdp_pc` și `log_gdp_pc` (modele **nepreîncuibare** → comparare **AIC**).
   - **Diagnosticul în ordinea Seminarului 7:** **RESET** (`lmtest::resettest`) → **Cook** (`cooks.distance`, prag **4/n = 0,05**, fără eliminare automată) → **VIF** (`car::vif`) → **Breusch–Pagan + White** (`bptest`, `test_white()`) + **erori robuste HC1 mereu** (`sandwich::vcovHC`, `lmtest::coeftest`) + **Wald F global HC1** (`car::linearHypothesis`) → **normalitate reziduuri** (Shapiro + JB + QQ). Rând explicit: **Autocorelare: NETESTAT — cross-section** (fără Durbin–Watson!).
   - **Robustețe:** fără Argentina (`m1b`, `m2b`), fără cele 9 țări cu Cook > 4/n, adăugare șomaj (`m2_unemp`, N = 65), formă polinomială (`m3`, `m3_c`).
   - **Alegerea modelului optim** (`m2`, AIC minim 712,40) + **evaluare pe test: RMSE, MAE, R² out-of-sample** (două variante: vs media testului și vs naivul). PDF-ul cere „RMSE, MAE, MAPE **sau** R² ajustat” — raportăm RMSE/MAE + R² OOS și R² ajustat in-sample separat; **MAPE (101,63%) este calculat doar ilustrativ și marcat explicit INVALID** (vezi concluziile).
4. **Extinderea modelului și scenariu de prognoză (`4.a`–`4.b`)**
   - Formă polinomială (`m3` necentrat și `m3_c` centrat), **efecte marginale** prin metoda delta cu SE HC1 (`efect_liniar()`), variabilă dummy UE (`m_ue`) și teste de grup **Chow clasic** (`anova`) + **Wald robust HC1** (`linearHypothesis`), interacțiune `esi × pol_stab` (`m_inter` necentrat și `m_inter_c` centrat, plus efectele marginale ale ESI la Q1/medie/mediană/Q3).
   - **Scenariu concret de prognoză** pe `m2` (toate X la mediane, `pol_stab` +0,5 puncte WGI), cu **toate intervalele**: medie OLS (`confidence`), medie HC1 (manual cu `vcovHC` și `qt`) și predicție individuală (`prediction`), plus verificarea formală de **non-extrapolare** (`a1_scenariu_prognoza.csv`).
5. **Regularizare și integrarea tehnicilor ML (`5.a`–`5.d`)**
   - **Ridge, Lasso și Elastic Net** cu `cv.glmnet` (10-fold CV intern pentru `lambda.min`, după `set.seed(2024)`), folosind matrice de predictorí `x_train` / `x_test` (fără coloana interceptului, adăugată automat de `glmnet`).
   - **Tabele comparative complete:** `a1_tabel_comparatie_ml.csv` (tabelul vechi original, neschimbat), `a1_metrici_test.csv` (metrici + R² OOS + R² ajustat in-sample pe train + MAPE marcat invalid), `a1_coeficienti_ml.csv` (coeficienții + diagnosticul **`lambda.min` la cap de grilă**) și `a1_cv_comparatie.csv` (**CV imbricat OOF** comparabil între OLS, Ridge, Lasso, EN și naiv pe exact aceleași fold-uri), plus `a1_stabilitate_split.csv` (10 seed-uri).
   - Discuție explicită: modele **explicative** (interpretabilitate, p-value, IC) vs **predictive** (MSE OOS, bias-variance trade-off, de ce alegerea `lambda.min` = cap de grilă înseamnă că CV-ul consideră optimal modelul cu pante zero).
   - `5.d` *(Random Forest / Gradient Boosting / SVR — opțional)* este explicat teoretic în script, **nerulat** (nu impune `randomForest`/`xgboost` și N = 56 pe train ar supraajusta masiv).
6. **Discuții și validarea rezultatelor (`6.a`, `6.b`, `6.c`)**
   - `6.a`: compararea cu **ipotezele inițiale** și cu **literatura** (tabel programatic „confirmă / infirmă” → `a1_validare_literatura.csv` și `a1_ipoteze_sinteza.csv`; detalii în `../LITERATURA.md` §4.7).
   - `6.b`: **convergențe și discrepanțe între econometrie (OLS) și ML** (litera oficială exactă 6.b din PDF).
   - `6.c`: **limitări** (date, metode, bias de măsurare — ex. *attenuation bias* din scorurile WGI — și endogeneitate) + **direcții viitoare** (inclusiv panel cu efecte fixe și lag X **doar ca propunere viitoare de cercetare**, nu ca livrabil estimat).

---

## Pachete R necesare pentru rulare

- **Obligatorii (toate instalate și testate):** `readr`, `dplyr`, `ggplot2`, `glmnet`, `lmtest`, `sandwich`, `car`.
- **Opțional (dacă e instalat, afișează un tabel suplimentar pe consolă):** `stargazer` (condiționat de `if (requireNamespace("stargazer", quietly = TRUE))` — afișează SE OLS implicit, lucru semnalat în comentariu).
- **Menționat doar în comentarii, nu necesar la rulare:** `tseries` (comparația de formulă Jarque–Bera).
- **NU sunt necesare și NU sunt încărcate de script:** `corrplot`, `caret`, `GGally`, `moments`, `modelsummary`, `tidymodels`, `randomForest`, `xgboost` (scriam vechiul README că ar fi necesare — nu sunt!). Niciun fișier `Rplots.pdf` nu se creează (graficele `ggplot` sunt asignate în obiecte `p_*` și trimise explicit lui `ggsave(plot = ...)`, iar `plot()` de bază este încadrat în `png()`/`dev.off()`).

### Cum se rulează (reproductibil 100%, fără `setwd()`)

```bash
Rscript Aplicatie1/script.R                  # din radacina proiectului
cd Aplicatie1 && Rscript script.R            # din folderul Aplicatie1
Rscript -e 'source("Aplicatie1/script.R")'   # prin source() din radacina
```

Funcția `gaseste_dir_script()` găsește automat folderul scriptului (`--file=` pentru `Rscript` sau `ofile` din `sys.frames()` pentru `source()`), deci funcționează și când e rulat dintr-un folder extern.

---

## Livrabile A1 (checklist actualizat)

- [x] Extrasul de date `date/a1_cross_section.csv` + dicționarul `date/DICTIONAR_DATE.md`
- [x] Literatura verificată și sintetizată în **[`../LITERATURA.md`](../LITERATURA.md)** (8 articole 2022–2026 + Baker & Wurgler 2006, APA 7 verificat Crossref, magnitudini din tabelele integrale la Chiang/Ma/Salisu, semne a priori, verdict „confirmă / infirmă”)
- [x] Scriptul A1 comentat și reproductibil (`Aplicatie1/script.R`, ASCII pur, fără `setwd()`, testat în toate modurile de rulare fără `Rplots.pdf`)
- [x] **10 grafice PNG** și **17 tabele CSV** exportate automat în `Aplicatie1/outputs/`:
  - **Cele 5 PNG originale (păstrate 100% identice byte-cu-byte):** `a1_hist_y_return.png`, `a1_scatter_polstab.png`, `a1_boxplot_y.png`, `a1_corr_heatmap.png`, `a1_residuals_m1.png`
  - **Cele 5 PNG noi:** `a1_qq_y_return.png`, `a1_cook_m2.png`, `a1_neliniaritate_m3.png`, `a1_cv_lasso.png`, `a1_comparatie_rmse_ml.png`
  - **Cele 5 CSV originale (păstrate 100% identice byte-cu-byte):** `a1_statistici.csv`, `a1_tabel_ols.csv`, `a1_tabel_ols_hc1.csv`, `a1_tabel_subesantioane.csv`, `a1_tabel_comparatie_ml.csv`
  - **Cele 12 CSV noi:** `a1_ipoteze_sinteza.csv`, `a1_diagnostice.csv`, `a1_efecte_marginale.csv`, `a1_teste_grupuri.csv`, `a1_robustete.csv`, `a1_scenariu_prognoza.csv`, `a1_coeficienti_ml.csv`, `a1_cv_ols.csv`, `a1_cv_comparatie.csv`, `a1_metrici_test.csv`, `a1_stabilitate_split.csv`, `a1_validare_literatura.csv`
- [ ] Integrarea rezultatelor în infograficul PDF final (`../infografic/`) — de făcut de echipă

---

## Concluzii empirice A1 (din rularea completă `script.R` pe `date/a1_cross_section.csv`, 80 țări, 2024)

> **Convenție obligatorie:** oriunde scriem `p` mai jos precizăm explicit **p OLS** (erori standard clasice) sau **p HC1** (erori standard robuste la heteroscedasticitate, `sandwich::vcovHC(..., type = "HC1")`).

### 1. „Gauss” și zgomotul agregat — două lucruri diferite

- **Randamentele NU sunt gaussiene:** `y_return` are medie **5,92%**, mediană **3,40%**, sd **20,34 pp**, minim **−31,38%** (Brazilia) și maxim **+73,82%** (Kenia), asimetrie (skewness) **1,02** și boltire (kurtosis) **5,22** (cozi groase). **Shapiro–Wilk** W = 0,9237, **p = 0,00014**; **Jarque–Bera** (`jarque_bera()`) = 30,27, **p = 2,68 × 10⁻⁷**. Abateri clare de la diagonală în QQ-plot la ambele capete.
- **Reziduurile OLS nu sunt gaussiene nici ele:** pe `m1` Shapiro **p = 0,00203** și JB = 10,78 (**p = 0,00457**); pe `m2` Shapiro **p = 0,00387** și JB = 8,79 (**p = 0,0123**).
- **Interpretare nuanțată (cheie pentru notă):** respingerea normalității **nu** dovedește „eficiență sau ineficiență a pieței” și **nu** infirmă ideea de zgomot agregat! Înseamnă că zgomotul financiar este **non-gaussian** (șocuri rare și mari, cozi groase — motivul pentru care Chiang (2022) folosește GED). Separat, testul de **imprevizibilitate** (ce urmează) arată că semnalele macro observabile nu prevăd bine variația cross-sectională.

### 2. OLS explică foarte puțin și niciun coeficient de interes nu e robust semnificativ

- **Modelul de bază `m1`** (`y_return ~ pol_stab + gdp_growth + inflation + gdp_pc`): R² = **7,77%** (**R² ajustat = 2,85%**), AIC = **713,55**.
  - Testul F global clasic: **p OLS = 0,1885** (nesemnificativ!). Testul Wald F global cu erori HC1: F = 2,476, **p HC1 = 0,0513**.
  - Coeficienți: `pol_stab` = **−4,32** (**p OLS = 0,247**, **p HC1 = 0,442**; SE HC1 = 5,58, IC 95% HC1 **[−15,43; +6,80]**), `gdp_growth` = +0,90 (**p OLS = 0,410**, **p HC1 = 0,355**), `gdp_pc` = −0,000045 (**p OLS = 0,630**, **p HC1 = 0,538**).
  - `inflation` = +0,088 (**p OLS = 0,348**, **p HC1 = 0,033**) — semn **pozitiv** (contra intuiției naive), aparent semnificativ doar cu SE HC1 → fragil, vezi mai jos.
- **Modelul `m2`** (cu `log_gdp_pc`, preferat ușor pentru scenariu): R² = **9,09%** (**R² ajustat = 4,24%**), **AIC = 712,40** (cu 1,15 puncte sub `m1` — diferență mică, dar în favoarea lui `m2`). Cele două modele (`gdp_pc` vs `log_gdp_pc`) sunt **nepreîncuibare**, deci le comparăm prin AIC (și nu prin `anova`, care cere cuibărire!).
  - Testul F global clasic: **p OLS = 0,1238** (nesemnificativ). **Wald F global robust HC1:** F = 2,134, **p HC1 = 0,0848** (semnificativ doar marginal la pragul de 10%).
  - Coeficienți: **`pol_stab` = −1,90 pp** per punct WGI (semn negativ, contrar semnului așteptat pozitiv; **p OLS = 0,658**, **p HC1 = 0,720**, SE HC1 = 5,27, **IC 95% HC1 [−12,40; +8,60]**); `gdp_growth` = +0,64 (**p OLS = 0,563**, **p HC1 = 0,488**); `log_gdp_pc` = −3,18 (**p OLS = 0,254**, **p HC1 = 0,217**); `inflation` = +0,082 (**p OLS = 0,380**, **p HC1 = 0,048**, IC 95% HC1 [+0,0009; +0,1624]).
  - **De ce „IC include 0” nu înseamnă „efect zero dovedit”:** intervalul [−12,40; +8,60] include atât efecte negative, cât și pozitive de până la 8–12 pp. Concluzia corectă este: *nu găsim dovezi de un efect liniar precis determinat* (putere statistică limitată la N = 80), **nu** că știm că efectul este zero.

### 3. Diagnosticele (ordinea Seminarului 7)

- **RESET (specificație liniară):** `m1` F = 0,180 (**p = 0,836**), `m2` F = 0,144 (**p = 0,866**) → **nu respingem liniaritatea**. Pe `m3` polinomial RESET dă p = 0,071, dar termenul pătrat este nesemnificativ (**p OLS = 0,257**, **p HC1 = 0,447**), iar AIC al lui `m3` este **713,00 > 712,40** (`anova(m2, m3)` clasic dă **p OLS = 0,257**). Log-log nu se poate aplica pe Y cu valori negative.
- **Cook (outlieri):** 9 țări depășesc pragul **4/n = 0,05**: **ARG, BGD, ISR, KEN, LBN, LKA, NGA, PAK, ZMB**; distanța maximă Cook este **1,19** (de peste 23 de ori pragul!). Nu le eliminăm automat, ci testăm sensibilitatea.
- **VIF (multicoliniaritate):** **fără probleme în `m1` și `m2`** — VIF maxim **1,54** în `m1` și **2,20** în `m2`. În `m3` necentrat VIF-ul urcă artificial la **262,9** (și 254,7 pătratul) doar din coliniaritatea matematică între `log_gdp_pc` și pătratul său → **centrarea** în `m3_c` coboară VIF-urile la **2,25 / 1,27** fără să schimbe deloc R², AIC sau fitted-urile. Pe interacțiune `m_inter` necentrat VIF-ul pe termeni ajunge la **820 / 792**, iar în `m_inter_c` centrat coboară la **≤ 2,49**.
- **Heteroscedasticitate → de ce HC1 este obligatoriu:** Breusch–Pagan **p = 0,000205** (`m1`) și **p = 5,09 × 10⁻⁵** (`m2`); testul **White** (formă completă cu pătrate și produse perechi, df = 14) **p = 0,00045** (`m1`) și **p = 1,79 × 10⁻⁴** (`m2`). Respingem ferm homoscedasticitatea → coeficienții OLS rămân estimații valide, dar **inferența clasică (p OLS) nu e de încredere**; raportăm HC1 și Wald F robust.
- **Autocorelare:** **NETESTAT — date cross-section** (Durbin–Watson nu se aplică țărilor).

### 4. Fragilitatea inflației și instabilitatea semnului `pol_stab` (robustețe, `a1_robustete.csv`)

- **Inflația parea semnificativă doar pe HC1 (p HC1 = 0,033 în `m1`, 0,048 în `m2`) din cauza Argentinei** (inflație **219,88%**, randament bursier nominal +26,8%):
  - Fără Argentina (`m1b`, N = 79): inflația trece la coeficient **negativ** (−0,099) și devine complet nesemnificativă (**p OLS = 0,729**, **p HC1 = 0,758**).
  - Fără Argentina (`m2b`, N = 79): inflație −0,136 (**p OLS = 0,634**, **p HC1 = 0,677**).
  - Fără cele **9 țări Cook** (`m2` pe 71 de țări): inflația are **p OLS = 0,777** și **p HC1 = 0,770**!
- **`pol_stab` nu devine semnificativ în NICIUN model de robustețe și își schimbă semnul:**
  - În baza `m1`/`m2`: −4,32 / −1,90 (p HC1 = 0,44 / 0,72);
  - Fără ARG: **−5,50** în `m1` (p OLS = 0,182, **p HC1 = 0,344**) și **−3,05** în `m2` (**p OLS = 0,501, p HC1 = 0,583**);
  - Fără cele 9 țări Cook: **+3,43** (**p OLS = 0,377, p HC1 = 0,407**);
  - Cu șomaj adăugat (`m2_unemp`, **N = 65**, adj R² = **1,20%**): `pol_stab` = **+6,14** (**p OLS = 0,162, p HC1 = 0,315**), iar `unemployment` = +0,43 (**p OLS = 0,410, p HC1 = 0,194**, nesemnificativ). (Pe acest sub-eșantion de 65 de țări inflația are p HC1 = 0,00065 — tot efect al dispersiei extreme cu Argentina prezentă.)
  - Pe `m2` fără Cook 9 apare `gdp_growth` marginal semnificativ pe HC1 (+1,68, **p OLS = 0,059, p HC1 = 0,041**), dar R² ajustat scade la **1,60%**.
- **Concluzie:** o singură țară (sau câteva țări cu șocuri extreme) manipulează coeficienții și chiar semnul relației — semn clar că nu există o relație structurală stabilă între nivelul WGI/ESI și randamentul anual.

### 5. Forma polinomială și centrarea (`m3` / `m3_c` — Seminarul 8)

- Coeficientul pătratului este **1,782** (p OLS = 0,257, p HC1 = 0,447) → neliniaritatea nu îmbunătățește modelul. În `m3` necentrat coeficientul lui `log_gdp_pc` (−37,53) este panta **la `log_gdp_pc = 0` (PIB = 1 USD!)**, deci nu se interpretează izolat.
- **Efectele marginale** $dY/d(\ln x) = \beta_4 + 2\beta_5 x$ calculate cu metoda delta (`efect_liniar()`, SE HC1) sunt **toate nesemnificative**: la Q1 **−5,89** (p HC1 = 0,216), la **medie −2,67** (p HC1 = 0,255 — egal cu coeficientul lui `log_gdp_pc_c` din `m3_c`!), la mediană −1,65 (p HC1 = 0,548), la Q3 **+1,05** (p HC1 = 0,848).
- Punctul de întoarcere estimat formal este $x^* \approx 10{,}53$ în log ≈ **37.410 USD** PIB pe locuitor, **dar ~70% din țări sunt sub el** și intervalul de încredere al curbei este foarte larg acolo — nu interpretăm punctul de întoarcere ca prag economic real (vezi `a1_neliniaritate_m3.png`).

### 6. Încrederea (ESI), EPU, dummy UE / Chow și interacțiunea

- **ESI** (`m_esi`, N = **26** = 25 UE + Turcia): corelație brută +0,24, dar în regresie coeficientul `esi` este **+0,028** (**p OLS = 0,971**, **p HC1 = 0,958**), R² ajustat **−5,67%**. +1 SD de ESI (5,62 puncte) schimbă randamentul estimat cu doar **+0,16 pp** față de o deviație standard a randamentelor de **12,96 pp** în sub-eșantion. RESET `m_esi` p = 0,262.
- **EPU** (`m_epu`, N = **19**): coeficientul `epu` este **+0,026** (**p OLS = 0,503**, **p HC1 = 0,385**), corelație brută +0,06, R² ajustat **4,0%**. Semnul punctual e pozitiv (opus așteptării negative), dar nesemnificativ — rezultatul nu oferă semnal negativ detectabil pentru EPU în 2024 pe cele 19 țări.
- **Dummy UE și testul Chow (`m_ue`, `m_ue_full`):**
  - Media brută a randamentului UE = **0,388%** vs non-UE = **8,580%** (diferență brută −8,19 pp).
  - Coeficientul `dummy_ue` în `m_ue` = **−2,64** (**p OLS = 0,629**, **p HC1 = 0,493**), R² ajustat = 3,25%.
  - **Chow clasic** (`anova(m2, m_ue_full)`, toate cele 5 restricții — intercept + 4 pante): F = 0,237, **p OLS = 0,945** (doar pantele: p OLS = 0,915).
  - **Wald robust HC1** (`linearHypothesis`): toate restricțiile F(5, 70) = 0,720, **p HC1 = 0,611** (doar pantele F(4, 70) = 0,843, **p HC1 = 0,502**) → **nu respingem egalitatea pantelor UE / non-UE**.
- **Interacțiunea `esi × pol_stab` (`m_inter` vs `m_inter_c`):**
  - Coeficientul interacțiunii = **+2,26** (**p OLS = 0,226**, **p HC1 = 0,156**) — identic în `m_inter` și `m_inter_c`. R² brut = 21,9%, dar **R² ajustat = −2,75%** (supraajustare la N = 26 cu 6 regresori!).
  - În `m_inter` necentrat, `coef(esi)` = **−1,25** este efectul ESI **numai la `pol_stab = 0`**, iar `coef(pol_stab)` = **−228,25** este efectul stabilității **numai la `esi = 0`** — valoare imposibilă pentru ESI (care e între **86,3 și 107,3** în date)!
  - În `m_inter_c` centrat, coeficientul lui `esi_c` (**−0,087**, p OLS = 0,908, **p HC1 = 0,850**) este efectul ESI **la media `pol_stab` (0,515)**. Efectele marginale ale ESI la Q1 / media / mediana / Q3 ale lui `pol_stab` sunt: **−0,65** (p HC1 = 0,32), **−0,09** (p HC1 = 0,85), **+0,16** (p HC1 = 0,73) și **+0,55** (p HC1 = 0,35) — semnul trece de la negativ la pozitiv, dar **toate sunt nesemnificative și mici ca mărime**.

### 7. Puterea predictivă out-of-sample: ML = naivul, iar OLS = noroc de split

- **Benchmark naiv (media trainului = 4,877%):** pe cei 24 de testați (media lor reală e **8,346%**, sd = **20,21**) obține **RMSE = 20,09**, **MAE = 13,53**.
- **Ridge = Lasso = Elastic Net = exact modelul naiv!** Pe splitul 70/30 toate trei au **RMSE = 20,09, MAE = 13,53, R² OOS vs media testului = −0,031 și R² OOS vs naiv = 0,000**.
  - **Mecanismul exact (verificat în `a1_coeficienti_ml.csv`):** pentru toate cele trei metode `lambda.min` (selectat de CV-ul intern al `glmnet`) cade **exact pe `max(lambda)`**, capătul maxim al grilei implicite! Penalizarea este atunci atât de puternică încât **toate pantele devin 0** și rămâne doar interceptul = media trainului (4,877%). Cu alte cuvinte, **propriul algoritm de cross-validation al ML decide că nicio variabilă explicativă nu merită folosită în predicție**.
- **De ce OLS (RMSE 19,33) pare că bate ML-ul pe testul 2024 — și de ce NU e așa:**
  - Pe acest singur split cu `set.seed(2024)`, `m_ols` dă **RMSE = 19,33**, **MAE = 13,23**, **R² OOS vs media testului = +0,045**, **R² OOS vs naiv = +0,074**. Dar în train, `m_ols` are **R² ajustat in-sample = −2,94%** (negativ chiar pe datele de antrenare!).
  - **CV OLS clasic 10-fold:** media RMSE-urilor pe fold (`mean(rmse_cv)`) = **20,41** (fold-urile variază de la ~10,8 la ~29,3).
  - **CV imbricat OOF** (fiecare model re-estimat, inclusiv `cv.glmnet` cu propriul `lambda.min` ales numai pe train-ul foldului, pe cele 10 fold-uri externe; metrici calculate pe vectorul complet al celor 80 de predicții out-of-fold):
    - **OLS:** RMSE OOF = **20,96**, MAE = 14,84, **R² OOF vs naiv OOF = −4,04%**;
    - **Ridge:** RMSE OOF = **20,52**, MAE = **14,55**, R² OOF vs naiv = **+0,28%** (o îmbunătățire de numai 0,03 pp față de naiv);
    - **Lasso:** RMSE OOF = **21,07** (R² vs naiv = −5,11%); **Elastic Net:** RMSE OOF = **20,92** (−3,58%);
    - **Naiv OOF** (media foldului de train): RMSE OOF = **20,55**, MAE = 14,83.
    → Pe toate cele 80 de țări, **niciun model nu bate naivul OOF în mod semnificativ/economic**; OLS este mai slab decât naivul!
  - **Stabilitatea pe 10 seed-uri de split 70/30** (`a1_stabilitate_split.csv`): RMSE-ul mediu al OLS este **23,60** (SD **4,61**, interval **18,84–31,74**), în timp ce naivul are medie **20,13** (SD **2,24**). **OLS bate naivul în doar 4 din 10 splituri (40%)**, iar splitul nostru canonic `seed = 2024` este **locul 2 din 10** după performanța OLS (dovadă clară de *selection luck*!).
- **De ce nu raportăm MAPE ca metrică de concluzie:** MAPE calculat este **101,63%** — **INVALID** pentru că `y_return` are valori negative și trece prin zero. În test, **7 din 24 de țări** au randament real cu modulul sub 5% și minimul lui `|y|` este **0,645%** — împărțirea erorii la valori atât de apropiate de zero produce valori explozive și haotice. Înlocuitorii corecți: **RMSE, MAE, R² OOS** și **R² ajustat** in-sample (PDF-ul cere „MAPE **sau** R² ajustat”).

### 8. Scenariul de prognoză pe `m2` — toate intervalele de încredere și predicție

Ipoteze: modelul `m2` estimat pe toate cele 80 de țări; `gdp_growth` (2,64%), `inflation` (2,87%) și `log_gdp_pc` (10,07) rămân la **medienele** eșantionului; comparăm `pol_stab` la mediana sa (**0,327**) cu **`pol_stab` +0,5 puncte WGI = 0,827**.

| Caz | `pol_stab` | Fit prezis (%) | IC 95% **medie OLS** (`confidence`) | IC 95% **medie HC1** (cu `vcovHC` și `qt`) | Interval 95% **predicție individuală** (`prediction`) |
|---|---|---|---|---|---|
| **Baseline** (toate X la mediane) | 0,327 | **4,318%** | **[−0,34; +8,97]** | **[+0,65; +7,99]** | **[−35,60; +44,24]** |
| **Scenariu** (`pol_stab` +0,5) | 0,827 | **3,368%** | **[−3,19; +9,93]** | **[−2,55; +9,29]** | **[−36,82; +43,55]** |

- **Verificarea extrapolării (cerută la oral):** valoarea scenariului `pol_stab` = **0,827** se află **strict în interiorul intervalului observat** în eșantion (**[−2,00; +1,26]**) și **82,5% dintre țări au deja `pol_stab` mai mic decât valoarea din scenariu** (pentru baseline, 50% sub mediană). Deci **nu este extrapolare**!
- **Interpretare:** o creștere cu jumătate de punct a stabilității politice reduce randamentul prezis cu doar 0,95 pp (din cauza coeficientului negativ −1,90), iar intervalele baseline și scenariu **se suprapun aproape total**. Diferența dintre intervalul de **medie** (lățime ~8–12 pp) și cel de **predicție individuală** (lățime ~80 pp!) arată că pentru o țară concretă, incertitudinea specifică (varianța rezidualului $\sigma^2 \approx 20^2$) este uriașă față de precizia estimării mediei grupului.

### 9. Verdictul final (formulare recomandată pentru infografic)

> „În 2024, pe un eșantion de 80 de țări, performanța bursieră anuală nu este explicată semnificativ și robust de stabilitatea politică WGI sau de controalele macroeconomice (R² = 7,8%–9,1%, R² ajustat = 2,9%–4,2%; coeficientul stabilității politice −1,90 pp în modelul cu log-PIB/locuitor are p OLS = 0,66 și p HC1 = 0,72). Nici proxy-urile specifice de încredere (ESI, 26 țări) sau de incertitudine (EPU, 19 țări) nu prezintă efecte semnificative. Modelele de regularizare ML (Ridge, Lasso, Elastic Net) aleg prin cross-validation penalizări maxime care reduc toate pantele la zero, reproducând exact benchmark-ul naiv (RMSE = 20,09), iar OLS bate media doar pe o minoritate de splituri (40% din seed-uri; medie multi-seed OLS 23,60 vs naiv 20,13). Randamentele și reziduurile resping normalitatea (Shapiro p < 0,004; cozi groase, kurtosis = 5,2). Rezultatele susțin **zgomotul agregat în sensul imprevizibilității**, dar cu o distribuție **non-gaussiană, leptocurtică** — consistent cu studiile recente care găsesc efecte mici ca R² (0,2%–6,6% la Chiang, 2022) și puternic eterogene între țări (Salisu et al., 2022; Wang, 2024).”

---

## Ce cere profesoara la literatură și la A1 (Seminarul 7 și Seminarul 8)

### Seminarul 7 („Tutorial proiect”)

1. **Literatura nu se rezumă la abstracte sau afirmații vagi de genul „studii arată că EPU afectează piața”.** Fiecare studiu citat trebuie prezentat cu:
   - **Datele:** cine (țări/firme/indici), câte (N), pe ce frecvență (lunar/zilnic/anual) și ce perioadă;
   - **Metoda:** modelul concret folosit (OLS cu FE, GARCH-GED, CCE panel, experiment natural/DiD, GARCH/Lewellen OOS etc.);
   - **Rezultatul și magnitudinea economică:** cât de mare e efectul (coeficient, procent, elasticitate) **și cât din variație explică** (R²!) — nu doar „semnificativ statistic”. Exemplul percutant pe care îl avem: la **Chiang (2022)** coeficientul EPU pentru SUA are **t = −48,97** (extrem de „semnificativ” statistic!), dar **R² = 2,1%** (iar pe toate cele 16 piețe R² e între **0,2% și 6,6%**) — semnificația statistică pe 380 de luni nu înseamnă putere de predicție!
2. **Semnele așteptate se scriu ÎNAINTE de a estima modelele**, pe baza teoriei și a literaturii — nu inventezi după aceea o poveste care să justifice semnul coeficientului obținut. În `LITERATURA.md` §3.4 am tabelul semnelor a priori (pozitiv pentru `pol_stab`, pozitiv pentru `esi`, negativ pentru `epu`, pozitiv pentru interacțiune), iar rezultatele le discutăm onest în §4 ca **confruntare** cu aceste așteptări.
3. **Verdictul față de fiecare studiu trebuie să fie explicit: „confirmă” sau „infirmă”** (cu nuanțe clare pe ce anume confirmi/infirmi și pe ce nu ai putut testa direct — de exemplu nu putem pretinde că am testat cauzalitatea lui Li et al. sau `NCSKEW` din Ma et al.). Tabelul complet e în `LITERATURA.md` §4.7 și în CSV-ul `a1_validare_literatura.csv`.
4. **Reguli de diagnostic OLS prezentate la Seminarul 7 (ordine strictă, folosită în `3.b` din script):**
   - **RESET** (`resettest`) înaintea multicoliniarității (formă funcțională greșită poate distorsiona tot);
   - **Distanța Cook** cu prag **4/n**, **fără eliminarea automată** a țărilor (explici de ce sunt extreme și testezi robustețea);
   - **VIF** pentru multicoliniaritate (prag orientativ 5 sau 10);
   - **Breusch–Pagan / White** pentru heteroscedasticitate → **erori robuste HC1 mereu** (`vcovHC`) și **Wald F robust** pentru semnificația globală (nu te baza doar pe F-ul OLS când BP/White resping homoscedasticitatea!);
   - **Shapiro–Wilk + Jarque–Bera + QQ-plot** pentru normalitatea reziduurilor;
   - **Fără Durbin–Watson pe cross-section** (scriem explicit „NETESTAT — cross-section”) și **fără MAPE ca metrică principală** când Y trece prin zero (raportăm RMSE, MAE, R² OOS, R² ajustat — PDF-ul cere MAPE **sau** R² ajustat).
5. **Prognoza:** se dau **ambele tipuri de intervale** (`interval = "confidence"` pentru media randamentului și `interval = "prediction"` pentru o țară individuală — și ideal și varianta HC1 pentru medie) și se **verifică explicit non-extrapolarea** (valoarea X propusă trebuie să fie în intervalul observat al datelor). Se compară RMSE-ul cu **`sd(y)`** și cu **modelul naiv (media trainului)** și se testează stabilitatea prin **CV** și mai multe seed-uri — nu ne lăsăm păcăliți de un singur split norocos.
6. **EXERCIȚIUL 4 din Seminarul 7 (important pentru temele de seminar / structura raportului!):** profesoara cere **„scrieți secțiunile 1 și 2 ale raportului (fără rezultate)”** — adică **(1) introducerea/fundamentarea teoretică + literatura cu semnele așteptate** și **(2) descrierea datelor/variabilelor și specificarea modelului empiric, fără să divulgi încă coeficienții, R²-ul sau testele**.
   - Secțiunile **§3.1–3.4** din `../LITERATURA.md` (context, golul de cercetare, tabelul variabilelor cu N non-NA, ecuațiile și semnele așteptate *ex ante*) sunt scrise intenționat **fără niciun rezultat estimat** — le puteți prelua aproape direct pentru acest exercițiu.

### Seminarul 8 (funcționale, dummy, interacțiuni și inferență pe grupuri)

- **Termeni de interacțiune:** dacă modelul conține $X_1 \cdot X_2$, coeficientul lui $X_1$ (`β_1`) este efectul lui $X_1$ **doar când $X_2 = 0$** — nu efectul mediu! Efectul marginal real este $\beta_1 + \beta_3 X_2$ și se testează cu **metoda delta** (folosind matricea de varianțe-covarianțe, la noi **HC1** prin `vcovHC`, plus distribuția t cu `df.residual`) — funcția noastră `efect_liniar()`. La `m_inter` necentrat, `esi` brut = −1,25 e la `pol_stab = 0`, iar `pol_stab` brut = −228,25 e la `esi = 0` (în afara oricărei date reale!). După **centrare pe medie** (`m_inter_c`), coeficientul lui `esi_c` = efectul la `pol_stab` mediu (−0,087, p HC1 = 0,850).
- **Centrarea nu schimbă modelul ajustat:** pentru polinom (`m3` → `m3_c`) și interacțiune (`m_inter` → `m_inter_c`), **R², fitted, reziduurile, AIC și coeficientul pătratului/interacțiunii (și SE/t/p ale acestuia din urmă!) rămân exact aceleași**; doar interceptul și coeficienții termenilor de ordin 1 se transformă, iar **VIF-ul coliniarității structurale scade dramatic** (263 → 2,25 la polinom; ~800 → ≤ 2,49 la interacțiune).
- **Două tipuri de VIF pe care le dă `car::vif` (întrebare capcană excelentă la oral):**
  - `car::vif(m_inter, type = "terms")` (implicit la modele cu `*`): dă **VIF clasic pe termeni** (coloanele matricii X din model, inclusiv coloana produsului `esi:pol_stab`), deci valori ~792–820 necentrat, care scad la ~2,5 centrat — măsoară coliniaritatea coloanelor individualizate ale matricii X.
  - `car::vif(m_inter, type = "predictor")`: grupează termenii derivati dintr-o aceeași variabilă predictor (ex. blocul `{esi, pol_stab, esi:pol_stab}`) și calculează **GVIF**; la `m_inter` blocul respectiv are **GVIF^(1/(2·Df)) = 1,34** (Df = 3) — măsoară cât de mult e dilatată varianța colectivă a întregului subspațiu. Testele cu Wald pe combinații liniare (metoda delta) nu depind de parametrizarea (centrarea) modelului — **aceasta e de ce efectele marginale calculate corect sunt invariante la centrare** (iar p-value-urile din `tidy` simplu pe coeficientul necentrat sunt pentru altă ipoteză: efectul la `pol_stab = 0` vs efectul la `pol_stab` mediu!).
- **Dummy-uri și diferențe de regim (Chow):** adăugarea unui dummy (`dummy_ue` în `m_ue`) testează doar **diferența de intercept** (pante comune). Pentru a testa dacă **și pantele** diferă între UE și non-UE faci modelul complet interacționat `m_ue_full` și compari prin **Chow (`anova` F clasic)** și **Wald robust F (`linearHypothesis` cu `vcov.`)**. La noi: diferența brută de medii e mare (0,39% vs 8,58%), dar nici interceptul ajustat (p OLS = 0,63 / p HC1 = 0,49), nici pantele nu diferă semnificativ (Chow p OLS = 0,94 / Wald HC1 p HC1 = 0,61).

---

## Întrebări probabile la verificarea orală individuală (30p) — cu răspunsuri ancorate în script

1. **De ce ați ales anul 2024, N = 80 și aceste proxy-uri? Ce faceți cu valorile lipsă?**
   - 2024 e ultimul an calendaristic complet la momentul colectării în World Bank, cu cea mai largă acoperire `CM.MKT.INDX.ZG` (80 țări, inclusiv România; `GFDD.OM.02` e înghețat la 2021). `pol_stab` = WGI `GOV_WGI_PV.EST` (scor −2,5…+2,5). ESI (26 țări) și EPU (19 țări) rămân **sub-eșantioane de robustețe** tocmai pentru a nu reduce modelul principal de la 80 la 19–26 țări. Șomajul (65 non-NA) e testat separat în `m2_unemp`; ratele dobânzii (30, respectiv **7** non-NA) sunt nefolosite din cauza acoperirii insuficiente. Niciodată nu completăm NA manual — filtrăm `!is.na(...)` și raportăm explicit N-ul fiecărui model.
2. **Ce înseamnă concret `pol_stab = −1,90` în `m2` și de ce nu spunem că „stabilitatea politică reduce randamentele”?**
   - Ceteris paribus (ținând fixe `gdp_growth`, `inflation`, `log_gdp_pc`), o creștere cu **1 punct WGI** a scorului de stabilitate politică este asociată cu o diferență estimată de **−1,90 puncte procentuale** în randamentul bursier anual. Dar SE HC1 = 5,27 → **p OLS = 0,658, p HC1 = 0,720**, iar IC 95% HC1 [−12,40; +8,60] include 0 și valori cu semne opuse; iar în alte specificații coeficientul trece la **+3,43** sau **+6,14**! Semnul punctual al unei estimări zgomotoase nu este o lege economică.
3. **Dacă OLS cu erori robuste HC1 dă aceiași coeficienți ca `summary(m2)`, atunci la ce ajută `vcovHC`?**
   - `vcovHC` **nu schimbă niciodată estimările β̂** (acelea vin din $\hat\beta = (X'X)^{-1}X'y$, aceeași formulă!). Schimbă doar **estimarea matricii de varianță-covarianță** $V(\hat\beta)$ — deci schimbă **erorile standard, statisticile t, p-value-urile, intervalele de încredere și testele Wald F**. La noi heteroscedasticitatea e respinsă puternic de BP (p = 5,09 × 10⁻⁵) și White (p = 1,79 × 10⁻⁴), deci SE OLS sunt inconsistente pentru varianță: de exemplu SE al lui `pol_stab` crește de la **4,28 (OLS) la 5,27 (HC1)** (p trece de la 0,658 la 0,720). În general HC1 poate crește sau micșora fiecare SE (la inflație în `m2` SE scade de la 0,0925 la 0,0405 — motiv pentru care p HC1 pare mic, dar se dovedește oricum fragil la outlieri!).
4. **De ce nu folosiți Durbin–Watson și de ce nu raportați MAPE = 101,6%?**
   - Durbin–Watson testează autocorelarea reziduurilor **în ordinea seriilor de timp**; la noi rândurile sunt țări dintr-un singur an, ordonate alfabetic — autocorelarea serială nu are sens, scriem explicit „NETESTAT”. MAPE împarte la `y_i` real, iar randamentul bursier poate fi negativ sau aproape de zero (min `|y|` = 0,65% în test, 7/24 țări cu `|y| < 5%`), deci MAPE = 101,63% e pur și simplu invalidă matematic/economic. PDF-ul cere „MAPE **sau** R² ajustat” → raportăm RMSE, MAE, R² OOS și R² ajustat.
5. **De ce aveți `mean(rmse_cv)` = 20,41 în CV-ul OLS, dar RMSE OOF pooled = 20,96 în tabelul CV imbricat? Sunt predicții diferite?**
   - **Predicțiile OLS sunt 100% identice!** CV-ul OLS clasic și CV-ul imbricat folosesc **exact același vector `folds`** (creat după `set.seed(2024)` în secțiunea 5.b a scriptului, toate cele 10 fold-uri având câte `n_obs_fold = 8` țări) și **exact aceeași formulă `form = y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc`** (formula lui `m2`/`m_ols`). Estimarea `lm()` fiind deterministă, vectorul celor 80 de predicții out-of-fold pentru OLS este identic în ambele blocuri (verificabil numeric: `sqrt(mean(rmse_cv^2))` = **20,96457** = `RMSE_OOF_10fold` al OLS din `a1_cv_comparatie.csv`).
   - Diferența **20,41 vs 20,96** vine **exclusiv din ordinul operațiilor de agregare** (inegalitatea lui Jensen pentru funcția concavă $\sqrt{\cdot}$): `mean(rmse_cv)` = $\frac{1}{10}\sum_{k=1}^{10}\sqrt{MSE_k} = 20{,}41255$ mediază rădăcinile erorilor medii pe fold (deci un fold „ușor” cu RMSE = 10,81 trage media în jos puternic), pe când RMSE-ul pooled OOF = $\sqrt{\frac{1}{10}\sum_{k=1}^{10} MSE_k}$ calculează media pătratelor tuturor celor 80 de erori individuale (penalizând mult mai tare fold-urile grele, cum e foldul 2 cu RMSE = 29,27), și prin Jensen $\overline{\sqrt{MSE_k}} \le \sqrt{\overline{MSE_k}}$ întotdeauna. La Ridge/Lasso/EN diferența față de `cv.glmnet$cvm` vine suplimentar din faptul că în CV-ul imbricat `lambda.min` se re-alege **strict pe foldul de train**, nu pe întregul train — evitând *data leakage*-ul hiperparametrului.
6. **De ce Ridge, Lasso și Elastic Net au exact aceleași RMSE, MAE și R² OOS pe test (20,09 / 13,53 / −0,031) și egale cu naivul?**
   - Pentru că la fiecare `cv.glmnet` valoarea optimă selectată de cross-validation intern este **`lambda.min = max(lambda)`** (capul maxim al grilei implicite). Cu o penalizare atât de mare, **toate coeficientele pantelor sunt 0**, iar interceptul nepenalizat este **media lui `y_train` = 4,877%** — identic cu predictorul naiv. ML-ul ne spune, în esență, că semnalul liniar este mai slab decât zgomotul introdus prin estimarea pantelor (bias zero prin pante zero > reducerea varianței prin fit OLS).
7. **Dar OLS are RMSE = 19,33 pe test, mai mic decât 20,09! De ce spuneți că nu bate naivul?**
   - Pentru că pe **un singur split** norocos (`seed = 2024`) OLS bate naivul cu 0,76 pp, dar dacă schimbăm seed-ul: **OLS bate naivul doar în 4 din 10 cazuri (40%)**, are RMSE mediu **23,60** (SD 4,61) față de **20,13** la naiv (SD 2,24), iar în CV imbricat OOF pe toate cele 80 de țări OLS are RMSE **20,96** vs naiv **20,55** (R² OOF vs naiv = −4,04%). Splitul `seed = 2024` este **locul 2 din 10** ca performanță OLS — noroc de împărțire, nu predictibilitate.
8. **Ce R² OOS raportați: 0,045 sau −0,031?**
   - Ambele sunt corecte pentru aceiași predictori, dar **față de referințe diferite** (și `script.R` le exportă în coloane separate în `a1_metrici_test.csv`): `0,045` este `1 − RSS_model/SST_test` (față de **media testului**, 8,35%, necunoscută în realitate pentru viitor), iar `−0,031` la naiv este `1 − MSE_naiv/SST_test` — de aceea și modelul naiv are R² = −0,031 față de media testului, pentru că prezice media trainului (4,88%), nu media testului (8,35%)! Față de **naivul istoric** (`R2_OOS_vs_naiv`), OLS are +0,074 pe acest split, iar naivul are exact 0 prin construcție. **Benchmark-ul corect de comparat e mereu media trainului**, nu media testului (care ar folosi informație din viitor — leakage).
9. **De ce centrarea schimbă VIF-ul de la 263 la 2,25 și de ce `esi` are alt coeficient în `m_inter` vs `m_inter_c`, dar interacțiunea rămâne +2,26 în ambele?**
   - Centrarea înlocuiește coloana $x$ cu $x - \bar x$ (și pătratul cu $(x - \bar x)^2$). Termenul pătrat centrat nu mai este aproape liniar dependent de termenul liniar (pentru valori mari pozitive ale lui $\ln x$, $x$ și $x^2$ sunt aproape proporționale; centrat, $x-\bar x$ are media 0 și $(x-\bar x)^2$ nu mai are componenta liniară mare). Schimbarea de bază transformă doar parametrizarea: un punct $(\hat\beta_0, \hat\beta_1, \hat\beta_2)$ și altul transformat definesc **exact același hiperplan** în date → R², fitted, reziduuri, AIC și **testul Wald t/F pe termenul de ordin 2 (pătrat) sau pe produsul de interacțiune** sunt identice. În schimb, coeficientul termenului de ordin 1 (`esi` sau `log_gdp_pc`) își schimbă sensul matematic: de la „efect la $Z = 0$” la „efect la $Z = \bar Z$”, iar p-value-ul lui trebuie comparat doar cu sensul lui nou!
10. **De ce `car::vif(m_inter, type = "predictor")` dă 1,34, iar `car::vif(m_inter, type = "terms")` dă ~800? Care e adevărul?**
    - Amândoi sunt corecți pentru **întrebări diferite**: `type = "terms"` verifică dacă **fiecare coeficient individual** (`pol_stab` separat, interacția separat) e estimat cu precizie (și nu e — SE-ul lui `pol_stab` necentrat e 176!); `type = "predictor"` verifică dacă **subspațiul liniar generat de toți predictorii derivați din `esi` și `pol_stab`** are redundanță globală. În plus, liniaritatea combinațiilor liniare $\beta_1 + \beta_3 s$ (efectele marginale cu metoda delta) este **invariantă** la parametrizare — de aceea credem rezultatul testelor de efecte marginale, nu interpretările izolate ale coeficienților individuali necentrați.
11. **Ce dovedește și ce NU dovedește normalitatea respinsă (Shapiro / Jarque–Bera)? Legătura cu random walk și EMH.**
    - Shapiro și JB resping **ipoteza că reziduurile / randamentele provin dintr-o distribuție normală Gauss**. **NU** testează random walk-ul în sens strict (testele pentru random walk sunt de tip *variance ratio* / autocorelare a randamentelor pe serie de timp, nu teste de normalitate!) și **NU** infirmă faptul că randamentele viitoare sunt imprevizibile (serii i.i.d. Student-t sau cu volatilitate stochastică sunt imprevizibile, dar non-gaussiene!). Prin urmare: **non-normalitate ≠ predictibilitate**, și **predictibilitate mică OOS + non-normalitate = zgomot non-gaussian**.
12. **Ce este *attenuation bias*-ul la `pol_stab` (WGI) și ce alt bias mai avem?**
    - Scorul WGI este o **percepție agregată** construită din multe surse (sondaje, evaluări experte), deci conține eroare de măsurare. Dacă $X_{\text{obs}} = X^* + \eta$ (măsurare cu zgomot independent), eroarea $\eta$ apare și în reziduu, dar e și corelată cu regresorul $X_{\text{obs}}$ → **endogeneitate de tip errors-in-variables** care **trage coeficientul OLS spre zero (attenuation bias)**. Alți biansi/limitări: **endogeneitate / cauzalitate inversă** (bursa anticipează și mișcă încrederea și stabilitatea percepută — Gaspar & Xu, 2025), **variabile omise, în special canalul valutar**: conform metadatelor oficiale World Bank, `CM.MKT.INDX.ZG` măsoară *"the U.S. dollar price change ... covered by the S&P BMI country indices"*, deci **randamentul este exprimat în USD, nu în monedă locală**, iar cursul de schimb față de USD lipsește din regresori (la Argentina, deprecierea pesului a erodat o mare parte din creșterea nominală locală a indicelui, astfel încât randamentul în USD a fost +26,8%, mult sub creșterea în pesos); lipsesc de asemenea evaluarea P/E și ratele reale ale dobânzii, **eșantion de doar un an** (efectul unui an particular cu șocuri idiosincratice), **selecție de țări cu date bursiere disponibile** (80 de țări, nu toate economiile lumii) și **proxy-ul ESI măsoară încrederea economică, nu strict sentimentul investitorilor bursieri**.

<!-- Note tehnice de verificare internă (pentru echipă, nu necesar de pus in infografic):
- Non-regresie fata de versiunea originala: cele 5 CSV si cele 5 PNG vechi sunt produse cu exact aceleasi apeluri R si sunt identice byte-cu-byte (verificat cu cmp/diff dupa rulare).
- Ordinea RNG pastrata strict: set.seed(2024) la splitul 2.d -> set.seed(2024) la cv.glmnet (Ridge, Lasso, EN in aceasta ordine) -> set.seed(2024) la folds pentru CV-ul OLS clasic (k = 10). Blocurile noi cu RNG (CV imbricat OOF, multi-seed) ruleaza DUPA si isi salveaza/restaureaza .Random.seed.
-->

