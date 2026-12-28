# Plan concret proiect Econometrie 2026–2027

**Tema:** Determinanți ai performanței bursiere: încrederea investitorilor, riscul politic și pattern-uri emergente

**Ideea centrală:** Testăm empiric dacă performanța pieței bursiere este influențată de **încrederea investitorilor** și de **riscul politic** (*semnal*), sau se comportă preponderent ca **zgomot agregat** (mulți investitori → distribuție apropiată de Gauss / random walk). Răspundem prin două tăieturi complementare asupra datelor: **A1 (între țări)** și **A2 (în timp, în aceeași țară)**.

---

## 1. Povestea unitară (A1 vs A2)

| Aplicație | Întrebare | Dimensiune | Metode cheie |
|---|---|---|---|
| **A1** ([Aplicatie1/README.md](Aplicatie1/README.md)) | De ce diferă performanța bursieră *între țări* într-un singur an? | Cross-section (80 țări, 2024) | EDA, diagnostic Gauss, OLS + erori robuste, train/test + k-fold CV, log/interacțiuni/scenariu, Ridge/Lasso/Elastic Net |
| **A2** ([Aplicatie2/README.md](Aplicatie2/README.md)) | Ce se întâmplă în timp *în aceeași țară* când încrederea sau riscul politic se schimbă? | Panel (78 țări × 2015–2024 = 780 obs.) | `plm`, BP-LM, Hausman, FE țară + timp, erori clusterizate pe țară, lag pe X |

Aceleași variabile de bază, dar **structuri de date, metode și interpretări diferite** → zero copy-paste între secțiuni.

---

## 2. Planul de execuție în 5 etape

### Etapa 1 — Fixarea eșantionului și verificarea surselor (0,5–1 zi)
- [x] **Unitatea de analiză:** țară — eșantionul real construit: **80 țări** în A1 (2024) și **78 țări** în panelul A2 (2015–2024).
- [x] **Fereastra temporală:** A1 = **2024**; A2 = **2015–2024**.
- [x] Verificarea surselor (20 dec 2026): **ESI** ✅ Eurostat `ei_bssi_m_r2`; **rata dobânzii UE** ✅ Eurostat `irt_st_m`; **indicele BET** nu mai e necesar — Y vine din `CM.MKT.INDX.ZG` (include ROU).
- [x] Confirmarea instalării locale **R / RStudio**: R 4.6.2 în `D:\Apps\R`, RStudio în `D:\Apps\RStudio\rstudio.exe`; pachete A1 instalate.

**Criteriu de „gata”:** listă fixă de țări, perioadă și variabile pentru care există date reale și verificabile.

### Etapa 2 — Construirea folderului `date/` (1 zi)
Structură recomandată (lizibilă și trasabilă):

```text
date/
├── raw/                  # descărcările brute (pentru trasabilitate)
├── panel_master.csv      # tabel lung complet (tara, an, Y, X, controale, dummy)
├── a1_cross_section.csv  # felia curată pentru A1 (1 an)
├── a2_panel.csv          # felia curată pentru A2 (panel)
└── DICTIONAR_DATE.md     # explicația fiecărei coloane (definiție, unitate, sursă, transformare)
```

**Criteriu de „gata”:** poți deschide CSV-urile și înțelege fiecare coloană imediat; minim ~30–40 țări în A1 și ~300+ obs. în A2 (cu orice goluri documentate explicit). ✅ **Îndeplinit (20 dec 2026):** 80 țări în A1, 780 obs. în A2 — vezi `date/DICTIONAR_DATE.md`.

### Etapa 3 — Aplicația 1 în R (2–3 zile)
Acoperă toate cele 6 cerințe oficiale din PDF (detalii în [Aplicatie1/README.md](Aplicatie1/README.md)):
- [x] EDA, statistici descriptive, distribuții, corelații + documentarea transformărilor;
- [x] Diagnostic „Gauss” (Shapiro–Wilk pe randamente și reziduuri; discuție random walk / EMH — de completat textul);
- [x] OLS multiplu + validare ipoteze (BP, VIF, normalitate) + erori robuste (`sandwich`);
- [x] Split **70/30 train/test** + **k-fold cross-validation** (pentru stabilitate la N mic; extins cu CV imbricat OOF și 10 seed-uri) → RMSE, MAE, MAPE *(calculat doar ilustrativ — invalid la Y care trece prin 0)*, R² (out-of-sample);
- [x] Extindere funcțională (log pe PIB/locuitor, dummy UE, interacțiune `esi × pol_stab`) + scenariu de prognoză;
- [x] Regularizare ML (`glmnet`: Ridge, Lasso, Elastic Net) + comparație cu OLS optim;
- [ ] *(Opțional)* PCA / K-Means sau Random Forest / Gradient Boosting.

