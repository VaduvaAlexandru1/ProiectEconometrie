# AGENTS.md — context de lucru pentru agenți AI

> Citește acest fișier înainte de a lucra în acest repo. Rezumă proiectul, ce s-a făcut deja în sesiunile anterioare și ce urmează, ca orice agent (OpenCode, Antigravity, Codex, Cursor etc.) să poată continua fără să reia munca de la zero.

## 1. Proiectul pe scurt

- **Materie:** Econometrie 2026–2027 (ASE), echipă de 3 studenți.
- **Tema:** Determinanți ai performanței bursiere: încrederea investitorilor, riscul politic și pattern-uri emergente.
- **Întrebarea centrală:** evoluția bursei e explicată de încredere + risc politic (*semnal*), sau se comportă preponderent ca *zgomot agregat* (distribuție apropiată de Gauss / random walk)?
- **Două aplicații:** A1 = regresie transversală între țări + ML; A2 = panel pe aceleași țări în timp.
- **Regulă absolută:** toate aplicațiile se fac **integral în R**, cu un script reproductibil cap-coadă care reproduce exact rezultatele din infograficul PDF.
- **Evaluare (40p):** 10p arhiva `.zip` (infografic PDF cu 8 secțiuni obligatorii + script R + CSV-uri + Anexa 1 + declarație AI) și 30p verificare orală individuală.

## 2. Structura repo-ului

| Fișier / Folder | Rol |
|---|---|
| `README.md` | Hub-ul proiectului: temă, structură, evaluare, checklist de progres |
| `PLAN.md` | Plan concret în 5 etape, tabelul variabilelor + coduri World Bank, echipă, riscuri |
| `Aplicatie1/README.md` | Ghid A1 — cele 6 cerințe oficiale, pachete R, întrebări probabile la oral |
| `Aplicatie2/README.md` | Ghid A2 — cele 6 specificații oficiale (BP-LM, Hausman, FE, erori clusterizate) |
| `cerinte econoemtrie 2026-2027.pdf` | Cerințele oficiale (sursa de adevăr pentru livrabile) |
| `date/` | `raw/`, `panel_master.csv`, `a1_cross_section.csv`, `a2_panel.csv`, `DICTIONAR_DATE.md` (creat 20 dec 2026) |
| `Aplicatie1/script.R` (+ `Aplicatie2/script.R`) | Scriptul R comentat, reproductibil |
| `Aplicatie1/outputs/` | Grafice PNG + tabele exportate din R pentru infografic |
| `infografic/` *(de creat)* | Infograficul PDF final + Anexa 1 completată |
| `context/` *(gitignored)* | Dump-uri brute ale sesiunilor anterioare + textul cerințelor extras din PDF |

## 3. Materiale didactice (în afara repo-ului!)

