# Proiect Econometrie 2026–2027

**Tema:** Determinanți ai performanței bursiere: încrederea investitorilor, riscul politic și pattern-uri emergente

**Întrebarea centrală:** Evoluția pieței bursiere este determinată de încrederea investitorilor și de riscul politic (*semnal*), sau se comportă preponderent ca *zgomot agregat* (mulți investitori → distribuție apropiată de Gauss / random walk)?

---

## Structura proiectului

| Fișier / Folder | Status | Rol |
|---|---|---|
| [PLAN.md](PLAN.md) | ✅ actualizat | Planul concret în 5 etape, date, evaluare, echipă, riscuri |
| [Aplicatie1/README.md](Aplicatie1/README.md) | ✅ actualizat | Ghid Aplicația 1 — regresie transversală + ML (6 cerințe PDF) |
| [Aplicatie2/README.md](Aplicatie2/README.md) | ✅ actualizat | Ghid Aplicația 2 — regresie pe date panel (6 cerințe PDF) |
| [cerinte econoemtrie 2026-2027.pdf](cerinte%20econoemtrie%202026-2027.pdf) | 📄 sursă oficială | Cerințe oficiale, reguli AI, Anexa 1 |
| `date/` | ⬜ de creat | Date brute, CSV-uri curate (master / A1 / A2) și dicționar de date |
| `script.R` *(sau `Aplicatie1/` + `Aplicatie2/`)* | ⬜ de creat | Script R comentat, complet reproductibil cap-coadă |
| `outputs/` | ⬜ de creat | Grafice PNG și tabele exportate din R pentru infografic |
| `infografic/` | ⬜ de creat | Infograficul PDF final (A4/A3) + Anexa 1 completată |

---

## Evaluare oficială (40 puncte)

Conform [cerinte econoemtrie 2026-2027.pdf](cerinte%20econoemtrie%202026-2027.pdf), **nu există prezentare orală de echipă**:

1. **Materialul încărcat (`.zip`) — 10 puncte:** infografic PDF (8 secțiuni obligatorii, inteligibil fără explicații suplimentare) + script R reproductibil + date CSV (sau link public) + Anexa 1 semnată + declarația și tabelul de utilizare AI.
2. **Verificarea orală individuală (ultimul seminar) — 30 puncte:** întrebări individuale despre variabile, modele, coeficienți, teste și justificări metodologice. *De aceea proiectul trebuie păstrat clar, simplu și ușor de explicat.*

> **Important:** Toate aplicațiile se realizează **integral în R**, fără pași manuali intermediari. Scriptul R trebuie să reproducă exact rezultatele din infografic.

---

## Progres curent (checklist rapid)

- [x] Inspecția cerințelor oficiale și a documentației inițiale
- [x] Testarea inițială a surselor de date (World Bank API, EPU, Yahoo Finance)
- [x] Actualizarea planului și a README-urilor pentru execuție clară
- [ ] **Etapa 1:** Confirmarea eșantionului final + verificarea surselor lipsă (ESI, dobânzi UE, indice BET România)
- [ ] **Etapa 2:** Crearea folderului `date/` (`raw/`, `panel_master.csv`, `a1_cross_section.csv`, `a2_panel.csv`, `DICTIONAR_DATE.md`)
- [ ] **Etapa 3:** Implementarea și validarea A1 în R (EDA, Gauss, OLS, train/test + CV, extindere, Ridge/Lasso/Elastic Net)
- [ ] **Etapa 4:** Implementarea și validarea A2 în R (panel, BP-LM, Hausman, FE țară+timp, erori clusterizate)
- [ ] **Etapa 5:** Literature review (5–10 articole din ultimii 5 ani), infografic PDF, Anexa 1 + declarație AI, arhiva `.zip`

---

## De unde începem azi?

1. Verificăm disponibilitatea completă a datelor pentru sursele rămase (`eurostat` ESI, rata dobânzii UE, indice bursier România BET).
2. Ne asigurăm că avem **R / RStudio** instalat local pentru a putea rula și testa scripturile cap-coadă.
3. Generăm folderul `date/` cu un dicționar clar al coloanelor, apoi trecem pe rând la A1 și A2.
