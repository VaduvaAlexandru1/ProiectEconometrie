# Aplicația 2 — Model de regresie pe date de tip panel

## Scop

Analizăm **evoluția în timp, în aceeași țară**, a relației dintre performanța bursieră, încrederea investitorilor și riscul politic. Panelul rezolvă două limitări majore ale Aplicației 1:
1. **caracteristicile fixe ale fiecărei țări** (absorbite de efectele fixe de țară — *entity FE*);
2. **șocurile globale comune** (ex. COVID-19 în 2020, inflația / războiul în 2022, absorbite de efectele fixe de timp — *time FE*).

---

## Structura panelului

- **Unități (i):** aceleași 78 țări ca în A1, panel echilibrat 2015–2024 = 780 obs. (`date/a2_panel.csv`); sub-eșantion documentat dacă se include EPU/ESI.
- **Timp (t):** **2015–2024** (10 ani; alternativ **2014–2023** dacă 2024 are goluri majore în World Bank).
- **Observații:** **780 observații** (78 țări × 10 ani, panel echilibrat — verificat și documentat explicit).

---

## Variabile și transformări

| Tip | Variabilă | Sursă / Cod | Status |
|---|---|---|---|
| **Y** | Randament anual indice bursier (% YoY) | World Bank `CM.MKT.INDX.ZG` | ✅ verificat (include ROU; `GFDD.OM.02` e înghețat la 2021) |
| **X interes** | Stabilitate politică (WGI) | World Bank `GOV_WGI_PV.EST` | ✅ verificat *(codul vechi `GV.POLI.ST.ES` e depășit)* |
| **X interes** | Încredere consumatori / ESI | Eurostat `ei_bssi_m_r2` | ✅ verificat — 25 țări UE + Turcia în eșantion |
| **X interes** | Incertitudine politică economică (EPU) | `policyuncertainty.com` (`All_Country_Data.xlsx`) | ✅ ~21 țări (robustețe) |
| **Control** | Creștere PIB (% anual) | World Bank `NY.GDP.MKTP.KD.ZG` | ✅ verificat |
| **Control** | Inflație (% anual, CPI) | World Bank `FP.CPI.TOTL.ZG` | ✅ verificat |
| **Control** | Șomaj (% total) | World Bank `SL.UEM.TOTL.NE.ZS` | ✅ verificat |
| **Control** | PIB / locuitor (USD) | World Bank `NY.GDP.PCAP.CD` | ✅ verificat |
| **Control** | Rata dobânzii (%) | Eurostat `irt_st_m` + World Bank `FR.INR.LEND` | ✅ parțial (acoperire limitată; opțional) |
| **Transformări** | Logaritmare, standardizare, **X lăgat (`lag 1`, t−1)** | Calculat reproductibil în script R | ⬜ de implementat |

> **De ce `X lăgat (t−1)`?** Pentru a reduce riscul de **cauzalitate inversă / endogeneitate** (încrederea și randamentul se pot influența reciproc în același an).

---

## Cerințele oficiale din PDF și pașii în R

Toate cele **6 specificații** cerute de [cerinte econoemtrie 2026-2027.pdf](../cerinte%20econoemtrie%202026-2027.pdf):

1. **Configurarea setului de date panel**
   - Structură lungă `i × t` (`plm::pdata.frame`).
   - Verificare echilibru (`is.pbalanced()`), duplicate, valori lipsă pe țară/an, statistici descriptive (*between* vs *within*).
2. **Definirea modelului și specificarea variabilelor**
   - Ecuația panel (cu indicii `i` și `t`, efect de țară `α_i`, efect de timp `λ_t`, eroare `ε_{it}`).
   - Justificare economică pentru fiecare variabilă și transformare (inclusiv `lag 1` ca robustețe).
3. **Testarea alegerii modelului: Pooled OLS vs RE vs FE**
   - **Test F pentru efecte individuale** (`plm::pFtest`: FE vs Pooled OLS).
   - **Test Breusch–Pagan LM** (`plm::plmtest`: RE vs Pooled OLS).
   - **Test Hausman** (`plm::phtest`: **FE vs RE** — respingerea H₀ indică folosirea FE).
4. **Estimarea modelului adecvat**
   - Estimare model ales (așteptat: **FE cu efecte fixe de țară și de timp**, *two-ways*, folosind `plm(..., effect = "twoways", model = "within")`).
   - **Erori standard clusterizate pe țară** (`vcovHC` / `clubSandwich::vcovCR`), pentru robustețe la heteroscedasticitate și autocorelare în interiorul țării.
   - *(Opțional)* Teste pe reziduuri: heteroscedasticitate (`lmtest::bptest`), autocorelare serială (`plm::pbgtest`), dependență transversală (`plm::pcdtest`), normalitate.
   - *(Opțional)* Scenariu de prognoză (*what-if* pe modificarea încrederii sau a stabilității politice).
5. **Interpretarea econometrică și economică**
   - Interpretarea corectă a coeficienților **within** (ce se schimbă în *aceeași* țară când X crește cu 1 unitate, menținând restul constant).
   - Semn, magnitudine economică, semnificație statistică, R² *within* și testarea ipotezelor.
   - Comparație clară **FE vs RE vs Pooled OLS** într-un singur tabel (`modelsummary` / `stargazer`).
6. **Secțiune de discuții și validare cu literatura**
   - Compararea rezultatelor cu ipotezele inițiale, cu **Aplicația 1** și cu literatura recentă (ultimii 5 ani).
   - Separarea dintre *efectul de țară* și *efectul de moment* + argumentul „semnal vs zgomot agregat”.
   - Limitări (endogeneitate reziduală, T = 10 ani scurt, proxy pentru sentiment) și direcții viitoare (ex. panel dinamic GMM, date lunare/trimestriale).

---

## Pachete R necesare

`plm`, `lmtest`, `sandwich`, `clubSandwich`, `dplyr`, `tidyr`, `readr`, `ggplot2`, `modelsummary` *(sau `stargazer`)*.

---

## Livrabile A2 (checklist)

- [ ] Extrasul panel lung `date/a2_panel.csv` + documentarea în `date/DICTIONAR_DATE.md`
- [ ] Secțiunea A2 din scriptul R, comentată și complet reproductibilă
- [ ] Grafice PNG (evoluție în timp, comparație *between* vs *within*) și tabel comparativ Pooled / RE / FE în `outputs/`
- [ ] Secțiunea A2 integrată în infograficul PDF final

### Ce trebuie să putem explica la verificarea orală (30p)
- Diferența dintre interpretarea *cross-sectional* (A1) și *within* (A2);
- Ce spune concret **testul Hausman** și **testul Breusch–Pagan LM** (ipoteza nulă H₀ și decizia);
- Ce absorb **efectele fixe de țară** vs **efectele fixe de timp**;
- De ce folosim **erori clusterizate pe țară** și **X lăgat (`lag 1`)**.