*Notă: A1 este implementată și extinsă complet în `Aplicatie1/script.R` (17 tabele CSV + 10 grafice PNG în `Aplicatie1/outputs/`, reproductibil 100% din orice working directory, fără `setwd()` și fără `Rplots.pdf`). Literature review-ul A1 este redactat în [LITERATURA.md](LITERATURA.md) (semne așteptate *ex ante* + verdict „confirmă / infirmă”). Rămâne doar integrarea rezultatelor A1 și a literaturii în infografic.*

### Etapa 4 — Aplicația 2 în R (2 zile)
Acoperă toate cele 6 specificații oficiale din PDF (detalii în [Aplicatie2/README.md](Aplicatie2/README.md)):
- [ ] Configurare panel `pdata.frame`, verificare echilibru și valori lipsă;
- [ ] Specificare model + transformări (inclusiv **lag 1 pe X** pentru endogeneitate);
- [ ] Teste alegere model: **Breusch–Pagan LM** (pooled vs RE) și **Hausman** (RE vs FE);
- [ ] Estimare model ales (**FE țară + FE timp** + erori clusterizate pe țară);
- [ ] Teste opționale pe reziduuri + interpretare *within* + scenariu de prognoză;
- [ ] Unificare în `script.R` unic, comentat, reproductibil cap-coadă + export grafice/tabele în `outputs/`.

### Etapa 5 — Teorie, Infografic PDF și `.zip` final (2 zile)
- [ ] **Literature review:** 5–10 articole științifice recente (**ultimii 5 ani**) pe încredere / risc politic / EPU și piețe bursiere, cu citări corecte.
  - [x] Literature review redactat în [LITERATURA.md](LITERATURA.md) (8 studii 2022–2026 + Baker & Wurgler 2006, APA 7 verificat Crossref, magnitudini din texte integrale/tabele, semne ex ante și tabel „confirmă / infirmă”), de integrat în infografic
- [ ] **Infografic PDF (A4/A3)** — realizat în Canva / R Markdown / Quarto, **auto-explicativ** (fără prezentare orală), cu cele **8 secțiuni obligatorii**:
  1. Tema (titlul), autorii, coordonatorul, anul universitar;
  2. Introducere (motivația temei + modul de lucru);
  3. Secțiune teoretică (literature review minim 5 articole recente + metodologie);
  4. Secțiune aplicativă (date, surse, transformări + rezultate empirice A1 & A2);
  5. Discuții (ipoteze inițiale, semnificație, limite, direcții viitoare);
  6. Concluzii (descoperiri principale și implicații);
  7. Bibliografie (surse recente, format de citare consecvent);
  8. Anexe (grafice/tabele suplimentare relevante).
- [ ] **Anexa 1 completată și semnată:** rol + % implicare (suma = 100%) pentru cei 3 studenți, **declarația AI** și tabelul cu instrumentele/versiunile AI folosite.
- [ ] **Arhiva `.zip`:** `infografic.pdf` + `script.R` + `date/*.csv` (sau link public) + `Anexa1.pdf`.

---

## 3. Variabile și statusul surselor de date

