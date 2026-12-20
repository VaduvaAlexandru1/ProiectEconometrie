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
| **X interes** | Încredere consumatori / ESI | Eurostat `ei_bssi_m_r2` | ✅ verificat (doar țări UE) |
| **X interes** | Incertitudine politică economică (EPU) | `policyuncertainty.com` (`All_Country_Data.xlsx`) | ✅ ~21 țări (robustețe) |
| **Control** | Creștere PIB (% anual) | World Bank `NY.GDP.MKTP.KD.ZG` | ✅ verificat |
| **Control** | Inflație (% anual, CPI) | World Bank `FP.CPI.TOTL.ZG` | ✅ verificat |
| **Control** | Șomaj (% total) | World Bank `SL.UEM.TOTL.NE.ZS` | ✅ verificat |
| **Control** | PIB / locuitor (USD) | World Bank `NY.GDP.PCAP.CD` | ✅ verificat |
| **Control** | Rata dobânzii (%) | Eurostat `irt_st_m` + World Bank `FR.INR.LEND` | ✅ parțial (acoperire limitată) |
| **Dummy** | Regiune / UE vs non-UE, an electoral | Construit în script R | ⬜ de creat |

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
   - Alegerea modelului optim + evaluare pe setul de test: **RMSE, MAE, MAPE, R² ajustat**.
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

- [ ] Extrasul de date `date/a1_cross_section.csv` + documentarea surselor în `date/DICTIONAR_DATE.md`
- [ ] Secțiunea A1 din scriptul R, comentată și complet reproductibilă
- [ ] Grafice PNG și tabele în `outputs/` (EDA, corelații, diagnostic reziduuri, comparație OLS vs ML, scenariu prognoză)
- [ ] Secțiunea A1 integrată în infograficul PDF final

### Ce trebuie să putem explica la verificarea orală (30p)
- De ce am ales variabilele, transformările și anul de referință;
- Cum interpretăm fiecare coeficient și testele de validare (BP, VIF, Jarque–Bera);
- De ce Ridge/Lasso pot avea RMSE diferit față de OLS și ce pierdem/câștigăm (interpretabilitate vs bias-variance trade-off);
- De ce la N = 80 adăugăm k-fold CV pe lângă splitul 70/30.

---

## Concluzii A1 (după analiza pe datele din `date/a1_cross_section.csv`)

**Rezultate empirice (80 țări, 2024):**
- **Randamentele nu sunt Gauss-iene**: histogramă asimetrică, coadă lungă (de la −31% Brazilia la +74% Kenya), QQ-plot cu abateri la capete, Shapiro–Wilk pe reziduuri p = 0.002 → cozi groase.
- **OLS explică foarte puțin**: R² = 7.8% (ajustat 2.9%), niciun coeficient semnificativ, test F p = 0.19. `pol_stab` are semn negativ (−4.3) dar p = 0.25 → nu susținem că riscul politic mișcă randamentele.
- **Diagnostice**: heteroscedasticitate (Breusch–Pagan p = 0.0002 → erori HC1), fără multicoliniaritate (VIF < 1.6), reziduuri nenormale.
- **Fragilitate demonstrată**: cu erori robuste inflația părea semnificativă (p = 0.03), dar la eliminarea Argentinei devine nesemnificativă (p = 0.76) → un singur outlier schimba concluzia.
- **Putere predictivă nulă**: test RMSE = 19.3 vs σ ≈ 20.3; 10-fold CV RMSE mediu = 20.4 (fold-uri între 10.8 și 29.3). Lasso aduce toți coeficienții la 0; Ridge/Lasso/Elastic Net (RMSE ≈ 20.1) nu bat OLS semnificativ.
- **Sub-eșantioane de încredere** (variabilele care definesc tema):
  - **ESI** (26 țări UE): corelație +0.24, dar coeficient 0.028 (p = 0.97), R² ajustat −5.7% → zero putere explicativă;
  - **EPU** (19 țări): corelație +0.06 (contrar semnului așteptat), coeficient 0.026 (p = 0.50), R² ajustat 4% → nimic;
  - nici încrederea (ESI), nici incertitudinea (EPU) nu schimbă concluzia: rezultatul de zgomot e robust și aici (N mic → „nu găsim dovezi de semnal", nu „am dovedit absența").
- **Dummy UE și interacțiune**: dummy UE = −2.64 (p = 0.63) → fără diferență semnificativă UE vs non-UE; interacțiunea `esi × pol_stab` = 2.26 (p = 0.23; HC1: 0.16), R² ajustat −2.7% → efectul încrederii nu depinde semnificativ de stabilitatea politică.
- **Metrici pe setul de test**: MAPE = 101.6% (instabilă — Y are valori negative și aproape de 0, deci se interpretează cu prudență), R² out-of-sample = 0.045.

**Interpretare (semnal vs zgomot):** variația randamentelor între țări e dominată de componenta neexplicată; semnalele macro observabile explică sub o zecime, iar modelele ML nu găsesc structură previzibilă. Rezultatul susține **ipoteza zgomotului agregat**, nu pe cea de semnal puternic.

**Limite:** N = 80 și un singur an (putere mică), model liniar, proxy-uri pentru încredere (ESI doar UE, EPU 19 țări, dobânda aproape inutilizabilă), posibilă endogeneitate și variabile omise (evaluare, compoziție sectorială, curs valutar, șocuri globale).

**Formulare pentru infografic:**
> „În 2024, randamentul bursier al celor 80 de țări nu e explicat semnificativ de stabilitatea politică sau de controalele macro (R² ≈ 8%). Regularizarea (Ridge/Lasso/Elastic Net) nu îmbunătățește predicția față de medie (RMSE ≈ 20 ≈ σ), iar distribuția randamentelor are cozi mai groase decât Gauss. Rezultatele sunt consistente cu ipoteza zgomotului agregat; diferențele între țări rămân în mare parte neexplicate de semnalele observabile."
