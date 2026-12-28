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
| `date/` | ✅ creat 20 dec 2026 | Date brute (`raw/`), CSV-uri curate (master / A1 / A2), dicționar + colector |
| [Aplicatie1/script.R](Aplicatie1/script.R) | ✅ A1 extins și validat | Script R comentat, complet reproductibil cap-coadă (rulează din orice working directory, fără `setwd()` și fără `Rplots.pdf`) |
| `Aplicatie1/outputs/` | ✅ 10 PNG + 17 CSV | 10 grafice PNG și 17 tabele CSV exportate din R pentru infografic |
| [LITERATURA.md](LITERATURA.md) | ✅ sinteză A1 redactată | Literature review A1 (8 studii 2022–2026 + Baker & Wurgler 2006): date, metodă, magnitudini verificate, semne ex ante, verdict „confirmă / infirmă”, APA 7 — de integrat în infografic |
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
- [x] **Etapa 1:** Eșantionul final confirmat + toate sursele verificate (`CM.MKT.INDX.ZG`, `GOV_WGI_PV.EST`, ESI și dobânzi Eurostat)
- [x] **Etapa 2:** Folderul `date/` creat (`raw/`, `panel_master.csv`, `a1_cross_section.csv`, `a2_panel.csv`, `DICTIONAR_DATE.md`) — 80 țări în A1, 780 obs. în A2
- [x] **Etapa 3:** A1 implementată și extinsă complet în R (`Aplicatie1/script.R` + **10 grafice PNG** și **17 tabele CSV** în `Aplicatie1/outputs/`) — EDA, Gauss (Shapiro + Jarque–Bera, rezultat non-gaussian), OLS + diagnostice complete (RESET, Cook, VIF, BP, White, HC1, Wald F), train/test + CV clasic + CV imbricat OOF + stabilitate pe 10 seed-uri, extindere (polinom, centrare, dummy UE + Chow/Wald, interacțiune + efecte marginale, scenariu cu ambele IC), Ridge/Lasso/Elastic Net, sub-eșantioane ESI/EPU
- [ ] **Etapa 4:** Implementarea și validarea A2 în R (panel, BP-LM, Hausman, FE țară+timp, erori clusterizate)
- [ ] **Etapa 5:** Literature review (5–10 articole din ultimii 5 ani), infografic PDF, Anexa 1 + declarație AI, arhiva `.zip`
  - [x] Literature review pentru A1 redactat în [LITERATURA.md](LITERATURA.md) (8 studii 2022–2026 + Baker & Wurgler 2006), de integrat în infografic

---

## De unde începem azi?

1. ✅ Sursele de date sunt verificate (20 dec 2026) — vezi `PLAN.md` §3.
2. ✅ R 4.6.2 instalat local (`D:\Apps\R`) și RStudio (`D:\Apps\RStudio\rstudio.exe`); pachetele A1 instalate.
3. ✅ Folderul `date/` e gata cu dicționar clar al coloanelor; **A1 e implementată** → urmează A2.
4. ✅ Literatura A1 este redactată în [LITERATURA.md](LITERATURA.md) (8 articole 2022–2026 + fundamentul clasic Baker & Wurgler 2006, bibliografie APA 7 verificată Crossref, semne ex ante și verdict „confirmă / infirmă”), gata de integrat în infografic.
