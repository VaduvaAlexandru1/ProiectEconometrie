# Plan proiect Econometrie 2026–2027

**Tema:** Determinanți ai performanței bursiere: încrederea investitorilor, riscul politic și pattern-uri emergente

**Ideea centrală:** evoluția acțiunilor este influențată de încredere și mișcări politice sau este doar zgomot agregat (mulți investitori → distribuție apropiată de Gauss)? Răspundem empiric la ambele laturi: regresie pe determinanți + diagnostic de normalitate / random walk.

**Cerință:** ambele aplicații (A1 transversal + A2 panel), realizate integral în R, predate ca infografic PDF + script R comentat + CSV + fișa de evaluare.

---

## 1. Structura proiectului

| Componentă | Rol |
|---|---|
| `Aplicatie1/` | Regresie pe date transversale + introducere în ML |
| `Aplicatie2/` | Model de regresie pe date de tip panel |
| `PLAN.md` | Acest document – viziunea de ansamblu |
| `README.md` (în fiecare folder) | Explicația detaliată a aplicației respective |
| `date/` *(de creat)* | CSV-ul master comun pentru ambele aplicații |
| `script.R` *(de creat)* | Script unic, comentat, reproductibil, cu secțiuni A1/A2 |

---

## 2. Povestea unitară (de ce cele două aplicații nu sunt teme separate)

- **A1** arată **variația dintre țări** într-un an: ce diferențiază țările cu bursă bună de celelalte?
- **A2** arată **variația în timp în aceeași țară**: ce se întâmplă când încrederea sau riscul politic se schimbă?
- Împreună acoperă exact întrebarea temei: „încredere/politică” vs „pattern emergent natural”.
- Aceleași variabile de bază, dar **eșantioane, metode și interpretări diferite** → fără copy-paste între secțiuni.

---

## 3. Variabile (comune)

- **Y:** randamentul anual al indicelui bursier principal al țării (sau volatilitatea realizată).
- **X de interes:**
  - încrederea consumatorilor / ESI (Comisia Europeană, OECD);
  - stabilitate politică (World Bank WGI);
  - incertitudine de politică economică – EPU (Baker–Bloom–Davis).
- **Controale:** creștere PIB, inflație, șomaj, rata dobânzii, eventual deschidere comercială.
- **Transformări:** logaritmare unde are sens, standardizare pentru ML, tratarea valorilor lipsă, dummy pentru criză/alegeri.

---

## 4. Surse de date

- Yahoo Finance / World Bank – randamente și indici bursieri
- Eurostat / OECD – încredere, ESI, indicatori macro
- World Bank WGI – stabilitate politică, guvernanță
- Economic Policy Uncertainty (policyuncertainty.com) – EPU
- BNR / INSSE – date pentru România (opțional, ca studiu de caz)
- GESIS / Eurobarometru – micro-date despre încredere (opțional)

---

## 5. Calendar scurt

| Etapă | Timp estimat |
|---|---|
| Colectare + curățare date → CSV master | 1–2 zile |
| A1: EDA, OLS, teste, train/test, regularizare, ML | 2–3 zile |
| A2: panel, FE vs RE, teste, interpretare | 2 zile |
| Infografic PDF + script R final + fișa AI | 1–2 zile |

---

## 6. Riscuri și limite (de menționat explicit în proiect)

- **Endogeneitate / cauzalitate inversă:** încrederea și randamentul se influențează reciproc → lag pe X, robustețe.
- **N mic în A1:** justificat sau extins la nivel de acțiuni.
- **„Emoția” este doar un proxy** (indice de încredere, nu psihologie individuală).
- **Șocuri politice comune:** rezolvate în A2 cu efecte fixe de timp.
- **Distribuția Gauss nu e un rezultat în sine:** este diagnostic (normalitate reziduuri, random walk), nu dovadă că piața e „rațională”.

---

## 7. Livrabile finale

1. Infografic PDF (A4/A3) cu toate secțiunile obligatorii.
2. Script R comentat, reproductibil, care rulează cap-coadă.
3. Setul de date (.csv) sau link către sursa publică.
4. Fișa de evaluare (Anexa 1) + declarația și tabelul de utilizare AI.
5. Arhivă `.zip` cu toate cele de mai sus.

---

*Detalii pe fiecare aplicație: vezi `Aplicatie1/README.md` și `Aplicatie2/README.md`.*
