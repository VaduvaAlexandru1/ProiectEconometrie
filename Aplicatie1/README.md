# Aplicația 1 — Regresie pe date transversale + introducere în ML

## Scop

Explicăm **de ce diferă performanța bursieră între țări** într-un singur an (ex. **2024**, sau ultimul an cu date complete), folosind încrederea investitorilor, riscul politic și controale macroeconomice. Apoi comparăm modelul econometric clasic (OLS) cu modele de regularizare ML, pentru a evidenția diferența dintre **scopul explicativ** și **scopul predictiv**.

---

## Decizii de eșantion (fixate pentru claritate)

- **Unitate de analiză:** **țară** (80 țări în 2024, din `date/a1_cross_section.csv`) — coerent cu sursele macro (World Bank, WGI, EPU).
- **Perioadă:** un singur an (**2024**; dacă există goluri semnificative în World Bank, folosim **2023** și documentăm decizia; opțional menționăm robustețe cu media pe 2–3 ani).
- **Sub-eșantion EPU:** cum EPU (`policyuncertainty.com`) acoperă doar ~21 țări, îl includem fie ca **analiză de robustețe** separată, fie documentăm clar intersecția de țări.
- **Evaluare în afara eșantionului:** split **train / test (70/30)** + **k-fold cross-validation** *(important pentru că la N = 80 setul de testare are ~24 de țări, deci un singur split poate fi instabil)*.

---

## Variabile și surse

| Tip | Variabilă | Sursă / Cod | Status |
|---|---|---|---|
| **Y** | Randament anual indice bursier (% YoY) | World Bank `CM.MKT.INDX.ZG` | ✅ verificat *(include ROU; `GFDD.OM.02` e înghețat la 2021)* |
| **X interes** | Stabilitate politică (WGI) | World Bank `GOV_WGI_PV.EST` | ✅ verificat *(cod vechi: `GV.POLI.ST.ES`, depășit)* |
| **X interes** | Încredere consumatori / ESI | Eurostat `ei_bssi_m_r2` | ✅ verificat (25 țări UE + Turcia în A1; LVA/MLT lipsă) |
| **X interes** | Incertitudine politică economică (EPU) | `policyuncertainty.com` (`All_Country_Data.xlsx`) | ✅ ~21 țări (robustețe) |
| **Control** | Creștere PIB (% anual) | World Bank `NY.GDP.MKTP.KD.ZG` | ✅ verificat |
| **Control** | Inflație (% anual, CPI) | World Bank `FP.CPI.TOTL.ZG` | ✅ verificat |
| **Control** | Șomaj (% total) | World Bank `SL.UEM.TOTL.NE.ZS` | ✅ verificat |
| **Control** | PIB / locuitor (USD) | World Bank `NY.GDP.PCAP.CD` | ✅ verificat |
| **Control** | Rata dobânzii (%) | Eurostat `irt_st_m` + World Bank `FR.INR.LEND` | ✅ parțial (acoperire limitată) |
| **Dummy** | Regiune / UE vs non-UE, an electoral | Construit în script R | ✅ `dummy_ue` creat în script (26 țări UE în eșantion) |

*Transformări documentate:* logaritmare (unde are sens economic, ex. `log(PIB/locuitor)`), standardizare (z-score) pentru Ridge/Lasso/Elastic Net, tratarea explicită a valorilor lipsă și a outlierilor.

---

## Cerințele oficiale din PDF și pașii în R

Toate cele **6 secțiuni** cerute de [cerinte econoemtrie 2026-2027.pdf](../cerinte%20econoemtrie%202026-2027.pdf):

1. **Fundamentare teoretică și contextualizare**
   - 5–10 articole științifice recente (**ultimii 5 ani**) pe legătura dintre încredere, risc politic/EPU și performanța bursieră.
   - Traducerea relațiilor teoretice în ecuația empirică și motivarea extinderii cu ML.
2. **Analiza exploratorie a datelor (EDA)**
   - Descrierea variabilelor (definiții, unități, surse, periodicitate).
   - Statistici descriptive, histograme, boxplot-uri (valori extreme), matrice de corelații (`corrplot`).
   - Documentarea tuturor transformărilor aplicate.
   - **Split train/test (70/30)** + **diagnostic „Gauss”** (Jarque–Bera, Shapiro–Wilk pe randamente și reziduuri; discuție scurtă random walk / EMH).
   - *(Opțional)* PCA sau clustering (K-Means / ierarhic).