Există în `D:\Facultate\An3\Sem1\Econometrie\`, ca foldere surori:

- `Cursuri\` — 13 cursuri + `00_General` (cerințe, Anexa 1, fișa disciplinei, proiect extins) + `INDEX.md`
- `Seminarii\` — 8 seminarii + `00_General` + `INDEX.md`; **fiecare seminar are scriptul R al profesorului și CSV-urile folosite** — cea mai bună referință pentru notații, funcții și stil cerut la verificarea orală.

## 4. Starea mediului (verificată)

- Windows 10/11, shell PowerShell.
- **R instalat:** R 4.6.2 în `D:\Apps\R` (`D:\Apps\R\bin\Rscript.exe`); **RStudio** în `D:\Apps\RStudio\rstudio.exe`; pachete A1 instalate: readr, dplyr, ggplot2, glmnet, lmtest, sandwich, car.
- Python 3.14 există local (folosit doar pentru probe API / descărcări de date, nu face parte din livrabil).
- Skill-uri globale pentru agenți: `r-econometrics`, `literature-review`, `paper-lookup`, `infographics`, `pdf`, `canvas-design` (instalate în profilul utilizatorului, nu în repo).

## 5. Surse de date — status verificat

Detaliile complete sunt în `PLAN.md` §3. Pe scurt:

- ✅ **World Bank API:** Y = randament bursier `CM.MKT.INDX.ZG` (S&P Global Equity Indices, ~80 țări/an, 2014–2025, inclusiv ROU); controale: `NY.GDP.MKTP.KD.ZG`, `FP.CPI.TOTL.ZG`, `SL.UEM.TOTL.NE.ZS`, `NY.GDP.PCAP.CD`; risc politic = `GOV_WGI_PV.EST` (WGI).
- ✅ **Eurostat API:** ESI = `ei_bssi_m_r2`; rata dobânzii = `irt_st_m` (rate bănești UE). Funcționează prin clientul HTTP; în Python local lipsește certificatul CA (se rezolvă cu `certifi` sau context SSL ne-verificat doar la descărcare), în R merge normal.
- ✅ **EPU:** `policyuncertainty.com/media/All_Country_Data.xlsx` (~21 țări → folosit doar ca robustețe).
- ✅ **Yahoo Finance:** funcționează pentru indicii majori; `TVBETETF.RO` (ETF pe BET) există din martie 2024, dar nu mai e necesar.
- ✅ **data.europa.eu:** API-ul CKAN funcționează.
- ⚠️ **World Bank `FR.INR.LEND`:** doar ~20 țări → fallback pentru rata dobânzii.
- ❌ Blocate/eșuate: `GFDD.OM.02` (înghețat la 2021), `GV.POLI.ST.ES` (cod depășit), Stooq, MarketWatch, Google Finance, IMF, FRED direct, burse.ro.

## 6. Istoricul sesiunilor

| # | Instrument | Ce s-a făcut |
|---|---|---|
| S1 | OpenCode | Inspecție README vs PLAN vs cerințe; extragerea textului din PDF-ul de cerințe; primele probe API (`probe*.py`). |
| S2 | Antigravity | Importul contextului S1; plan concret în 5 etape; instalarea skill-urilor; actualizarea README/PLAN (commit `7279c0e`); descărcarea cursurilor și seminariilor de pe `online.ase.ro` (id 73437 / 76269) în `Cursuri\` / `Seminarii\`. |
| S3 | OpenCode | Preluarea sesiunii S2; ștergerea cookie-ului `.moodle_session`; verificarea INDEX-urilor (30/38 fișiere); eliminarea a 9 duplicate identice din `Seminarii` (−32.6 MB) și regenerarea INDEX-ului (29 fișiere). |
| S4 | OpenCode | Verificarea surselor reale de date (20 dec 2026): `CM.MKT.INDX.ZG` înlocuiește `GFDD.OM.02` (înghețat la 2021), `GOV_WGI_PV.EST` înlocuiește `GV.POLI.ST.ES`, Eurostat ESI + dobânzi funcționale. Construit `date/` (colector + CSV-uri + dicționar): eșantion **80 țări** în A1 (2024) și **78 țări × 10 ani = 780 obs.** în A2. |
| S5 | OpenCode | Instalat R 4.6.2 + RStudio; implementat A1 în `Aplicatie1/script.R` (EDA, OLS, diagnostic, train/test, CV, glmnet, ESI/EPU, dummy UE, interacțiune, scenariu, 5 grafice) + concluzii în `Aplicatie1/README.md`; bibliografie cu 13 DOI-uri verificate; mutat pe `main` și șters `master` (local + remote). |
| S6 | OpenCode | Generat `Anexa1.docx` + `Anexa1.pdf` (2 pagini): autoevaluare 34/33/33%, declarația AI, activități bifate, tabel instrumente (Claude Opus 5.5, DeepSeek V4.1 Flash 1214, Nemotron 3 Ultra, SubQ Savant 1.4), verificări și semnături. Rămâne de completat numele studenților/profesorului și de semnat. |

Dump-urile brute ale conversațiilor sunt în `context/` (gitignored, doar local).

## 7. Decizii

1. **Eșantionul** ✅ decis și construit (20 dec 2026): toate țările cu date complete în World Bank → **80 țări** în A1 (2024), **78 țări** în panelul A2 (2015–2024). ESI (26 țări: 25 UE + Turcia) și EPU (19 țări) rămân sub-eșantioane de robustețe.
2. **Perioada** ✅ decis: A1 = 2024; A2 = 2015–2024.
3. **R instalat** ✅ (`D:\Apps\R`); **A1 implementată** ✅ în `Aplicatie1/script.R`; urmează **A2**.

## 8. Următorii pași

1. A1 ✅ (tabele exportate, Jarque–Bera și forma polinomială incluse; rămâne textul de literatură).
2. A2 în R (`Aplicatie2/script.R`): panel, BP-LM, Hausman, FE țară + timp, erori clusterizate, lag pe X.
3. Literature review + infografic PDF (8 secțiuni) + Anexa 1 + declarația AI + arhiva `.zip`.

## 9. Convenții

- Limba documentației și a comentariilor: **română**.
- Rezultatele trebuie să fie **reproductibile 100% în R**; orice transformare de date se face în script, nu manual.
- Nu se urcă în Git tokenuri, cookie-uri sau sesiuni (`.moodle_session` a fost șters imediat după descărcare).
- `README.md` și `PLAN.md` sunt sursa de adevăr pentru stare; actualizează-le când schimbi ceva.
