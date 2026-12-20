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
| `date/` *(de creat)* | `raw/`, `panel_master.csv`, `a1_cross_section.csv`, `a2_panel.csv`, `DICTIONAR_DATE.md` |
| `script.R` *(de creat)* | Scriptul R comentat, reproductibil |
| `outputs/` *(de creat)* | Grafice PNG + tabele exportate din R pentru infografic |
| `infografic/` *(de creat)* | Infograficul PDF final + Anexa 1 completată |
| `context/` *(gitignored)* | Dump-uri brute ale sesiunilor anterioare + textul cerințelor extras din PDF |

## 3. Materiale didactice (în afara repo-ului!)

Există în `D:\Facultate\An3\Sem1\Econometrie\`, ca foldere surori:

- `Cursuri\` — 13 cursuri + `00_General` (cerințe, Anexa 1, fișa disciplinei, proiect extins) + `INDEX.md`
- `Seminarii\` — 8 seminarii + `00_General` + `INDEX.md`; **fiecare seminar are scriptul R al profesorului și CSV-urile folosite** — cea mai bună referință pentru notații, funcții și stil cerut la verificarea orală.

## 4. Starea mediului (verificată)

- Windows 10/11, shell PowerShell.
- **R / RStudio NU sunt instalate** (verificat în sesiunea 2) → de instalat (ex. `winget install --id RProject.R`) sau de confirmat dacă există în altă locație.
- Python 3.14 există local (folosit doar pentru probe API / descărcări de date, nu face parte din livrabil).
- Skill-uri globale pentru agenți: `r-econometrics`, `literature-review`, `paper-lookup`, `infographics`, `pdf`, `canvas-design` (instalate în profilul utilizatorului, nu în repo).

## 5. Surse de date — status verificat

Detaliile complete sunt în `PLAN.md` §3. Pe scurt:

- ✅ **World Bank API:** Y = randament bursier `GFDD.OM.02` (39/40 țări, lipsește ROU); controale: `NY.GDP.MKTP.KD.ZG`, `FP.CPI.TOTL.ZG`, `SL.UEM.TOTL.NE.ZS`, `NY.GDP.PCAP.CD`; risc politic = `GV.POLI.ST.ES` (WGI).
- ✅ **EPU:** `policyuncertainty.com/media/All_Country_Data.xlsx` (~21 țări → folosit doar ca robustețe).
- ✅ **Yahoo Finance:** funcționează pentru majoritatea indicilor majori, dar **nu există `^BVB`/BET** pentru România.
- ✅ **data.europa.eu:** API-ul CKAN funcționează (`/api/hub/search/ckan/package_search`).
- ⚠️ **Rata dobânzii:** `FR.INR.LEND` acoperă 20/40 (are ROU, lipsește pentru multe țări UE) → de căutat alternativă.
- ⬜ **ESI / încredere consumatori:** de descărcat din Eurostat (pachetul `eurostat`) sau OECD CCI.
- ❌ Blocate/eșuate: portalurile directe Eurostat, IMF, FRED, opendatasoft, burse.ro, tradi.ro, Stooq (JS challenge).

## 6. Istoricul sesiunilor

| # | Instrument | Ce s-a făcut |
|---|---|---|
| S1 | OpenCode | Inspecție README vs PLAN vs cerințe; extragerea textului din PDF-ul de cerințe; primele probe API (`probe*.py`). |
| S2 | Antigravity | Importul contextului S1; plan concret în 5 etape; instalarea skill-urilor; actualizarea README/PLAN (commit `7279c0e`); descărcarea cursurilor și seminariilor de pe `online.ase.ro` (id 73437 / 76269) în `Cursuri\` / `Seminarii\`. |
| S3 | OpenCode | Preluarea sesiunii S2; ștergerea cookie-ului `.moodle_session`; verificarea INDEX-urilor (30/38 fișiere); eliminarea a 9 duplicate identice din `Seminarii` (−32.6 MB) și regenerarea INDEX-ului (29 fișiere). |

Dump-urile brute ale conversațiilor sunt în `context/` (gitignored, doar local).

## 7. Decizii încă nefixate

1. **Eșantionul** (de ales):
   - **Varianta A (recomandată):** ~35–40 țări globale/OECD cu date complete World Bank + Yahoo, risc politic = WGI; EPU/ESI doar ca robustețe.
   - **Varianta B:** doar UE-27 (mai coerent geografic, bun pentru ESI, dar N = 27 e mic în A1 și depinde de o sursă Eurostat funcțională).
2. **Anul pentru A1** (2024 sau 2023, după completitudinea datelor) și **fereastra A2** (2015–2024 sau 2014–2023).
3. **Instalarea R** local (sau confirmarea unei instalări existente).

## 8. Următorii pași

1. Confirmarea/instalarea R + RStudio.
2. Fixarea eșantionului final (țări, ani, variabile) pe baza datelor reale descărcabile.
3. Construirea folderului `date/` cu dicționar de date.
4. A1 în R, apoi A2 în R (vezi `PLAN.md` etapele 3–4).
5. Literature review + infografic PDF + Anexa 1 + arhiva `.zip`.

## 9. Convenții

- Limba documentației și a comentariilor: **română**.
- Rezultatele trebuie să fie **reproductibile 100% în R**; orice transformare de date se face în script, nu manual.
- Nu se urcă în Git tokenuri, cookie-uri sau sesiuni (`.moodle_session` a fost șters imediat după descărcare).
- `README.md` și `PLAN.md` sunt sursa de adevăr pentru stare; actualizează-le când schimbi ceva.