3. **Modelare econometrică clasică (OLS)**
   - Estimare modele de regresie multiplă (`lm()`) + interpretare economică a coeficienților.
   - Validare: semnificația parametrilor (t, F), R² ajustat, heteroscedasticitate (`lmtest::bptest`), multicoliniaritate (`car::vif`), normalitatea reziduurilor (`shapiro.test`, `moments::jarque.test`).
   - Corecții: erori standard robuste (`sandwich::vcovHC` + `lmtest::coeftest`).
   - Alegerea modelului optim + evaluare pe setul de test: **RMSE, MAE, MAPE, R²** (out-of-sample).
4. **Extinderea modelului și scenariu de prognoză**
   - Formă funcțională alternativă (log-log / polinomială), variabile dummy și termeni de interacțiune (ex. *încredere × stabilitate politică*).
   - Evidențierea beneficiilor transformărilor + **1 scenariu concret de prognoză** pe modelul optim (cu ipotezele de lucru explicate clar).
5. **Regularizare și integrarea tehnicilor ML**
   - **Ridge, Lasso și Elastic Net** (`glmnet` cu `cv.glmnet`).
   - Tabel comparativ: **model econometric optim vs Ridge vs Lasso vs Elastic Net** (RMSE, MAE, R² ajustat).
   - Discuție explicită: modele **explicative** (interpretabilitatea coeficienților, inferență) vs modele **predictive** (acuratețe out-of-sample, reducerea varianței).
   - *(Opțional)* Random Forest / Gradient Boosting / SVR.
6. **Discuții și validarea rezultatelor**
   - Compararea rezultatelor cu ipotezele inițiale și cu literatura recentă.
   - Convergențe și discrepanțe între OLS și ML.
   - Limitări (N mic, proxy de emoție, endogeneitate) și direcții viitoare de cercetare.

---

## Rezultat așteptat (legat de tema proiectului)

- Dacă încrederea / stabilitatea politică au coeficienți semnificativi și cu semn economic plauzibil → argument pentru componenta de **semnal**.
- Partea importantă din variație rămasă neexplicată → argument pentru **zgomot agregat** (pattern emergent, nu doar sentiment/politică).

---

## Pachete R necesare

`dplyr`, `tidyr`, `readr`, `ggplot2`, `corrplot`, `lmtest`, `sandwich`, `car`, `glmnet`, `caret` *(sau `tidymodels`)*, `moments`, `tseries`, `modelsummary` *(sau `stargazer`)*; opțional: `randomForest`, `xgboost`.

---

## Livrabile A1 (checklist)

- [x] Extrasul de date `date/a1_cross_section.csv` + documentarea surselor în `date/DICTIONAR_DATE.md`
- [x] Secțiunea A1 din scriptul R, comentată și complet reproductibilă (rulează din orice working directory)
- [x] Grafice PNG și tabele în `outputs/` (EDA, corelații, diagnostic reziduuri, comparație OLS vs ML, scenariu prognoză) — 5 PNG + 4 CSV-uri (`a1_tabel_ols.csv`, `a1_tabel_ols_hc1.csv`, `a1_tabel_subesantioane.csv`, `a1_tabel_comparatie_ml.csv`) + `a1_statistici.csv`
- [ ] Secțiunea A1 integrată în infograficul PDF final

### Ce trebuie să putem explica la verificarea orală (30p)
- De ce am ales variabilele, transformările și anul de referință;
- Cum interpretăm fiecare coeficient și testele de validare (BP, VIF, Jarque–Bera);
- De ce Ridge/Lasso pot avea RMSE diferit față de OLS și ce pierdem/câștigăm (interpretabilitate vs bias-variance trade-off);
- De ce la N = 80 adăugăm k-fold CV pe lângă splitul 70/30.

---

## Concluzii A1 (după analiza pe datele din `date/a1_cross_section.csv`)