| Rol | Variabilă | Sursă / Cod verificat | Status |
|---|---|---|---|
| **Y** | Randament anual al indicelui bursier principal (% YoY) | World Bank `CM.MKT.INDX.ZG` (S&P Global Equity Indices) | ✅ verificat 20 dec 2026 — ~80 țări/an, 2014–2025, **inclusiv ROU**; `GFDD.OM.02` e înghețat la 2021 și nu se mai folosește |
| **X interes** | Stabilitate politică (WGI) | World Bank `GOV_WGI_PV.EST` | ✅ verificat *(codul vechi `GV.POLI.ST.ES` nu mai returnează date)* |
| **X interes** | Încredere consumatori / ESI | Eurostat `ei_bssi_m_r2` (API JSON-stat) | ✅ verificat — ESI lunar, doar țări UE → sub-eșantion |
| **X interes** | Incertitudine politică economică (EPU) | `policyuncertainty.com/media/All_Country_Data.xlsx` | ✅ descărcabil *(acoperă ~21 țări → sub-eșantion robustețe)* |
| **Control** | Creștere PIB (% anual) | World Bank `NY.GDP.MKTP.KD.ZG` | ✅ verificat |
| **Control** | Inflație (% anual, CPI) | World Bank `FP.CPI.TOTL.ZG` | ✅ verificat |
| **Control** | Șomaj (% total) | World Bank `SL.UEM.TOTL.NE.ZS` | ✅ verificat |
| **Control** | PIB / locuitor (USD) | World Bank `NY.GDP.PCAP.CD` | ✅ verificat |
| **Control** | Rata dobânzii (%) | Eurostat `irt_st_m` (rate bănești, UE) + World Bank `FR.INR.LEND` (global, parțial) | ✅ Eurostat verificat *(RO: 5.62% DTD)*; WB rămâne fallback parțial |
| **Dummy** | Criză (2020, 2022), an electoral, regiune / UE | Construit reproductibil în script | ✅ `dummy_ue` creat în A1; restul pentru A2 |

*Surse opționale din cerință:* BNR, INSSE, GESIS / Eurobarometru (dacă se dorește studiu de caz pentru România).

---

## 4. Împărțirea propusă în echipă (3 studenți)

| Membru | Responsabilitate principală | Contribuție estimată |
|---|---|---|
| Student 1 | Colectare/curățare date + **Aplicația 1** (EDA, OLS, teste, ML) | ~33–35% |
| Student 2 | **Aplicația 2** (panel, BP-LM, Hausman, FE/RE, erori clusterizate) | ~33–35% |
| Student 3 | Literature review (5–10 articole) + **Infografic PDF** + Anexa 1 + arhiva `.zip` | ~30–34% |

*(Suma procentelor din Anexa 1 trebuie să fie exact **100%**, iar toți cei 3 membri trebuie să cunoască întreg proiectul pentru verificarea orală individuală de 30p.)*

---

## 5. Riscuri, limite și criterii de respingere

### Riscuri metodologice (de menționat explicit în lucrare)
- **Endogeneitate / cauzalitate inversă:** încrederea și randamentul se influențează reciproc → **lag 1 pe X** în A2 + discuție de robustețe.
- **N în A1 (80 țări):** splitul 70/30 lasă ~24 de țări în test → păstrăm **k-fold cross-validation** pentru stabilitate și menționăm limitarea.
- **Acoperirea limitată EPU (~21 țări):** folosim EPU ca analiză de robustețe sau sub-eșantion clar delimitat, fără a distorsiona eșantionul principal.
- **Proxy pentru „emoție”:** ESI/CCI sunt indici agregați, nu psihologie individuală.
- **Șocuri globale comune (ex. COVID-19, 2022):** tratate în A2 prin **efecte fixe de timp**.
- **Distribuția Gauss:** este un **diagnostic** (normalitate / random walk), nu o dovadă automată că piața este „rațională”.

### Atenție! Lucrarea este respinsă dacă:
- conține copy-paste fără citare;
- lipsește contribuția personală sau trimiterile la surse teoretice / bibliografia;
- lipsesc sursele datelor;
- lipsește scriptul R **sau acesta nu reproduce exact rezultatele din infografic**.

---

## 6. Livrabile finale (`.zip`)

- [ ] Infografic PDF (A4/A3) cu cele 8 secțiuni obligatorii
- [ ] Script R comentat, reproductibil cap-coadă (`script.R` / `.Rmd`)
- [ ] Setul de date (`.csv`) sau link public
- [ ] Fișa de evaluare (Anexa 1) completată și semnată + declarația și tabelul AI

*Ghiduri detaliate: [Aplicatie1/README.md](Aplicatie1/README.md) · [Aplicatie2/README.md](Aplicatie2/README.md) · [README.md](README.md)*