**Rezultate empirice (80 țări, 2024):**
- **Randamentele nu sunt Gauss-iene**: histogramă asimetrică, coadă lungă (de la −31% Brazilia la +74% Kenya), QQ-plot cu abateri la capete; Shapiro–Wilk pe randamente p = 0,0001, Jarque–Bera p < 0,001; pe reziduuri Shapiro p = 0,002 și Jarque–Bera p = 0,005 → cozi groase.
- **OLS explică foarte puțin**: în modelul de bază m1, R² = 7,8% (ajustat 2,9%), niciun coeficient semnificativ, test F p = 0,19; `pol_stab` are semn negativ (−4,3) dar p = 0,25 → nu susținem că riscul politic mișcă randamentele. Modelul m2 (log pe PIB/locuitor) e ușor preferat de AIC (712,4 vs 713,6): R² = 9,1% (ajustat 4,2%), F p = 0,12; rămâne modelul folosit pentru scenariul de prognoză.
- **Forma polinomială nu ajută**: m3 (log PIB/locuitor + pătratul lui) are R² = 10,7% (ajustat 4,6%), dar AIC = 713,0 > 712,4 (m2), iar termenul pătratic nu e semnificativ (p = 0,26; test F m2 vs m3 p = 0,26) → neliniaritatea nu îmbunătățește modelul. Log-log pe Y nu e posibil, fiindcă randamentele au valori negative.
- **Diagnostice**: heteroscedasticitate (Breusch–Pagan p = 0,0002 → erori HC1), fără multicoliniaritate (VIF < 1,6), reziduuri nenormale.
- **Fragilitate demonstrată**: cu erori robuste HC1 inflația părea semnificativă în m1 (p = 0,033); la eliminarea Argentinei devine nesemnificativă (m1 fără ARG: p = 0,76; m2 fără ARG: p = 0,68) → un singur outlier schimba concluzia.
- **Putere predictivă nulă**: test RMSE = 19,3 vs σ ≈ 20,3; 10-fold CV RMSE mediu = 20,4 (fold-uri între 10,8 și 29,3). Lasso aduce toți coeficienții la 0; Ridge/Lasso/Elastic Net au RMSE ≈ 20,1, MAE ≈ 13,5 și R² out-of-sample ≈ −0,03, deci nu bat OLS (RMSE 19,3; MAE 13,2; R² = 0,045).
- **Sub-eșantioane de încredere** (variabilele care definesc tema):
  - **ESI** (26 țări cu date ESI: 25 UE + Turcia): corelație +0,24, dar coeficient 0,028 (p = 0,97), R² ajustat −5,7% → zero putere explicativă;
  - **EPU** (19 țări): corelație +0,06 (contrar semnului așteptat), coeficient 0,026 (p = 0,50), R² ajustat 4% → nimic;
  - nici încrederea (ESI), nici incertitudinea (EPU) nu schimbă concluzia: rezultatul de zgomot e robust și aici (N mic → „nu găsim dovezi de semnal", nu „am dovedit absența").
- **Dummy UE și interacțiune**: dummy UE = −2.64 (p = 0.63) → fără diferență semnificativă UE vs non-UE; interacțiunea `esi × pol_stab` = 2.26 (p = 0.23; HC1: 0.16), R² ajustat −2.7% → efectul încrederii nu depinde semnificativ de stabilitatea politică.
- **Metrici pe setul de test**: MAPE = 101,6% (instabilă — Y are valori negative și aproape de 0, deci se interpretează cu prudență), R² out-of-sample = 0,045.
- **Scenariu de prognoză (m2, la mediane)**: randament prezis 4,3% (IC 95%: −0,3…9,0); cu `pol_stab` +0,5 puncte → 3,4% (−3,2…9,9), deci efectul nu e semnificativ (coeficientul `pol_stab` e negativ).

**Interpretare (semnal vs zgomot):** variația randamentelor între țări e dominată de componenta neexplicată; semnalele macro observabile explică sub o zecime, iar modelele ML nu găsesc structură previzibilă. Rezultatul susține **ipoteza zgomotului agregat**, nu pe cea de semnal puternic.

**Limite:** N = 80 și un singur an (putere mică), model liniar, proxy-uri pentru încredere (ESI doar UE, EPU 19 țări, dobânda aproape inutilizabilă), posibilă endogeneitate și variabile omise (evaluare, compoziție sectorială, curs valutar, șocuri globale).

**Formulare pentru infografic:**
> „În 2024, randamentul bursier al celor 80 de țări nu e explicat semnificativ de stabilitatea politică sau de controalele macro (R² ≈ 8%). Regularizarea (Ridge/Lasso/Elastic Net) nu îmbunătățește predicția față de medie (RMSE ≈ 20 ≈ σ), iar distribuția randamentelor are cozi mai groase decât Gauss. Rezultatele sunt consistente cu ipoteza zgomotului agregat; diferențele între țări rămân în mare parte neexplicate de semnalele observabile."
