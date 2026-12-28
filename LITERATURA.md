# Literatura științifică pentru Aplicația 1 — sinteză critică, ipoteze și validare empirică

> **Rolul fișierului:** baza de literatură verificată pentru **Aplicația 1** (regresie transversală + ML, 80 de țări, anul **2024**), redactată conform regulilor profesoarei din **Seminarul 7 („Tutorial proiect”)** și **Seminarul 8**, precum și din PDF-ul oficial de cerințe.
>
> **Poziționare față de Aplicația 2:** acest document susține exclusiv livrabilul **A1** (`Aplicatie1/script.R`, `date/a1_cross_section.csv` și viitorul infografic). Modelele pe date panel cu efecte fixe de țară și de timp sau regresorii întârziați (lag) apar **numai ca direcții viitoare de cercetare** (secțiunea 4.7, subsecțiunea „Direcții viitoare de cercetare” / cerința A1.6.c), nu ca analize realizate în acest proiect.

---

## 1. Ce cere oficial literatura și cum răspunde acest fișier

### 1.1 Maparea pe cerințele oficiale (PDF) și pe cerințele didactice

| Cerință | Sursa exactă | Ce trebuie să conțină | Unde se rezolvă |
|---|---|---|---|
| **A1.1.a** | PDF Aplicația 1, pct. 1 | **5–10 articole științifice din ultimii 5 ani** despre legătura dintre încredere / risc politic / EPU și performanța bursieră | **8 studii empirice 2022–2026** (toate în interiorul ferestrei de 5 ani: 3 din 2022 — Chiang, Caldara & Iacoviello, Salisu et al.; 3 din 2024 — Li et al., Ma et al., Wang; 1 din 2025 — Gaspar & Xu; 1 din 2026 — Elroukh) + **Baker & Wurgler (2006)** citat separat, explicit ca *fundament teoretic clasic* (nu se pune în cei 5–10 articole recente) |
| **A1.1.b** | PDF Aplicația 1, pct. 1 | Traducerea relațiilor teoretice în **ecuația empirică** + **motivarea** folosirii ML | Secțiunea **3.4** (ecuațiile exacte din `script.R`, semne așteptate, motivarea Ridge/Lasso/Elastic Net) |
| **Seminarul 7** | Exercițiul „Tutorial proiect” și cerințele de redactare a raportului | Studii prezentate cu **date (eșantion, perioadă, frecvență), metodă, rezultate și magnitudini** (nu doar „X influențează Y”); **semne așteptate scrise înainte de estimare**; concluzie explicită **„confirmă / infirmă”** (nu „nu pot spune nimic”) | Secțiunea **2** (tabel sinoptic + magnitudini), **3.4** (semne a priori), **4.7** (tabel de verdict per studiu) |
| **Seminarul 7, exercițiul 4** | „Scrieți secțiunile 1 și 2 ale raportului (fără rezultate)” | Partea teoretică și specificarea modelului se scriu **înainte** de rezultate, fără a justifica post-hoc semnele după ce ai văzut datele | Secțiunile **3.1–3.4** sunt redactate exact în acest spirit (pot fi adaptate direct în secțiunile 1–2 ale raportului fără rezultate) |
| **A1.6.a** | PDF Aplicația 1, pct. 6 | Compararea rezultatelor cu **ipotezele inițiale** și cu **literatura recentă** | Secțiunea **4** (cifre proprii, p OLS vs p HC1) + **4.7** (verdict „confirmă / infirmă”) |
| **A1.6.b / A1.6.c** | PDF Aplicația 1, pct. 6 | Convergențe/discrepanțe econometrie vs ML; limitări + direcții viitoare | `Aplicatie1/script.R` secțiunile `6.b` și `6.c` + secțiunile **4.6** (predictibilitate OOS: OLS vs ML) și **4.7** (limitări și direcții viitoare) de aici |
| **Infografic — secțiunile 3, 4, 5, 7, 8** | PDF secțiunea „Infografic” | Secțiunea 3: **literature review (minim 5 articole recente) + metodologie**; Secțiunea 4: date și rezultate; Secțiunea 5: discuții (ipoteze inițiale, semnificație, comparație cu literatura, limite, direcții); Secțiunea 7: **bibliografie** cu format de citare consecvent; Secțiunea 8: anexe | Secțiunile **2**, **3**, **4**, **5** de aici sunt gata de sintetizat în infografic |
| **Anexa 1 + declarația AI** | PDF reguli de predare | Contribuția fiecărui membru (suma = 100%) + declararea transparentă a utilizării instrumentelor AI (inclusiv la căutarea/sinteza literaturii) | De completat la asamblarea arhivei finale (vezi checklist-ul §7) |

### 1.2 Trasabilitatea și verificarea surselor (ce am verificat efectiv)

- **Metadate bibliografice verificate prin Crossref API** pentru toate cele 9 lucrări citate: autori, titlu exact, revistă, volum, număr, pagini sau număr de articol, data publicării tipărite și data publicării online-first, DOI.
- **Niveluri de acces la conținut (declarate onest):**
  - **Text integral + tabele numerice citite direct și verificate** pentru **Chiang (2022)** (Tabelul 1 și Tabelul 4), **Ma et al. (2024)** (tabelele de regresie FE și IV) și **Salisu et al. (2022)** (Tabelul 2 „With Control GPR” și rezultatele out-of-sample). Magnitudinile citate pentru aceste trei studii provin **verbatim din tabelele articolelor**.
  - **Rezumate (abstracte) verificate** (OpenAlex / Crossref / paginile editorilor) + metadate pentru **Caldara & Iacoviello (2022), Elroukh (2026), Gaspar & Xu (2025), Li et al. (2024), Wang (2024)** și fundamentul clasic **Baker & Wurgler (2006)**. Pentru aceste studii raportăm **numai** magnitudinile sau rezultatele enunțate explicit în rezumat/textul disponibil (ex.: *„a one-unit increase in an exogenously constructed EPU shock reduces stock returns by 2.1%”* la Elroukh) și **nu inventăm coeficienți numerici** acolo unde nu am verificat tabelul de regresie.
- **Convenția anului de publicare (APA 7 → anul tipărit al volumului):**
  - **Salisu, Lasisi & Tchankam (2022)** — publicat online în august 2021, dar tipărit în *The European Journal of Finance*, **28**(9), în iunie **2022**.
  - **Li, Liu, Liu, Liu & Zhu (2024)** — publicat online în iulie 2023, dar tipărit în *Australian Economic Papers*, **63**(1), în martie **2024**.
  - **Elroukh (2026)** — publicat online în iulie 2025, dar tipărit în *Applied Economics Letters*, **33**(20), în noiembrie **2026**.
  - Motivul alegerii: anul tipărit este anul volumului/paginării citate și ține toate cele 8 articole strict în fereastra **2022–2026** (ultimii 5 ani raportați la anul universitar 2026–2027). Regula se aplică **consecvent** și în text, și în tabele, și în bibliografia din infografic.
- **Atenție la fișierul vechi `BIBLIOGRAFIE.md`:** acela este un document preliminar și **nu trebuie copiat** în infografic:
  - include studii din **2020** (Asafo-Adjei et al., 2020; Chiang, 2020; Liao et al., 2020) care **nu respectă** cerința „ultimii 5 ani”;
  - folosește anul online-first pentru Elroukh („2025” în loc de 2026) și Li et al. („2023” în loc de 2024);
  - conține DOI-ul incomplet/suspect `10.1002/ijfe.2020` pentru Liao et al., neverificat;
  - enumeră articole după relevanța pentru A2. `LITERATURA.md` îl înlocuiește ca sursă curată pentru A1.

---

## 2. Sinteza studiilor: date → metodă → magnitudine verificată → rol în A1

### 2.1 Tabelul sinoptic (cele 8 studii recente + 1 fundament clasic)

| Studiu (an tipărit) | Jurnal | Date: eșantion, frecvență, perioadă | Metodă | Magnitudine / rezultat verificat | Ce justifică în A1 |
|---|---|---|---|---|---|
| **Baker & Wurgler (2006)** *(fundament clasic, 2006)* | *The Journal of Finance* | Acțiuni individuale SUA, date lunare (eșantion lung istoric) | Portofolii sortate pe proxy-uri de sentiment; regresii cross-section | La sentiment **scăzut**, titlurile greu de evaluat și greu de arbitrat (mici, tinere, volatilo, neverificate) au randamente ulterioare **mai mari** decât titlurile mai sigure; la sentiment **ridicat**, relația se **inversează** | Sentimentul nu mută toate activele uniform: efectul e **heterogen cross-sectional** și depinde de dificultatea de evaluare/arbitraj → motivă interacțiuni și modele non-liniare/ML, nu doar o pantă unică |
| **Caldara & Iacoviello (2022)** | *American Economic Review* | Indice GPR construit din textul ziarelor (10+ țări mari), lunar, serii lungi istorice | Construcție de indice text-based + VAR / regresii locale și prognoză | Indicele GPR (cuvinte legate de amenințări și materializări geopolitice) crește puternic în crizelor; GPR ridicat prevestește **investiții și ocupare mai mici** și **risc mai mare de rezultate negative**, atât pentru **amenințări**, cât și pentru **evenimente materializate** | Justifică conceptual proxy-ul de **risc politic/geopolitic** și distincția dintre *riscul ca amenințare* și *riscul materializat* (relevant pentru interpretarea WGI ca percepție vs șoc realizat) |
| **Chiang (2022)** | *Journal of Risk and Financial Management* | **16 indici bursieri total-return** (SUA, Canada, Marea Britanie, Franța, Germania, Italia, Spania, Japonia, China, India, Brazilia, Mexic, Coreea de Sud, Australia, Rusia, Columbia + World), **lunar**, **ian. 1990 – aug. 2021** | GARCH(1,1) cu distribuție **GED** (pentru cozi groase); regresii cu **EPU** (Baker–Bloom–Davis) și modele cu `Δln EPU` + **EMV** (Economic Magnitude of Uncertainty) și randamentul dividendelor lag-1 | **Tabelul 1** (EPU nivel): **toți cei 15 coeficienți** sunt **negativi**, între **−1,7804** (SUA, t = −48,97, **R² = 0,021**) și **−0,1306** (Columbia); Franța −0,2260 (**R² = 0,004**), Canada −0,6431 (**R² = 0,024**), India −1,5870 (**R² = 0,066**) → **R² doar 0,2%–6,6%**. **Tabelul 4** (`Δln EPU` cu controale): SUA **−0,0484** (t = −14,19, **R̄² = 5%**), World **−0,0823** (t = −21,24, **R̄² = 11%**) → o creștere cu **10%** a EPU în SUA reduce randamentul lunar log cu **≈ 0,48 puncte procentuale** (−0,00484). Contagiune asimetrică: EPU din SUA lovește piețele externe | Cel mai puternic argument că **semnificația statistică (t = −49!) ≠ putere explicativă economică** (R² de 2%) → exact ceea ce testăm și noi cu `pol_stab`/EPU; justifică verificarea cozilor groase (GED vs Gauss) și a R² mic |
| **Salisu, Lasisi & Tchankam (2022)** | *The European Journal of Finance* | **G7 + Elveția** (CA, FR, DE, IT, JP, CH, UK, US), **lunar**, start pe țară între **01/1899 și 02/1916** (peste un secol de date), EPU/GPR din Baker et al. / Caldara–Iacoviello | Modele predictive **Lewellen** și **Westerlund–Narayan** (cu WTI ca control); split **out-of-sample 75:25**, orizonturi **h = 6, 12, 24 luni**, test **Clark–West** | **Tabelul 2 („With Control GPR”)**, coeficientul lui `GPR` (per unitate de indice): CA **−0,0147**, FR −0,0019 (nesig.), **DE −0,1257\*\*\***, IT **+0,0162\*** (10%!), **JP −0,0894\*\*\***, **CH −0,0286\*\*\***, **UK −0,0181\*\*\***, **US −0,0687\*\*\***. Pe `GPRT` (amenințări): DE −0,1808, JP −0,1466, US −0,0777, dar **UK +0,0350 (semn opus!)**. OOS bate benchmark-ul în special pentru **FR, DE, CH, US** | Arată că efectul riscului politic pe randamente e **predominant negativ**, dar **instabil ca semn și magnitudine între țări** (Italia pozitiv, UK pozitiv pe `GPRT`) → justifică testul nostru de **heterogenitate/interacțiune și dummy UE (Chow)** și așteptarea că o singură pantă globală explică puțin |
| **Elroukh (2026)** *(online 2025)* | *Applied Economics Letters* | Țările **G7**, frecvență de panou temporală (serii de EPU și randamente bursiere) | Test de omogenitate a pantelor (respinge omogenitatea) → **pooled dynamic CCE** (Common Correlated Effects, robust la heterogenitate și dependență cross-sectională) + **Granger panel causality** | Magnitudine raportată explicit în rezumat: **„a one-unit increase in an exogenously constructed EPU shock reduces stock returns by 2.1%”** (o unitate de șoc exogen de EPU reduce randamentele bursiere cu 2,1%); testele Granger pe panel indică faptul că EPU **prezice** randamentele bursiere | Susține semnul negativ așteptat pentru incertitudine și arată importanța **heterogenității pantelor** și a **șocurilor exogene** (nu doar a nivelului indexului) → explică de ce un nivel mediu anual de EPU poate fi slab în cross-section |
| **Wang (2024)** | *The European Journal of Finance* | **30 de piețe bursiere** internaționale, date zilnice separate pe **overnight** (închidere–deschidere) și **intraday** (deschidere–închidere) | Regresii de sentiment (proxy bazat pe componenta overnight a sentimentului) pe randamentele overnight vs intraday, comparativ cross-market | Relație **global negativă** între sentiment și randamentele bursiere (sentimentul ridicat precedă randamente mai mici), **mai puternică pe segmentul intraday** decât pe cel overnight; **heterogenitate ridicată între cele 30 de piețe**, legată de diferențe de **cultură și integritate** instituțională | Justifică atât ipoteza unui efect al sentimentului, cât și **heterogenitatea instituțională** dintre țări (de ce o singură pantă medie pe 80 de țări poate fi aproape de zero) și motivul pentru care efectele de sentiment pot apărea la altă frecvență (zilnic, nu anual) |
| **Gaspar & Xu (2025)** | *International Review of Economics & Finance* | Indici de **încredere a consumatorilor** și randamente bursiere **agregate și pe sectoare** în **Europa, SUA și China**, **lunar**, **ianuarie 2007 – martie 2023** | Analiza cauzalității (teste de tip Granger / cauzalitate în sens de predicție) pe serii agregate și sectoriale, cu comparații regionale și sub-perioade (inclusiv COVID-19) | **Cauzalitate bidirecțională** între încredere și randamente în piețele dezvoltate (atât canalul „încrederea influențează piața”, cât și **efectul de bogăție**: piața mișcă încrederea); **asimetrie în China** (încrederea prezice randamentele, dar nu și invers); efecte **diferite în pandemie (COVID-19)** față de perioadele normale | Fundamentează atât canalul pozitiv **încredere → randamente** (ESI), cât și **endogeneitatea / cauzalitatea inversă** (o limitare majoră a OLS-ului nostru pe date transversale contemporane) și variația în timp a relației |
| **Li, Liu, Liu, Liu & Zhu (2024)** *(online 2023)* | *Australian Economic Papers* | Firme **A-share listate în China**, grup tratat = firme cu legături economice puternice cu **Taiwan** vs grup de control; eveniment = **lansarea accidentală a unei rachete** (Taiwan → direcția Chinei) | **Experiment natural / design cvasi-experimental** (diferențe în diferențe / analiza evenimentului pe șoc exogen de risc politic neanticipat) | Evenimentul produce o **scădere semnificativă și cauzală a prețurilor acțiunilor** firmelor expuse la Taiwan; mecanismul identificat este **creșterea ratei cerute de randament (costului capitalului)** cerută de investitori ca compensație pentru riscul politic suplimentar (nu doar scăderea cash-flow-urilor așteptate) | Cea mai curată dovadă **cauzală** că riscul politic este **prețuit** pe piață → susține teoretic canalul `pol_stab` / risc politic → randamente; arată însă că efectul se vede cel mai clar **în jurul șocurilor neanticipate**, nu neapărat ca nivel static anual al indicilor WGI |
| **Ma, Wei & Gao (2024)** | *International Journal of Financial Studies* | **23.677 observații firmă-an** pentru companii listate în **China**, **2011–2020**; risc politic perceput de firmă (`CPR`) măsurat prin **text mining pe secțiunile MD&A** din rapoartele anuale | Panel **OLS cu efecte fixe de firmă și de an** + **variable instrumentală (IV)** + moderare prin implicarea politică (`PI`) | Variabilele dependente sunt **riscul de crash bursier** (`NCSKEW` și `DUVOL`), **nu randamentul mediu**. Coeficientul lui `CPR` cu controale: **+0,0723\*\*\*** (SE 0,0141) pe `NCSKEW` și **+0,0440\*\*\*** (SE 0,0120) pe `DUVOL` (ambele p < 1%). Cu IV: **+1,4067** și **+1,0534**. Interacțiunea `CPR × PI`: **−0,1499\*\*\*** (SE 0,0217) pe `NCSKEW` și **−0,1017\*\*\*** (SE 0,0168) pe `DUVOL` (implicarea politică **atenuează** riscul) | Două idei cheie pentru A1: (1) efectul politicului poate fi mai vizibil pe **coada distribuției (risc de crash / asimetrie negativă)** decât pe **media** randamentelor; (2) **interacțiunile** (moderatorii instituționali) contează → justifică atât discuția noastră pe cozi groase, cât și testul `esi × pol_stab` |

### 2.2 Cele trei fire tematice și mecanismele economice

1. **Încredere și sentimentul investitorilor → randamente**
   - *Mecanismul clasic:* investitorii mai încrezători cer o primă de risc mai mică, cumpără mai mult și bid-up-uiesc prețurile. La Baker & Wurgler (2006), efectul este **cross-sectional și condiționat**: sentimentul contează mai mult pentru activele greu de evaluat; la sentiment ridicat, aceste active au randamente viitoare mai mici (supraevaluare ulterioară corectată). Wang (2024) găsește o relație globală **negativă** a sentimentului cu randamentele viitoare — opusul relației naive „încredere mare = randament imediat mare” — sugerând **corecția supraevaluării** și diferentele de frecvență (overnight vs intraday). Gaspar & Xu (2025) arată pentru **încrederea consumatorilor** (conceptul cel mai apropiat de proxy-ul nostru ESI) o legătură cu randamentele care este **bidirecțională** în economiile dezvoltate.
   - *Nuanță esențială pentru A1:* **ESI (Economic Sentiment Indicator, Eurostat `ei_bssi_m_r2`) măsoară încrederea economică agregată** (consumatori + sectorul de afaceri), **nu direct sentimentul bursier** al investitorilor instituționali. Este un proxy macro imperfect: dacă randamentele bursiere anticipează ciclul economic cu 6–12 luni, media ESI pe tot anul 2024 poate fi deja „prețuită” în cursurile bursiere.

2. **Incertitudinea politicii economice (EPU) → randamente**
   - *Mecanismul:* incertitudinea face ca firmele să amâne investițiile ireversibile, reduce consumul de durabil, crește cererea de active sigure și crește rata de actualizare aplicată cash-flow-urilor → presiune negativă asupra prețurilor acțiunilor. Canalul invers (prețuri mai mici → scăderea șanselor politicienilor și creșterea EPU) există de asemenea.
   - *Magnitudini comparative:* Chiang (2022) găsește coeficienți negativi aproape universali (15/15 negative în modelul GED-GARCH), dar cu **R² de numai 0,2%–6,6%**; cu șocuri exogene, Elroukh (2026) estimează **−2,1% randament la o unitate de șoc EPU**. Deci semnul negativ e foarte robust **în serii de timp**, dar puterea explicativă pe variația randamentelor e modestă.

3. **Risc politic și geopolitic → randamente și risc de crash**
   - *Mecanismul:* riscul politic/geopolitic afectează atât **cash-flow-urile așteptate** (investiții mai mici — Caldara & Iacoviello, 2022), cât și **rata cerută de actualizare** (investitorii cer primă de risc mai mare pentru a ține active expuse — Li et al., 2024). Rezultatul teoretic pentru nivelul randamentelor poate fi ambiguu într-o singură perioadă: în modelele de echilibru, un risc **mai mare și mai persistent** ridică **prima de risc așteptată** (randamentul așteptat *viitor* crește), în timp ce **materializarea unui șoc negativ** produce o **scădere a prețurilor (randament realizat negativ)**. Această distincție **randament așteptat vs randament realizat într-un an** este esențială pentru interpretarea lui `pol_stab`!
   - *Heterogenitate și risc de coadă:* Salisu et al. (2022) găsesc semn negativ predominant pe GPR pentru G7/Elveția, dar cu excepții semnificative pozitive (Italia, UK pe `GPRT`); Ma et al. (2024) arată că riscul politic perceput de firme prezice mai ales **riscul de crash (`NCSKEW`, `DUVOL`)**, iar efectul e moderat de instituții (implicarea politică atenuează efectul).

### 2.3 Avertisment metodologic: magnitudinile literaturii NU sunt comparabile numeric direct cu ale noastre

Este interzis să comparăm direct, ca și cum ar fi aceeași unitate, de exemplu coeficientul nostru `pol_stab = −1,90` din `m2` cu coeficientul `−1,7804` al EPU din Chiang (2022) sau cu `−2,1%` din Elroukh (2026). Diferențele sunt structurale:

1. **Unități de măsură diferite ale X:**
   - La noi `pol_stab` este scorul **WGI Political Stability and Absence of Violence** (`GOV_WGI_PV.EST`), pe o scală aproximativ **−2,5 … +2,5**, cu deviație standard **0,756** în eșantionul nostru de 80 de țări.
   - La Chiang și Elroukh, EPU este **indice de frecvență a cuvintelor în presă** (sute de puncte de index; Chiang folosește nivelul și `Δln EPU` adică **variația procentuală**, nu nivelul). Un coeficient de −0,0484 pe `Δln EPU` înseamnă −0,00484 log-randament la **+10% variație a EPU**, nu la „1 punct WGI”.
   - La Salisu et al., `GPR` este un indice cu medie 100 pe perioada de bază → −0,0687 pentru SUA înseamnă altă unitate decât WGI.
   - La Ma et al., `CPR` este **proporția cuvintelor de risc politic din textul MD&A al fiecărei firme** (procentaj de frecvență în discursul corporatist), iar Y este `NCSKEW` (skewness negativă realizată a randamentelor zilnice).
2. **Dimensiunea variației diferită (*between* vs *within*):**
   - A1 măsoară **variația *între țări* (*between*), într-un singur an (2024)** — o singură fotografie cross-sectională.
   - Chiang, Salisu et al., Elroukh și Gaspar & Xu măsoară predominant **variația *în timp, în interiorul aceleiași piețe* (*within*), la frecvență lunară**, pe serii de zeci de ani. Un coeficient *within* serii de timp nu trebuie să coincidă cu diferențele structurale *between* țări (țara stabilă poate avea în permanență o primă de risc mai mică și randamente medii diferite de emergente — paradoxul primei de risc / discount-ului structural).
3. **Variabilă dependentă și orizont diferite:**
   - La noi: `CM.MKT.INDX.ZG` = **variația anuală a prețurilor indicelui bursier în dolari SUA (USD price change)** pe un an calendaristic întreg, fără dividende. Conform metadatelor oficiale World Bank (*sourceNote*): *"S&P Global Equity Indices measure the U.S. dollar price change in the stock markets covered by the S&P BMI country indices."* **Consecință majoră:** în `y_return` este inclus și **efectul cursului de schimb față de USD** (deprecierea monedei locale reduce randamentul în USD — de exemplu la Argentina, indicele în pesos a crescut mult mai mult decât +26,8%, dar deprecierea pesului a redus randamentul în USD la +26,8% în ciuda inflației de 219,9%!). Acest canal valutar omis din model (lipsa cursului valutar ca control) este o limitare importantă și explică parte din coeficienții neobișnuiți ai inflației.
   - În literatură: randamente **log cu dividende (total-return) lunare** (Chiang, Salisu), randamente **zilnice segmentate overnight/intraday** (Wang), **crash risk anualizat la nivel de firmă** (Ma et al.).
4. **Design de identificare diferit:**
   - Li et al. (2024) și șocurile exogene din Elroukh (2026) estimează **efecte cauzale ale unor șocuri neanticipate**; regresia noastră OLS pe 80 de țări estimează o **asociere condiționată** între niveluri anuale, fără instrumente exogene și cu risc de endogeneitate.

**Ce se compară legitim (și ce cerem în A1.6.a și secțiunea 5 a infograficului):** **semnul** așteptat, **ordinul de mărime economic al R²-ului** (cât din variația randamentelor e explicat — Chiang dă 2–6% chiar cu t = −49, iar noi avem R² = 7,8%–9,1% nesemnificativ în total!), **heterogenitatea efectelor între țări** (Salisu, Wang) și **prezența efectelor pe cozi vs pe medie** (Ma et al.).

---

## 3. Context, ipoteze cu semne așteptate (înainte de date) și ecuațiile empirice

> **Respectarea regulii profesoarei (Seminarul 7):** această secțiune este scrisă **fără a anticipa rezultatele numerice estimate** — formulează teoria, semnele așteptate și ecuațiile. Confruntarea cu datele este făcută separat, abia în **Secțiunea 4**. (Poate fi preluată direct în secțiunile 1 și 2 ale raportului „fără rezultate”, așa cum cere exercițiul 4 din Seminarul 7.)

### 3.1 Contextul și întrebarea de cercetare: „semnal” vs „zgomot agregat”

Piața bursieră agregă deciziile a mii de investitori heterogeni. Conform **ipotezei pieței eficiente în formă slabă** (Fama) și ideii de *random walk* a prețurilor, schimbările de preț care nu pot fi prevăzute din informația publică trecută ar trebui să semene cu un **zgomot** (șocuri de informație imprevizibile — *innovations*), de multe ori aproximate printr-o distribuție gaussiană datorită Teoremei Limitei Centrale.

Întrebarea proiectului opune două ipoteze generale pentru variația randamentelor bursiere anuale **între țări**:

- **H₁ (ipoteza „semnalului”):** randamentele bursiere anuale reflectă în mod semnificativ și predictibil diferențele de **încredere** (sentiment economic, ESI), de **risc politic** (stabilitate politică WGI, incertitudine EPU) și de **fundamente macro** (creștere economică, inflație, nivel de dezvoltare), fie direct, fie prin interacțiuni între încredere și stabilitatea instituțională.
- **H₀ (ipoteza „zgomotului agregat”):** variația cross-sectională a randamentelor anuale este dominată de șocuri idiosincratice și de factori neobservați în proxy-urile macro alese, astfel încât proxy-urile de încredere și risc politic au **coeficienți mici, nestabili (sensibili la specificație și la outlieri) și statistic nesemnificativi**, iar puterea de predicție *out-of-sample* este nulă sau negativă față de un simplu benchmark naiv (media).

**Clarificare conceptuală importantă (pentru infografic și oral):**
1. În tema proiectului, sintagma „distribuție apropiată de Gauss / random walk” leagă două proprietăți **diferite**: *(a)* imprevizibilitatea randamentelor (absența unui semnal predictibil liniar) și *(b)* forma gaussiană a distribuției. Ele **nu sunt echivalente**: o piață poate fi imprevizibilă (zgomot) și totuși să aibă **cozi groase** (distribuție leptocurtică, ex. GED în Chiang, 2022) și asimetrie. Invers, o variabilă poate fi normal distribuită și totuși predictibilă.
2. Prin urmare, verdictul empiric va separa două întrebări distincte: *(i)* sunt randamentele (și reziduurile) compatibile cu o distribuție gaussiană? și *(ii)* încrederea și riscul politic oferă un **semnal predictibil robust** al randamentului mediu?

### 3.2 Golul de cercetare pe care îl adresează A1

Din sinteza §2 reies patru constatări consistente ale literaturii recente:
1. EPU și riscul geopolitic au efecte **preponderent negative** asupra randamentelor în **serii de timp lunare** (Chiang, 2022; Salisu et al., 2022; Elroukh, 2026), iar riscul politic cauzal reduce prețurile în jurul **șocurilor neanticipate** (Li et al., 2024).
2. Puterea explicativă a acestor efecte chiar în studiile care le găsesc semnificative este **mică în termeni de R²** (Chiang: 0,2%–6,6%), iar efectele sunt **puternic heterogene** între țări și perioade (Salisu et al.: semne opuse pe UK/Italia; Wang: heterogenitate legată de instituții/cultură; Gaspar & Xu: efecte diferite în COVID și bidirecționalitate).
3. Relația dintre sentiment/încredere și randamente poate fi chiar **negativă la nivelul randamentelor viitoare** pentru că sentimentul excesiv creează supraevaluare (Baker & Wurgler, 2006; Wang, 2024), în timp ce efectul de bogăție creează cauzalitate inversă de la piață la încredere (Gaspar & Xu, 2025).
4. Riscul politic se manifestă adesea prin **risc de crash și asimetrie** la nivelul firmelor (Ma et al., 2024), nu doar prin deplasarea mediei randamentelor.

**Golul (ce adaugă A1):** literatura recentă testează preponderent efecte *within* (în timp, în aceeași țară/piață), la frecvență zilnică sau lunară, cu serii lungi sau pe firme individuale, iar studiile transversale pure sunt mai rare. A1 testează dacă aceste relații se regăsesc ca **relații structurale *between* țări** într-o **singură fotografie anuală (2024)** pe un **eșantion larg și global (80 de țări, dezvoltate și emergente)**, folosind indicatori macro instituționali standardizați (WGI, ESI Eurostat, EPU) și verificând dacă semnalul supraviețuiește **diagnosticii econometrice** (heteroscedasticitate, neliniaritate, outlieri) și **testului predictiv out-of-sample** (split 70/30, CV imbricat, stabilitate pe seed-uri).

### 3.3 Variabilele, sursele și deciziile privind valorile lipsă (înainte de estimare)

| Rol | Variabilă în script | Definiție și unitate | Sursă / cod | N non-NA în A1 | Justificarea includerii / excluderii |
|---|---|---|---|---|---|
| **Y** | `y_return` | Variație anuală a indicelui bursier principal (% YoY, prețuri în USD, S&P BMI) | World Bank `CM.MKT.INDX.ZG` | **80** | Singurul Y comun tuturor celor 80 de țări |
| **X interes 1** | `pol_stab` | Stabilitate politică și absența violenței (scor standardizat ≈ −2,5 … +2,5) | World Bank WGI `GOV_WGI_PV.EST` | **80** | Proxy instituțional global de risc politic (invers semn al riscului: valoare mai mare = stabilitate mai mare) |
| **X interes 2** | `esi` | Economic Sentiment Indicator (medie anuală din lunar SA; media UE = 100) | Eurostat `ei_bssi_m_r2` | **26** (54 NA) | În A1 sunt 26 de țări UE (din UE-27 lipsește doar MLT; LVA e în A1, dar nu are ESI). Sub-eșantionul cu ESI non-NA are **26 țări = 25 UE (fără LVA și fără MLT) + Turcia** → folosit în sub-eșantion și în interacțiune, nu în modelul de bază pe 80 țări |
| **X interes 3** | `epu` | Indice de incertitudine a politicii economice (medie anuală din lunar) | Baker–Bloom–Davis (`policyuncertainty.com`) | **19** (61 NA) | Doar 19 țări din eșantion au indice EPU → folosit **exclusiv ca analiză de robustețe pe sub-eșantion** |
| **Control** | `gdp_growth` | Creșterea PIB real (% anual) | World Bank `NY.GDP.MKTP.KD.ZG` | **80** | Ciclu economic real comun → inclus în toate modelele |
| **Control** | `inflation` | Inflația prețurilor de consum CPI (% anual) | World Bank `FP.CPI.TOTL.ZG` | **80** | Presiune de preț / șoc monetar → inclus în toate modelele |
| **Control** | `gdp_pc` / `log_gdp_pc` | PIB pe locuitor (USD curenți), respectiv logaritmul natural | World Bank `NY.GDP.PCAP.CD` | **80** | Nivelul dezvoltării și maturitatea pieței de capital → `gdp_pc` în `m1`, `log(gdp_pc)` în `m2` |
| **Control testat separat** | `unemployment` | Rata șomajului (% din populația activă totală) | World Bank `SL.UEM.TOTL.NE.ZS` | **65** (15 NA) | **NU se pune în modelul de bază**, deoarece ar reduce eșantionul de la 80 la 65 de țări; este testat în modelul de robustețe `m2_unemp` |
| **Control nefolosit** | `lending_rate` / `interest_rate_3m` | Rate ale dobânzii bancare / dobânda pe 3 luni | World Bank `FR.INR.LEND` / Eurostat `irt_st_m` | **30** (50 NA) / **7** (73 NA) | **Acoperire mult prea redusă** (30, respectiv doar 7 țări) — includerea lor ar distruge comparabilitatea eșantionului și ar distorsiona compoziția țărilor |
| **Dummy** | `dummy_ue` | = 1 dacă țara face parte din UE-27 în 2024, 0 altfel | Construit în script (`eu_iso3`, 26 de țări cu 1 în eșantion) | **80** | Testează apartenența instituțională europeană |

*Notă de rigoare metodologică:* justificarea excluderii șomajului și a ratelor dobânzii din modelul principal este **strict empirică și legată de acoperirea datelor** (65, respectiv 30 și 7 observații non-lipsă, față de 80 pentru `m1` și `m2`), nu o alegere arbitrară după semnificație.

### 3.4 Ecuațiile estimate în `script.R`, semnele așteptate și motivarea ML

Fie $i = 1, \dots, N$ țara. Ecuațiile de mai jos corespund **exact** formulelor `lm()` din `Aplicatie1/script.R`:

1. **Modelul de bază cu PIB/locuitor în nivel (`m1`, N = 80):**
   $$Y_i = \beta_0 + \beta_1\,\text{pol\_stab}_i + \beta_2\,\text{gdp\_growth}_i + \beta_3\,\text{inflation}_i + \beta_4\,\text{gdp\_pc}_i + u_i$$
   *(în `script.R`: `lm(y_return ~ pol_stab + gdp_growth + inflation + gdp_pc, data = a1)`)*

2. **Modelul de bază cu PIB/locuitor logaritmat (`m2`, N = 80):**
   $$Y_i = \beta_0 + \beta_1\,\text{pol\_stab}_i + \beta_2\,\text{gdp\_growth}_i + \beta_3\,\text{inflation}_i + \beta_4\,\ln(\text{gdp\_pc}_i) + u_i$$
   *(în `script.R`: `lm(y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc, data = a1)`)*

3. **Forma polinomială neliniară (`m3`, respectiv varianta centrată `m3_c`, N = 80):**
   $$Y_i = \beta_0 + \beta_1\,\text{pol\_stab}_i + \beta_2\,\text{gdp\_growth}_i + \beta_3\,\text{inflation}_i + \beta_4\,\ln(\text{gdp\_pc}_i) + \beta_5\,[\ln(\text{gdp\_pc}_i)]^2 + u_i$$
   *(în `script.R`: `y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc + I(log_gdp_pc^2)`; centrarea `log_gdp_pc_c = log_gdp_pc - mean(log_gdp_pc)` nu schimbă fit-urile, ci doar reduce coliniaritatea structurală și face coeficientul principal interpretabil la media X).*

4. **Sub-eșantionul încrederii ESI (`m_esi`, N = 26):**
   $$Y_i = \beta_0 + \beta_{\text{esi}}\,\text{esi}_i + \beta_1\,\text{pol\_stab}_i + \beta_2\,\text{gdp\_growth}_i + \beta_3\,\text{inflation}_i + \beta_4\,\ln(\text{gdp\_pc}_i) + u_i$$

5. **Sub-eșantionul incertitudinii EPU (`m_epu`, N = 19):**
   $$Y_i = \beta_0 + \beta_{\text{epu}}\,\text{epu}_i + \beta_1\,\text{pol\_stab}_i + \beta_2\,\text{gdp\_growth}_i + \beta_3\,\text{inflation}_i + \beta_4\,\ln(\text{gdp\_pc}_i) + u_i$$

6. **Apartenența la UE (`m_ue`, N = 80) și testul de stabilitate a structurii (Chow):**
   $$Y_i = \beta_0 + \delta\,\text{dummy\_ue}_i + \beta_1\,\text{pol\_stab}_i + \beta_2\,\text{gdp\_growth}_i + \beta_3\,\text{inflation}_i + \beta_4\,\ln(\text{gdp\_pc}_i) + u_i$$
   *(Extensie completă `m_ue_full` cu interacțiuni ale tuturor regresorilor cu `dummy_ue` → test Chow `anova(m2, m_ue_full)` și test Wald cu erori HC1.)*

7. **Interacțiunea încredere × stabilitate politică (`m_inter` necentrat și `m_inter_c` centrat, N = 26):**
   $$Y_i = \beta_0 + \beta_{\text{esi}}\,\text{esi}_i + \beta_1\,\text{pol\_stab}_i + \beta_{\text{int}}\,(\text{esi}_i \times \text{pol\_stab}_i) + \beta_2\,\text{gdp\_growth}_i + \beta_3\,\text{inflation}_i + \beta_4\,\ln(\text{gdp\_pc}_i) + u_i$$
   *(în varianta `m_inter_c`: `esi_c = esi - mean(esi)`, `pol_stab_c = pol_stab - mean(pol_stab)`; efectul marginal al lui `esi` la nivelul $s$ al stabilității politice este $\beta_{\text{esi}} + \beta_{\text{int}}\cdot s$ și se testează cu **metoda delta** și matrice de varianțe-covarianțe HC1 — funcția `efect_liniar()` din script, conform Seminarului 8).*

#### Semnele așteptate stabilite A PRIORI (din literatură, înainte de a privi coeficienții)

| Parametru / coeficient | Semn așteptat **ex ante** | Justificarea teoretică și din literatură (NU din datele noastre) | Grad de convingere a priori |
|---|---|---|---|
| `pol_stab` ($\beta_1$ în `m1`/`m2`) | **Pozitiv (> 0)** — stabilitate mai mare ⇒ randament anual mai mare (sau echivalent: risc politic mai mic ⇒ randament realizat mai puțin penalizat) | Stabilitatea instituțională reduce incertitudinea privind proprietatea, taxele și reglementarea → investiții mai mari (Caldara & Iacoviello, 2022) și prima de risc cerută mai mică; șocurile de risc politic materializat scad prețurile (Li et al., 2024). **Rezervă teoretică cunoscută a priori:** în echilibru, țările cu risc structural mai mare pot oferi *prima de risc mai mare* ex-ante, iar WGI măsoară **percepția medie** de stabilitate, nu un șoc neanticipat → efectul liniar pe *between* poate fi slab | Medie (semn clar din canalul riscului realizat, dar slab testabil pe nivel static WGI) |
| `esi` ($\beta_{\text{esi}}$ în `m_esi`) | **Pozitiv (> 0)** | Încrederea economică mai mare stimulează consumul și investițiile și reduce prudența investitorilor → canal pozitiv sprijinit de Gaspar & Xu (2025) (primul sens al cauzalității) | Medie-scăzută (ESI e sentiment economic, nu strict bursier, iar Baker–Wurgler/Wang arată că excesul de sentiment poate preceda corecții) |
| `epu` ($\beta_{\text{epu}}$ în `m_epu`) | **Negativ (< 0)** | Incertitudinea politicii economice amână investițiile, crește costul capitalului și reduce randamentele: Chiang (2022) (15/15 coeficienți negativi), Elroukh (2026) (−2,1% la șoc exogen); analog GPR negativ la Salisu et al. (2022) | **Ridicată** pentru semnul negativ al EPU, dar **moderată** pentru magnitudine (R² mic la Chiang) |
| Interacțiunea `esi × pol_stab` ($\beta_{\text{int}}$) | **Pozitiv (> 0)** | Efectul benefic al încrederii economice ar trebui să fie mai puternic în țările cu instituții/stabilitate politică solidă, care protejează investițiile de expropriere și de risc politic (raționament analog modulatorilor instituționali din Ma et al., 2024) | Scăzută-moderată (ipoteză exploratorie de moderare; Wang 2024 și Salisu 2022 sugerează heterogenitate, nu neapărat de acest semn) |
| `dummy_ue` ($\delta$) | **Pozitiv (> 0)** sau aproape de zero (convergență instituțională UE) | Integrarea instituțională, protecția investitorilor și mobilitatea capitalului în UE ar trebui să susțină piețele de capital; dar 2024 include diferențe mari de ciclu între UE și non-UE (ex. SUA/India vs Germania) | Scăzută |
| `gdp_growth` ($\beta_2$) | **Pozitiv (> 0)** | Creșterea economică crește profiturile corporatiste așteptate → susține prețurile acțiunilor (deși piețele anticipează PIB-ul viitor, nu PIB-ul curent) | Medie |
| `inflation` ($\beta_3$) | **Negativ (< 0)** sau ambiguu | Inflația ridicată erodează puterea de cumpărare, crește costul capitalului și tensionează politica monetară (semn negativ așteptat). **Ambiguitate teoretică:** o inflație moderată poate însoți o expansiune a cererii, iar pentru firmele cu putere de piață profiturile nominale cresc cu prețurile | Scăzută (semn ambiguu) |
| `gdp_pc` ($\beta_4$ în `m1`) și `log_gdp_pc` ($\beta_4$ în `m2`) | **Ambiguu** | Țările dezvoltate au piețe mai lichide și mai stabile (volatilitate mai mică, dar și prime de risc mai mici), în timp ce emergentele pot avea atât randamente explozive, cât și prăbușiri → nivelul PIB/locuitor nu are un semn teoretic unic pe randamentul anual | Scăzută |
| Termenul pătratic `I(log_gdp_pc^2)` ($\beta_5$ în `m3`) | Nespecificat ferm (test de neliniaritate / formă funcțională) | Testăm dacă relația dintre dezvoltare și randament e neliniară (ex. curbură U sau invers U). Testul RESET verifică global omiterea unor forme neliniare | Exploratoriu |

**Așteptare globală legată de întrebarea proiectului:** având în vedere R²-urile mici din Chiang (2022) (2–6,6% chiar la serii lunare de 30 de ani cu t-uri de ordinul zecilor), heterogenitatea din Salisu et al. (2022) și Wang (2024) și natura statică *between* a lui WGI, ne așteptăm a priori ca, **pe cross-sectionul anului 2024**, modelul OLS să aibă **R² mic (sub 15–20%)** și să lase **peste 80% din variație neexplicată** — ceea ce ar constitui un argument puternic pentru componenta de **zgomot agregat**, chiar dacă distribuția empirică a randamentelor s-ar dovedi non-gaussiană (cozi groase).

#### Motivarea integrării tehnicilor de Machine Learning (cerința A1.1.b)

De ce nu ne oprim la OLS și ce anume aduce ML (Ridge, Lasso, Elastic Net cu `glmnet`)?

1. **Scop diferit (inferență vs predicție):** OLS optimizează ajustarea în eșantion pentru a estima parametri cu semnificație economică interpretabilă ($\hat\beta$) cu teste statistice; modelele de regularizare optimizează în primul rând **acuratețea out-of-sample** (generalizarea pe date nevăzute).
2. **Bias–variance trade-off într-un eșantion mic cu zgomot mare:** la N = 80 (și doar 56 de observații de train în splitul 70/30), OLS poate supraajusta zgomotul specific unor țări outlieri, având varianță mare pe test. Ridge adaugă penalizarea $\lambda \sum \beta_j^2$ (restrânge coeficienții spre zero fără a-i anula exact — reduce varianța), Lasso adaugă $\lambda \sum |\beta_j|$ (poate anula exact coeficienții unor variabile slabe → **selecție automată de variabile**), iar Elastic Net combină cele două penalizări ($\alpha \in (0,1)$).
3. **Standardizarea în `glmnet` și comparația corectă între predictori:** `glmnet` **standardizează intern** predictorii (z-score pe eșantionul de antrenare al fiecărui fold!) înainte de penalizare și returnează coeficienții pe scara originală — esențial pentru ca penalizarea să nu depindă de unitatea de măsură (USD la `gdp_pc` vs puncte procentuale la `inflation`). De asemenea, modelele liniare penalizate sunt un **benchmark de referință minim** pentru a verifica dacă există vreo structură liniară de predicție; dacă nici măcar acestea nu bat media (sau aleg $\lambda$ la capătul maxim al grilei → pante contractate la zero), e un indiciu puternic că semnalul liniar disponibil în date este foarte slab.

---

## 4. Validarea empirică în A1: confirmăm sau infirmăm literatura?

> Toate cifrele de mai jos provin **direct din rularea `Aplicatie1/script.R`** (fără modificări manuale) și se regăsesc în fișierele CSV din `Aplicatie1/outputs/`. Conform regulilor de rigoare stabilite, la fiecare test de semnificație precizăm explicit dacă p-value-ul este **p OLS** (erori standard clasice, homoscedastice) sau **p HC1** (erori standard robuste la heteroscedasticitate, `sandwich::vcovHC(..., type = "HC1")`).

### 4.1 Distribuția randamentelor: respingem gaussiana („Gauss”), dar nu confundăm forma cu imprevizibilitatea

- **Eșantion:** 80 de țări, anul 2024. `y_return`: medie **5,92%**, mediană **3,40%**, deviație standard **20,34** puncte procentuale (pp), minim **−31,38%** (Brazilia), maxim **+73,82%** (Kenia).
- **Asimetrie și boltire:** skewness (moment) = **1,019** (asimetrie pozitivă puternică — cozi drepte lungi), kurtosis = **5,220** (leptocurtoză — **cozi groase**, față de 3 la normală).
- **Teste de normalitate pe `y_return`:**
  - **Shapiro–Wilk:** W = 0,9237, **p = 0,000142** → respingem ferm normalitatea.
  - **Jarque–Bera** (funcția manuală `jarque_bera()` din script): statistica **30,27**, **p = 2,68 × 10⁻⁷** → respingem ferm normalitatea.
- **Concluzie pentru H₀/H₁:**
  - Varianta strictă a zgomotului **gaussian** este **infirmată de date**: randamentele anuale nu vin dintr-o distribuție normală. Aceasta este de altfel în acord cu literatura financiară modernă — Chiang (2022) este nevoit să folosească distribuția **GED** (Generalized Error Distribution) tocmai pentru că seriile de randamente au cozi mai groase decât Gauss.
  - Însă **respingerea normalității NU infirmă ideea de „zgomot” în sensul imprevizibilității**: un proces imprevizibil alimentat de șocuri rare dar mari (tip risc de crash studiat de Ma et al., 2024) produce tocmai o distribuție asimetrică cu cozi groase.

### 4.2 Modelele de bază (`m1`, `m2`) și diagnosticul econometric complet

#### Coeficienții estimați (p OLS vs p HC1)

| Termen | `m1` (gdp_pc nivel) Estimare | `m1` **p OLS** | `m1` **p HC1** | `m2` (log PIB/loc) Estimare | `m2` **p OLS** | `m2` **p HC1** | IC 95% **HC1** pentru `m2` |
|---|---|---|---|---|---|---|---|
| `(Intercept)` | 4,979 | 0,313 | 0,230 | 35,047 | 0,209 | 0,174 | [−15,84; +85,94] |
| **`pol_stab`** | **−4,316** | **0,247** | **0,442** | **−1,900** | **0,658** | **0,720** | **[−12,40; +8,60]** |
| `gdp_growth` | +0,898 | 0,410 | 0,355 | +0,641 | 0,563 | 0,488 | [−1,19; +2,47] |
| `inflation` | +0,0879 | 0,348 | **0,033** | +0,0816 | 0,380 | **0,048** | [+0,0009; +0,1624] |
| `gdp_pc` (USD) / `log_gdp_pc` | −0,0000455 (per 1 USD) | 0,630 | 0,538 | −3,183 | 0,254 | 0,217 | [−8,27; +1,91] |

- **Interpretarea coeficientului cheie `pol_stab`:** în `m1`, un punct suplimentar de stabilitate politică WGI este asociat cu **−4,32 pp** randament anual (semn **opus** celui așteptat a priori pozitiv!), cu SE OLS = 3,70 (**p OLS = 0,247**) și SE HC1 = 5,58 (**p HC1 = 0,442**); IC 95% HC1 = **[−15,43; +6,80]** pp.
- În `m2`, `pol_stab` = **−1,90 pp** per punct WGI (în continuare semn negativ neașteptat), SE OLS = 4,28 (**p OLS = 0,658**), SE HC1 = 5,27 (**p HC1 = 0,720**), IC 95% HC1 = **[−12,40; +8,60]**.
- **Semnificația intervalelor:** intervalele includ 0 **și** o gamă largă de efecte (de la −12,4 pp până la +8,6 pp). Corect este să spunem: **„nu găsim dovezi de un efect liniar robust; nu putem exclude efecte moderate în oricare direcție la acest N”**, **nu** „am dovedit că efectul este exact zero”. Semnul negativ punctual este de asemenea **instabil** (vezi robustețea §4.4).

#### Diagnosticul în ordinea regulilor profesoarei (Seminarul 7)

*Ordinea aplicată în script și la oral:* **RESET (formă funcțională) → Cook (observații influente) → VIF (multicoliniaritate) → Breusch–Pagan + White (heteroscedasticitate) + HC1 mereu + Wald F robust → Shapiro/JB + QQ (normalitate reziduuri)**. Pentru autocorelare există rând explicit în `a1_diagnostice.csv`: **„NETESTAT — date cross-section”** (testul Durbin–Watson se aplică seriilor ordonate în timp, nu țărilor ordonate alfabetic!).

| Indicator | `m1` (N = 80, k = 4) | `m2` (N = 80, k = 4) | `m3` polinomial (N = 80, k = 5) | Interpretare |
|---|---|---|---|---|
| R² / **R² ajustat** | 7,77% / **2,85%** | 9,09% / **4,24%** | 10,66% / **4,63%** | Sub 10% din variație e explicată liniar; `m3` explică în plus doar 1,57 pp pentru 1 regresor suplimentar |
| **AIC** | **713,55** | **712,40** | **713,00** | `m1` și `m2` sunt **nepreîncuibare** (au `gdp_pc` diferit) → comparare AIC: `m2` câștigă de **1,15** puncte (diferență mică!) |
| Test F global clasic | **p OLS = 0,1885** | **p OLS = 0,1238** | **p OLS = 0,1303** | Modelul global **nu e semnificativ** nici în testul OLS clasic (p > 0,10) |
| **Wald F robust HC1** (`car::linearHypothesis`) | F = 2,476, **p HC1 = 0,0513** | F = 2,134, **p HC1 = 0,0848** | F = 1,567, **p HC1 = 0,18** | Cu erori HC1, modelul e semnificativ doar marginal la pragul de 10% (`m2` p = 0,085), dar nesemnificativ la 5% |
| **RESET** (`lmtest::resettest`, puteri 2:3 ale fitted-ului) | F = 0,180, **p = 0,836** | F = 0,144, **p = 0,866** | F = 2,748, **p = 0,071** | Liniaritatea **nu e respinsă** pentru `m1` și `m2`. La `m3`, testul RESET devine marginal (p = 0,071), dar termenul pătrat adăugat are **p OLS = 0,257** și **p HC1 = 0,447** → **RESET nu prinde pătratul specific de PIB** (RESET testează pătrate/produse ale *fitted*-ului, nu un pătrat anume), iar AIC se înrăutățește (713,00 > 712,40). `anova(m2, m3)` dă **p OLS = 0,257** |
| **VIF maxim** (`car::vif`, `type = "terms"`) | **1,54** | **2,20** | **262,92** (și 254,68 pentru pătrat) | `m1` și `m2` nu au multicoliniaritate. `m3` are coliniaritate **structurală (matematică)** între `log_gdp_pc` și `log_gdp_pc²` (valori log în jurul lui 9,5 → pătratul e aproape proporțional cu termenul liniar), nu multicoliniaritate economică periculoasă |
| **Breusch–Pagan** (`lmtest::bptest`) | χ² = 21,95, **p = 0,000205** | χ² = 24,97, **p = 5,09 × 10⁻⁵** | χ² = 31,23, **p = 8,44 × 10⁻⁶** | **Heteroscedasticitate puternică** → este **obligatorie** raportarea erorilor robuste **HC1** (`vcovHC`) și a testului Wald F |
| **White** (`test_white()`, forma completă: X simple + pătrate + produse perechi, df = 14) | χ² = 38,44, **p = 0,000446** | χ² = 40,98, **p = 0,000179** | χ² = 43,86, **p = 6,23 × 10⁻⁵** | Confirmă eteroscedasticitatea (și posibile legături neliniare în varianță, nu neapărat în medie) |
| **Shapiro–Wilk** pe reziduuri | W = 0,9459, **p = 0,00203** | W = 0,9509, **p = 0,00387** | W = 0,9582, **p = 0,0105** | Respingem normalitatea reziduurilor → se preferă SE robuste / bootstrap și IC cu prudență |
| **Jarque–Bera** pe reziduuri (functia `jarque_bera`) | JB = 10,78, **p = 0,00457** | JB = 8,79, **p = 0,0123** | JB = 9,01, **p = 0,0110** | Confirmă non-normalitatea reziduurilor (cozi groase — compatibil cu tema zgomotului non-gaussian) |
| **Autocorelare (Durbin–Watson)** | **NETESTAT** (cross-section) | **NETESTAT** (cross-section) | **NETESTAT** (cross-section) | Corect metodologic; ordinarea țărilor nu are dimensiunea timpului |

*Notă despre `tseries::jarque.bera.test` vs funcția noastră `jarque_bera()`:* la oral putem menționa că diferența minoră numerică vine de la estimarea dispersiei (`sd(x)` cu numitor `n − 1` în funcția noastră, față de momentul centrat cu numitor `n` în `tseries`); pe reziduurile lui `m1` `tseries` ar da X² = 12,16 (**p = 0,0023**), deci **concluzia de respingere a normalității este identică**.

### 4.3 Outlieri (Cook), inflația fragilă și instabilitatea semnului lui `pol_stab` (robustețe)

- **Observații influente:** pragul profesoarei este $D_i > 4/n = 4/80 = 0{,}05$. Distanța maximă a lui Cook în `m2` este **1,186** (de peste 23 de ori peste prag!). **9 țări** depășesc pragul 4/n: **Argentina (ARG), Bangladesh (BGD), Israel (ISR), Kenia (KEN), Liban (LBN), Sri Lanka (LKA), Nigeria (NGA), Pakistan (PAK), Zambia (ZMB)** — în principal economii cu crize monetare, războaie sau rally-uri speculative extreme. Conform regulii profesoarei, **nu eliminăm automat** observațiile; le **semnalăm** și facem **analiză de sensibilitate** cu și fără ele (`a1_cook_m2.png`).
- **Semnul lui `pol_stab` se schimbă în funcție de specificație și de țările influente** (tabelul de robustețe din `a1_robustete.csv`):

| Specificație (obiect R) | N | `pol_stab` coef. | `pol_stab` **p OLS** | `pol_stab` **p HC1** | `inflation` coef. | `inflation` **p OLS** | `inflation` **p HC1** | R² ajustat |
|---|---|---|---|---|---|---|---|---|
| `m1` bază (`m1_baza_gdp_pc`) | 80 | **−4,32** | 0,247 | 0,442 | +0,088 | 0,348 | **0,033** | 2,85% |
| `m2` bază (`m2_baza_log_gdp_pc`) | 80 | **−1,90** | 0,658 | 0,720 | +0,082 | 0,380 | **0,048** | 4,24% |
| `m1` fără ARG (`m1_fara_ARG`) | 79 | **−5,50** | 0,182 | 0,344 | **−0,099** | 0,729 | 0,758 | 2,09% |
| `m2` fără ARG (`m2_fara_ARG`) | 79 | **−3,05** | 0,501 | 0,583 | **−0,136** | 0,634 | 0,677 | 3,71% |
| `m2` + șomaj (`m2_plus_somaj_65tari`) | 65 | **+6,14** | 0,162 | 0,315 | +0,137 | 0,109 | **0,00065** | 1,20% |
| `m2` fără cei 9 Cook (`m2_fara_Cook9`) | 71 | **+3,43** | 0,377 | 0,407 | +0,066 | 0,777 | 0,770 | 1,60% |

- **Trei lecții majore pentru discuții (A1.6):**
  1. **Inflația cu p HC1 = 0,033 (`m1`) și 0,048 (`m2`) este un artefact statistic al unui singur outlier — Argentina** (inflație **219,88%** în 2024, randament bursier nominal +26,8%). Coeficientul său este **pozitiv** (+0,082 pp randament la +1 pp inflație — contrar intuiției „inflația omoară piața”), pentru că în Argentina hiperinflația nominală se traduce simultan în creșteri nominale mari ale cursului acțiunilor. Scoțând **doar Argentina**, inflația devine **negativă** și complet nesemnificativă (**p HC1 = 0,758** în `m1` fără ARG, **0,677** în `m2` fără ARG). Chiar și cu șomaj adăugat, p HC1 = 0,00065 al inflației provine din dispersia extremă a inflației (sd = 25,73 pp, datorată tot ARG). Aici **p OLS (0,35–0,38) era mult mai onest decât p HC1 în a semnala fragilitatea** — un exemplu excelent de ce coeficienții robusti trebuie verificați cu diagnosticul de influență (Cook), nu citiți mecanic după p-value!
  2. **`pol_stab` nu e semnificativ NICIODATĂ** (toate cele 6 coloane au p OLS între 0,16 și 0,66 și p HC1 între 0,31 și 0,72), dar **schimbă semnul de la −5,50 la +6,14** atunci când scoatem țările în criză sau adăugăm șomajul. Semnul instabil + p mare = absența unui semnal stabil al stabilității politice asupra randamentului mediu anual.
  3. Scăzând cele 9 țări Cook, `gdp_growth` devine marginal semnificativ cu HC1 (+1,68 pp la +1 pp creștere PIB, p OLS = 0,059, **p HC1 = 0,041**), dar **R² ajustat scade de la 4,24% la 1,60%** — deci nu descoperim un model explicativ puternic, ci doar că țările cu șocuri extreme stăpânesc varianța reziduală.

### 4.4 Neliniaritate (`m3` / `m3_c`) și centrarea: testul `VIF` vs semnificația economică (Seminarul 8)

- **`m3` necentrat vs `m3_c` centrat:** în `m3_c` definim `log_gdp_pc_c = log_gdp_pc − mean(log_gdp_pc)` și estimăm `y_return ~ pol_stab + gdp_growth + inflation + log_gdp_pc_c + I(log_gdp_pc_c^2)`.
  - **Ce se schimbă:** VIF-ul lui `log_gdp_pc` scade de la **262,92 la 2,25**, iar al pătratului de la **254,68 la 1,27**! Erorile standard și p-value-urile termenilor pătratici rămân aceleași (pentru pătrat, p OLS = 0,257, p HC1 = 0,447). Coeficientul pătratului rămâne **1,7819**.
  - **Ce NU se schimbă:** valorile prezise (`fitted(m3) == fitted(m3_c)` până la precizia mașinii), **R² = 10,66%**, R² ajustat = 4,63%, AIC = 713,00 și reziduurile sunt **identice**. Centrarea schimbă doar **parametrizarea** (baza de coordonate), nu clasa modelelor ajustate.
  - **Interpretarea corectă a termenilor în `m3` și `m3_c`:** în `m3` necentrat, coeficientul lui `log_gdp_pc` (**−37,53**) este panta **la `log_gdp_pc = 0`**, adică la un PIB pe locuitor de **1 USD** — o valoare absurd de departe de eșantion (PIB/locuitor minim mult peste 1 USD)! De aceea nu interpretăm niciodată `β4` izolat într-un polinom de gradul 2. În `m3_c`, coeficientul lui `log_gdp_pc_c` (**−2,67**, p OLS = 0,342, p HC1 = 0,255) este direct **panta marginală la media `log_gdp_pc`** (= 9,779, adică la ≈ 17.666 USD), deoarece $dY/d(\ln x) = \beta_4 + 2\beta_5 \bar{x} = -37{,}5251 + 2(1{,}78187)(9{,}7794) = -2{,}6738$.
  - **Efectele marginale ale `log_gdp_pc` calculate cu metoda delta + SE HC1** (`efect_liniar()`, exportate în `a1_efecte_marginale.csv`, cu `df = 74`):

| Punct de evaluare | `log_gdp_pc` (x) | PIB/locuitor corespunzător (USD) | Efect marginal $\hat\beta_4 + 2\hat\beta_5 x$ | SE HC1 | **p HC1** | IC 95% HC1 |
|---|---|---|---|---|---|---|
| Q1 (25%) | 8,878 | 7.173 | **−5,89** | 4,72 | **0,216** | [−15,28; +3,51] |
| **Media** | 9,779 | 17.666 | **−2,67** | 2,33 | **0,255** | [−7,32; +1,97] |
| Mediana (50%) | 10,067 | 23.551 | **−1,65** | 2,73 | **0,548** | [−7,10; +3,80] |
| Q3 (75%) | 10,825 | 50.273 | **+1,05** | 5,48 | **0,848** | [−9,87; +11,98] |

    Toate efectele marginale sunt **nesemnificative statistic** (toate p HC1 între 0,22 și 0,85)! Diferența între pătratul testat individual (p HC1 = 0,447) și RESET (p = 0,071) se explică prin puterea statistică foarte mică și prin faptul că RESET agregă pătratul și cubul valorilor fitted.
  - **Punctul de întoarcere estimat:** $x^* = -\hat\beta_4 / (2\hat\beta_5) = 37{,}5251 / (2 \times 1{,}78187) = 10{,}53$ în log → $\exp(10{,}53) \approx \mathbf{37.410\ USD}$ PIB pe locuitor. Deși pare un prag optim sofisticat, **aproximativ 70% dintre țările din eșantion se află sub acest punct**, iar curba în intervalul dominant de date este aproape plată și nesemnificativă (vezi `a1_neliniaritate_m3.png` și intervalele largi de încredere ale curbei). Neliniaritatea nu salvează modelul explicativ.

### 4.5 Variabilele centrale ale temei: încredere (ESI), incertitudine (EPU), apartenența UE și interacțiunea

#### a) Încrederea economică — modelul `m_esi` pe sub-eșantionul de 26 de țări (25 UE + Turcia)

- Eșantion: **N = 26** (În `A1` sunt **26 de țări UE** — lipsește doar Malta; Letonia (LVA) este în `A1`, dar nu are date ESI, astfel încât sub-eșantionul ESI conține **25 UE + Turcia**).
- `esi` (media pe 12 luni SA în 2024): medie **98,06**, deviație standard **5,62**, interval observat **[86,28; 107,32]**. În acest sub-eșantion `sd(pol_stab)` este doar **0,427** (față de 0,756 global) — stabilitatea politică variază mult mai puțin între țările europene, deci și puterea de a identifica efectul ei scade.
- Coeficientul lui `esi` în `m_esi` (`y_return ~ esi + pol_stab + gdp_growth + inflation + log_gdp_pc`): **β̂_esi = +0,0278** (SE OLS = 0,742, **p OLS = 0,971**; SE HC1, **p HC1 = 0,958**).
  - Corelația simplă brută între `esi` și `y_return` este +0,24 (pozitivă), dar dispare **complet** după introducerea controalelor (coeficientul aproape de zero: t OLS = 0,037).
  - **Magnitudine economică:** chiar luând punctul estimat nuanțat, **+1 deviație standard a ESI (5,62 puncte)** mișcă randamentul prezis cu doar `0,0278 × 5,62` = **+0,156 pp**, ceea ce reprezintă **1,2%** din deviația standard a randamentelor în acest sub-eșantion (**12,96 pp**)!
  - R² ajustat al lui `m_esi` este **−5,67%** (negativ → modelul prezice mai prost decât simpla medie chiar în eșantion, după penalizarea gradelor de libertate!). Testul RESET pe `m_esi` dă **p = 0,262** (nu indică neliniaritate mascată).

#### b) Incertitudinea politicii economice — modelul `m_epu` pe sub-eșantionul de 19 țări

- Eșantion: **N = 19** (cele 19 țări din A1 prezente în `All_Country_Data.xlsx`).
- Coeficientul lui `epu` în `m_epu` (`y_return ~ epu + pol_stab + gdp_growth + inflation + log_gdp_pc`): **β̂_epu = +0,02605** (SE OLS = 0,0378, **p OLS = 0,503**; **p HC1 = 0,385**), R² ajustat = **4,0%**.
  - Semnul punctual este **pozitiv**, adică **opus semnului negativ așteptat a priori** (și opus celor 15 coeficienți negativi din Chiang, 2022). Corelația brută simplă este tot pozitivă, foarte mică (**r = +0,06**).
  - Totuși, fiind estimat pe doar 19 țări și fiind complet nesemnificativ (p OLS = 0,50, p HC1 = 0,39), nu putem concluziona că „EPU crește randamentele” — concluzia corectă este că **pe 19 țări în 2024, EPU nu oferă niciun semnal negativ detectabil al nivelului anual al randamentelor**.

#### c) Apartenența la UE — `m_ue` și testele Chow / Wald robuste (Seminarul 8)

- **Diferența brută de medii:** țările UE din eșantion (n = 26) au avut în 2024 un randament mediu de **0,388%**, în timp ce cele non-UE (n = 54) au avut **8,580%** — diferență brută de **−8,19 pp** în defavoarea UE (în grupul non-UE au intrat piețe cu randamente anuale foarte mari în 2024, precum SUA +23,3%, Argentina +26,8%, India +13,2% sau Turcia +11,3%, în timp ce în UE Franța a avut −2,15%, deși Germania a avut +18,85%).
- **`m_ue`** (`y_return ~ pol_stab + dummy_ue + gdp_growth + inflation + log_gdp_pc`): după ce ținem cont de controale, coeficientul `dummy_ue` scade la **−2,64 pp** (SE OLS = 5,45, **p OLS = 0,629**; SE HC1, **p HC1 = 0,493**), R² ajustat = 3,25%. Cea mai mare parte a diferenței brute de −8,19 pp se explică deci prin controalele macro/de nivel, nu printr-un efect instituțional european clar.
- **Teste de egalitate a structurii (Chow complet, nu doar dummy pe intercept)** — model neconstrâns `m_ue_full` cu `dummy_ue * (pol_stab + gdp_growth + inflation + log_gdp_pc)` comparat cu `m2` (pante identice):
  - **Chow clasic `anova(m2, m_ue_full)`** (toate cele 5 restricții: intercept + 4 pante, df = 5, 70): F = 0,237, **p OLS = 0,945**. Doar cele 4 pante (fără intercept): F = 0,240, **p OLS = 0,915**.
  - **Wald F cu erori robuste HC1** (`car::linearHypothesis(..., vcov. = vcovHC(..., type="HC1"), test = "F")`):
    - Toate cele 5 restricții: F(5, 70) = 0,720, **p HC1 = 0,611**.
    - Doar egalitatea pantelor: F(4, 70) = 0,843, **p HC1 = 0,502**.
  - **Concluzie:** **NU** respingem ipoteza că pante/politică economică-randament sunt identice pentru țările UE și non-UE. Pornirea de la diferența brută de medii ar fi indus în eroare — fără test formal Chow/Wald nu putem concluziona că UE are un „regim” diferit în 2024.

#### d) Interacțiunea `esi × pol_stab` și capcana coeficienților necentrați (`m_inter` vs `m_inter_c`)

- **`m_inter` necentrat** (`y_return ~ esi * pol_stab + gdp_growth + inflation + log_gdp_pc`, N = 26):
  - `esi`: **−1,253** (**p OLS = 0,332**, **p HC1 = 0,213**);
  - `pol_stab`: **−228,25** (**p OLS = 0,210**, **p HC1 = 0,139**);
  - `esi:pol_stab` (interacțiunea): **+2,263** (**p OLS = 0,226**, **p HC1 = 0,156**);
  - R² neajustat = 21,9%, dar **R² ajustat = −2,75%**! Diferența imensă dintre 21,9% și −2,75% este o lecție perfectă de econometrie: la **N = 26** și **k = 6** regresori, se pierd 6 grade de libertate din 25 disponibile, astfel încât un R² brut de 21,9% este **pur efect de supraajustare de eșantion mic**!
- **Capcana interpretării coeficienților principali la interacțiune (Seminarul 8):**
  - Ce înseamnă `coef(m_inter)["esi"] = −1,253`? **Nu** „efectul mediu al încrederii”! Este efectul lui ESI **doar când `pol_stab = 0`**. Întâmplător, media lui `pol_stab` în sub-eșantionul ESI este **0,515** (iar 0 este sub primul quartil 0,268), deci −1,253 este efectul la un nivel scăzut de stabilitate, nu cel mediu.
  - Ce înseamnă `coef(m_inter)["pol_stab"] = −228,25`? Este efectul stabilității politice **doar când `esi = 0`**. Dar indicele ESI are **media europeană fixată la 100** (și în date variază doar între **86,3 și 107,3**) — valoarea **`esi = 0` este la peste 98 de puncte ESI departe de orice țară reală**! Prezentarea lui −228,25 ca „efect al riscului politic” ar fi o eroare gravă de extrapolare la origine.
  - **Multicoliniaritate structurală:** `car::vif` pe termenii lui `m_inter` dă VIF ≈ **819,8** pentru `pol_stab` și **791,9** pentru termenul de interacțiune, și **7,24** pentru `esi` — pur și simplu pentru că `pol_stab` variază puțin în jurul mediei (0,52) și termenul `esi × pol_stab` e aproape proporțional cu `esi × 98` (ca masă). Dacă facem `car::vif(m_inter, type = "predictor")` (descompunere pe variabile înainte de produs), blocul `{esi, pol_stab, esi:pol_stab}` are GVIF ajustat **`GVIF^(1/(2·Df)) = 1,34`** (Df = 3, GVIF = 5,77) — cele două metrici răspund la **întrebări diferite** (stabilitatea coeficientului individual vs stabilitatea subspațiului predictor — vezi nota de oral).
- **`m_inter_c` centrat** (centrăm ambele variabile pe mediile lor din `a1_esi`: `esi_c = esi − 98,06`, `pol_stab_c = pol_stab − 0,515`):
  - VIF-urile pe termeni scad imediat la **2,49** (`esi_c`), **2,12** (`pol_stab_c`) și **1,52** (`esi_c:pol_stab_c`).
  - Coeficientul interacțiunii rămâne **identic**: **+2,263** (**p OLS = 0,226**, **p HC1 = 0,156**) — centrarea nu schimbă deloc testul termenului de interacțiune!
  - Acum coeficientul lui `esi_c` (**−0,087**, p OLS = 0,908, **p HC1 = 0,850**) se poate interpreta direct ca **efectul ESI la media stabilității politice** (0,515), iar cel al lui `pol_stab_c` (**−6,32**, p OLS = 0,489, **p HC1 = 0,439**) ca **efectul stabilității politice la media ESI-ului** (98,06). Toate sunt nesemnificative.
  - **Efectele marginale ale ESI** ($\beta_{\text{esi}} + \beta_{\text{int}} \cdot s$) cu **SE HC1** (`efect_liniar()`, din `a1_efecte_marginale.csv`):

| Condiție pentru `pol_stab` | Valoare `pol_stab` (s) | Efect marginal ESI (`β_esi + β_int·s`) | SE HC1 | **p HC1** | IC 95% HC1 |
|---|---|---|---|---|---|
| Q1 (25%) | 0,268 | **−0,65** | 0,64 | **0,322** | [−1,98; +0,68] |
| **Media** | 0,515 | **−0,09** | 0,45 | **0,850** | [−1,03; +0,86] |
| Mediana (50%) | 0,623 | **+0,16** | 0,45 | **0,733** | [−0,79; +1,11] |
| Q3 (75%) | 0,798 | **+0,55** | 0,57 | **0,346** | [−0,64; +1,75] |

  - Semnul efectului ESI **changeră de la negativ la pozitiv** pe măsură ce stabilitatea politică crește (în concordanță calitativă cu direcția ipotezei noastre de interacțiune pozitivă $\beta_{\text{int}} > 0$), **dar amplitudinea efectului este minusculă** (sub 0,65 pp per punct ESI peste tot) și **niciun interval de încredere nu exclude 0** (p HC1 între 0,32 și 0,85).

### 4.6 Puterea predictivă out-of-sample: de ce un split „norocos” nu înseamnă „semnal”

Aceasta este una dintre cele mai importante secțiuni pentru nota de proiect și oral — separă un rezultat întâmplător pe un eșantion mic de o relație predictivă reală.

#### a) Splitul canonic 70/30 (`set.seed(2024)`, 56 țări train / 24 țări test)

- **Benchmark naiv (naive forecast):** prezicem pentru fiecare țară din test **media randamentelor din eșantionul de train** = **4,877%**.
- **Statistici test (24 țări):** media `mean(y_test)` = **8,346%**, deviația standard **`sd(y_test)` = 20,21 pp**.
  - *Observație subtilă și importantă la oral:* media lui `y_test` (8,35%) diferă de media trainului (4,88%) cu **3,47 pp**! De aceea un model care prezice constant media trainului (**naivul**) are o eroare suplimentară de deplasare a mediei față de media testului și deci **R² OOS calculat față de media testului = −0,031 (−3,07%)**, deși față de **naiv** are prin definiție **R² OOS = 0**!
  - Există deci **două definiții diferite ale lui „R² out-of-sample”**, pe care `script.R` le exportă separat în `a1_metrici_test.csv`:
    1. `R2_OOS_vs_media_test` $= 1 - \frac{\sum (y_i - \hat y_i)^2}{\sum (y_i - \bar y_{\text{test}})^2}$ (comparația clasică cu media setului de test — în care `sd(y_test)` joacă rolul benchmark-ului: RMSE naiv 20,09 < `sd(y_test)` 20,21 doar pentru că media testului e mai mare ca valoare absolută decât media trainului);
    2. `R2_OOS_vs_naiv` $= 1 - \frac{\text{MSE}_{\text{model}}}{\text{MSE}_{\text{naiv cu media trainului}}}$ — **comparația onestă de predictibilitate**, pentru că pe date reale viitoare nu cunoaștem media testului în avans, dar cunoaștem media istoricului (trainului)!

| Model (pe splitul seed = 2024) | **RMSE test** | **MAE test** | R² OOS vs media testului | **R² OOS vs naiv** | Observație |
|---|---|---|---|---|---|
| **OLS** (`m_ols` pe train) | **19,33** | **13,23** | **+0,045** (+4,54%) | **+0,074** (+7,38%) | Bate naivul pe **acest** split cu ~0,76 pp RMSE |
| **Ridge** (`cv.glmnet`, α = 0) | **20,09** | **13,53** | **−0,031** | **0,000** | Identic cu naivul (pante 0) |
| **Lasso** (`cv.glmnet`, α = 1) | **20,09** | **13,53** | **−0,031** | **0,000** | Identic cu naivul (pante 0) |
| **Elastic Net** (`cv.glmnet`, α = 0,5) | **20,09** | **13,53** | **−0,031** | **0,000** | Identic cu naivul (pante 0) |
| **Naiv** (media trainului) | **20,09** | **13,53** | **−0,031** | **0,000** | Benchmark minim de bătut |

- **De ce Ridge = Lasso = Elastic Net = Naiv (descoperire metodologică esențială):**
  - Verificând obiectele `cv.glmnet` (vezi `a1_coeficienti_ml.csv`), aflăm că **`lambda.min` este situat exact la capătul MAXIM al grilei de lambda** pentru toate cele trei metode (`lambda.min_este_capat_maxim_grila = TRUE`; pentru Ridge `lambda.min` = 2492,27 = `max(lambda)` din grilă, la fel Lasso λ = 2,492 și EN λ = 4,985 la indexul 1 din grilă)!
  - Pe acea grilă maximă, penalizarea este atât de puternică încât **toți coeficienții înclinați sunt reduși la ZERO** și supraviețuiește doar **interceptul = media trainului = 4,877%**. Prin urmare, algoritmul de cross-validare din `glmnet` a decis că **cel mai bun model predictiv este să nu folosești NICIO variabilă explicativă** — doar media istorică!
  - *(Precizare tehnică la oral:* în script folosim grila `lambda` **implicită** a funcției `cv.glmnet(x_train, y_train, alpha = ...)` fără să o suprascriem. Faptul că `lambda.min` cade exact pe `max(lambda)` înseamnă că CV-ul `glmnet` preferă un penalizator **cel puțin** la fel de mare ca marginea superioară a grilei implicite — adică optimum real de CV s-ar afla **chiar la sau dincolo de capătul grilei implicite**, deci concluzia că pante nule sunt optime este cu atât mai puternică, nu un artefact al unei grile alese prea strâns!)
  - Pe train, modelul OLS (`m_ols`) are **R² ajustat in-sample = −2,94%** (negativ chiar în eșantionul de antrenare!), deci OLS abia ajustează zgomot specific celor 56 de țări.

- **De ce MAPE = 101,63% NU se raportează ca metrică validă:**
  - PDF-ul cere formal „RMSE, MAE și MAPE **sau** R² ajustat” (conjuncția disjunctivă „sau”). `script.R` calculează MAPE pentru transparență și o exportă cu eticheta explicită `MAPE_OLS_doar_ilustrativ_INVALID`, dar nu o folosește la concluzii.
  - Motivul: MAPE = $\frac{1}{n}\sum |(y_i - \hat y_i)/y_i|$ are la numitor **`y_i` real**, nu valoarea absolută sau o constantă, iar randamentele bursiere **au valori negative și trec prin ZERO**. În testul de 24 de țări, **7 țări** au $|y_i| < 5\%$, iar minimul lui $|y_i|$ este **0,645%**! O eroare absolută de câteva puncte procentuale împărțită la un randament real de 0,645% produce o eroare procentuală de sute la sută → **MAPE exploadă arbitrar (101,63%)** și devine asimetrică și haotică.

#### b) De ce splitul 2024 nu e suficient: Cross-Validation și stabilitatea pe 10 seed-uri

Un singur rezultat pe 24 de țări poate fi **pură întâmplare de selecție a eșantionului de test**. Verificăm în trei moduri complementare:

1. **k-fold CV clasic pe OLS** (în script, `set.seed(2024)`, k = 10, modelul `m_ols`): media celor 10 RMSE-uri pe fold-uri (`mean(rmse_cv)`) = **20,41 pp**, cu fold-uri variază de la **10,8 la 29,3** (dispersie imensă între fold-uri → predicția depinde masiv de care țări intră în test).
2. **Cross-Validation imbricat (nested CV) cu predictii out-of-fold (OOF) pentru toate metodele** — exportat în `a1_cv_comparatie.csv`. Spre deosebire de tabelul pe care-l dă `cv.glmnet$cvm` (care nu e direct comparabil cu CV-ul OLS pentru că media e diferită), aici re-estimăm **integral** fiecare model (inclusiv `cv.glmnet` alegându-și singur `lambda.min` pe foldul de train!) pe aceleași **10 fold-uri** și punem cap la cap predicțiile pe toate cele 80 de țări, fiecare observație fiind prezisă **doar din fold-ul ei de test** (zero scurgeri de informație / data leakage). Salvăm și restaurăm `.Random.seed` pentru a nu afecta restul scriptului:

| Model (CV imbricat 10-fold, predictii OOF) | **RMSE OOF pooled** | **MAE OOF pooled** | R² OOF vs media globală | **R² OOF vs benchmark naiv OOF** | (Pe testul 70/30: RMSE) |
|---|---|---|---|---|---|
| **OLS** | **20,96** | 14,84 | −7,60% | **−4,04%** | 19,33 |
| **Ridge** | **20,52** | **14,55** | −3,14% | **+0,28%** | 20,09 |
| **Lasso** | **21,07** | 15,03 | −8,71% | **−5,11%** | 20,09 |
| **Elastic Net** | **20,92** | 14,87 | −7,13% | **−3,58%** | 20,09 |
| **Naiv OOF** (media fold-ului de train) | **20,55** | 14,83 | −3,43% | **0,00%** | 20,09 |

   **Interpretare:** pe toate cele 80 de țări, out-of-fold:
   - **OLS nu bate naivul OOF — dimpotrivă, are RMSE mai MARE (20,96 vs 20,55) și R² OOF față de naiv de −4,04%!**
   - **Nicio metodă nu bate benchmark-ul naiv într-un mod relevant:** singura valoare pozitivă a indicatorului `R2_OOF_vs_naiv` este cea a lui **Ridge (+0,28%)**, adică o reducere a RMSE-ului de la 20,554 la 20,525 — doar **0,029 pp (0,14%)**, complet neglijabilă economic. OLS, Lasso și Elastic Net au toate `R2_OOF_vs_naiv < 0` (−4,04%, −5,11% și −3,58%). Chiar MAE OOF confirmă aproape egalitatea cu naivul: 14,55 la Ridge față de 14,83 la naiv (0,28 pp mai mic).
   - **De ce `mean(rmse_cv)` = 20,41 diferă de RMSE-ul pooled OOF = 20,96 (pentru OLS)?** Pentru că media unor rădăcini pătrate nu e rădăcina mediei pătratelor ($\text{medie}(\sqrt{MSE_k}) \le \sqrt{\text{medie}(MSE_k)}$ prin inegalitatea lui Jensen, dacă fold-urile au mărimi egale sau aproape egale și erori grele pe un fold mare/în criză) — RMSE pooled OOF ponderă corect toate erorile pătratice la nivel de observație, în timp ce `mean(rmse_cv)` mediază simplu metrica fiecărui fold (foarte sensibilă la fold-ul cu RMSE mic de 10,8). De aceea raportăm ambele cu etichete clare.

3. **Stabilitatea pe 10 seed-uri diferite pentru splitul 70/30** (`set.seed()` diferit, exportat în `a1_stabilitate_split.csv`):

| Seed | RMSE OLS | RMSE Naiv | OLS bate naivul? |
|---|---|---|---|
| 1 | 21,80 | 22,24 | **DA** |
| 42 | 22,46 | 18,16 | Nu |
| 123 | 27,86 | 21,03 | Nu |
| 2023 | 31,74 | 18,80 | Nu (eșec total!) |
| **2024** (splitul canonic) | **19,33** | **20,09** | **DA** |
| 7 | 19,73 | 20,06 | **DA** |
| 99 | 25,34 | 24,30 | Nu |
| 100 | 18,84 | 16,07 | Nu (chiar cu RMSE OLS minim!) |
| 500 | 19,86 | 20,14 | **DA** |
| 1000 | 29,05 | 20,43 | Nu |
| **Medie (SD)** | **23,60 (SD 4,61)** | **20,13 (SD 2,24)** | **OLS bate naivul în doar 4 din 10 cazuri (40%)** |

   **Concluzia de aur pentru oral și infografic:**
   - Splitul nostru canonic `seed = 2024` are al **doilea cel mai mic RMSE OLS** dintre toate cele 10 seed-uri testate (locul 2 din 10, după seed 100 cu 18,84) și este unul dintre **cele 4 cazuri norocoase (40%)** în care OLS întâmplător bate media!
   - Pe medie, OLS are RMSE **23,60** (cu variații uriașe, de la 18,84 la 31,74), în timp ce simpla **medie naivă** are RMSE mediu **20,13** (mult mai stabilă, SD doar 2,24). Chiar la seed 100, OLS obține cel mai bun RMSE al său (18,84) și **tot pierde** în fața naivului (16,07)!
   - Rezultatul OLS = 19,33 de pe testul 2024 **nu este semnal predictiv robust — este noroc de împărțire a eșantionului (selection luck)**. Acesta este exact motivul pentru care profesoara insistă la Seminarul 7 pe CV și pe stabilitate, nu pe un singur split 70/30.

### 4.7 Tabelul de verdict final per studiu: „confirmă / infirmă” (nuanțat, conform regulii profesoarei)

La cerința explicită a profesoarei de a **concluziona „confirmă” sau „infirmă”** (nu „nu se poate spune nimic”), atribuim fiecărui studiu un **verdict direct și argumentat**, separând clar: *(a)* ce testează efectiv datele noastre, *(b)* ce am confirmat / infirmat empiric și *(c)* ce **nu** putem pretinde că am testat (alte unități de analiză, alte frecvențe, identificare cauzală specifică).

| Studiu | Rezultatul / teza literaturii | Verdictul nostru în A1 (2024, cross-section) | Argumentul empiric exact (p OLS vs p HC1) și motivul relației |
|---|---|---|---|
| **Baker & Wurgler (2006)** | Sentimentul mută cross-secția randamentelor (mai ales titlurile greu de evaluat; la sentiment mare → randamente ulterioare mici) | **INFIRMĂ un semnal liniar pozitiv al încrederii macro (ESI) pe indici de țară; COMPATIBIL cu absența unei pante liniare uniforme** | `esi` în `m_esi` = +0,028 (**p OLS = 0,971, p HC1 = 0,958**), `m_inter` interacțiune = +2,26 (**p OLS = 0,226, p HC1 = 0,156**). Nu confirmăm un efect pozitiv al încrederii. Totuși, noi regresăm **indici naționali agregați** (unde titlurile speculative și cele defensive se compensează), nu cross-secția de titluri individuale pe portofolii de sentiment — deci **mecanismul lor specific pe titluri individuale rămâne netestat direct**, nu infirmat. |
| **Caldara & Iacoviello (2022)** | Indicele GPR (risc geopolitic) prevestește investiții/ocupare mai mici și rezultate mai slabe; contează atât amenințarea cât și materializarea | **COMPATIBIL conceptual; NU confirmăm un efect liniar al stabilității politice pe randamentul bursier anual** | Canalul lor dovedit merge spre **activitate reală** (investiții, ocupare), nu automat spre pantă cross-sectională a randamentelor. La noi `pol_stab` = −4,32 în `m1` (**p OLS = 0,247, p HC1 = 0,442**) și −1,90 în `m2` (**p OLS = 0,658, p HC1 = 0,720**) — semn negativ neașteptat și niciodată semnificativ. Menționăm onest că nu am folosit indicele lor GPR de presă, ci scorul WGI. |
| **Chiang (2022)** | EPU are efect **negativ** pe randamentele lunare (15/15 coeficienți negativi, t până la −49), dar **R² mic (0,2%–6,6%)** și cozi non-gaussiene (GED) | **CONFIRMĂM puterea explicativă foarte mică (R² redus) și non-normalitatea distribuției; INFIRMĂM semnul negativ al EPU pe sub-eșantionul nostru anual** | **Confirmat:** `m2` are R² brut 9,09% / ajustat 4,24%, iar OOF OLS pierde în fața naivului — exact ca la Chiang, unde chiar t = −49 dă doar 2,1% R². Shapiro p = 0,00014 și kurtosis 5,22 confirmă cozile non-gaussiene (motivul GED la Chiang). **Infirmat (pe tăietura noastră):** `epu` în `m_epu` are semn **pozitiv** +0,026 (**p OLS = 0,503, p HC1 = 0,385**, N = 19), nu negativ. Diferența vine din tăietura analizată: variație **lunară *within*** vs **nivel anual mediu *between* pe 19 țări**. |
| **Salisu, Lasisi & Tchankam (2022)** | GPR are efect în general negativ în G7, dar **semne opuse pe unele țări** (UK +0,035 pe GPRT, IT +0,016 pe GPR) și predictibilitate OOS doar pe anumite piețe (FR, DE, CH, US) | **CONFIRMĂM heterogenitatea și instabilitatea semnului între țări și localizarea punctuală a predictibilității; INFIRMĂM o pantă globală stabilă și un model OOS universal superior naivului** | **Confirmat:** coeficientul `pol_stab` își schimbă semnul de la **−5,50 la +6,14** după specificație/filtrare outlieri; diferența UE/non-UE nu e constantă (dar Chow dă p OLS = 0,945 / p HC1 = 0,611); predictibilitatea OLS apare doar pe anumite splituri (4 din 10 seed-uri = 40%, nu global — similar cu găsirea lor că OOS funcționează doar pentru FR, DE, CH, US). **Infirmat:** pentru modelul de bază nostru, nu bate naivul decât pe o minoritate de splituri (CV OOF OLS = 20,96 vs naiv 20,55). |
| **Elroukh (2026)** | Un șoc exogen de EPU (o unitate) reduce randamentele bursiere cu **2,1%**; EPU prezice randamentele în G7 (Granger), pante neomogene | **INFIRMĂM efectul negativ al nivelului mediu anual de EPU și predictibilitatea globală pe cross-section; CONFIRMĂM (ca indiciu indirect) heterogenitatea relației între grupuri** | La noi EPU nu reduce randamentul estimat (+0,026, **p OLS = 0,503, p HC1 = 0,385**), iar OLS nu prezice OOS mai bine decât media pe ansamblu (R² OOF vs naiv = −4,04%). În schimb, faptul că la ei testul de omogenitate a pantelor **respinge** specificația pooled simplă și necesită CCE este în concordanță cu slaba performanță a modelului nostru unic cu pantă comună (`m2` R² adj 4,24%). *Precizare de rigoare:* ei identifică **șocuri exogene**, noi testăm doar nivelul anual → rezultatele nu sunt contradictorii în fond, dar sub rezerva noastră strictă pe 2024, efectul anual de nivel este infirmat. |
| **Wang (2024)** | Relație global **negativă** între sentiment și randamente (mai puternică intraday) și **heterogenitate ridicată** între cele 30 de piețe | **CONFIRMĂM absența unei relații pozitive robuste a sentimentului și importanța heterogenității instituționale; INFIRMĂM o relație negativă liniară semnificativă pe proxy-ul nostru** | `esi` are coeficient pozitiv (+0,028, nu negativ) și complet nesemnificativ (**p OLS = 0,971, p HC1 = 0,958**); efectul marginal al ESI nu e semnificativ la nicio valoare a lui `pol_stab` (toate p HC1 > 0,32). Aceasta **infirmă** o pantă negativă liniară detectabilă în datele noastre, dar **confirmă** teza lor că încrederea macro/sentimentul nu produce o relație pozitivă simplă cu randamentele viitoare și că efectele nu generalizează uniform între piețe (la noi: slaba putere explicativă comună și diferențele UE/non-UE). |
| **Gaspar & Xu (2025)** | Cauzalitate **bidirecțională** încredere consumatori ↔ randamente în piețe dezvoltate (canalul real + efect de bogăție), asimetrie China, efecte modificate de COVID | **INFIRMĂM efectul liniar semnificativ al nivelului anual de încredere (ESI) asupra randamentului anual; susținem (din teoria lor, netestat direct în script) riscul de endogeneitate al OLS** | `esi` = +0,028 (**p OLS = 0,971, p HC1 = 0,958**), R² ajustat `m_esi` = **−5,67%** → pe cross-sectionul anual 2024 canalul pozitiv încredere → randament nu este vizibil. Cauzalitatea bidirecțională și efectul de bogăție nu le testăm pe cross-section de un singur an (nu avem dimensiunea timp pentru Granger), dar **justifică metodologic** de ce regresia noastră contemporană `Y ~ ESI` este afectată de **cauzalitate inversă** (piața influențează încrederea). |
| **Li, Liu, Liu, Liu & Zhu (2024)** | Riscul politic are efect **cauzal negativ** asupra prețurilor acțiunilor expuse la un șoc (prin creșterea ratei cerute de randament / discount rate) | **INFIRMĂM efectul pozitiv așteptat al nivelului de stabilitate (WGI) asupra randamentului anual realizat; constatăm o explicație economică clară a discrepanței** | `pol_stab` nu are semnul pozitiv așteptat (−4,32 în `m1` cu **p OLS = 0,247 / p HC1 = 0,442**; −1,90 în `m2` cu **p OLS = 0,658 / p HC1 = 0,720**). **De ce nu se contrazic cu Li et al.:** *(i)* Li et al. măsoară reacția prețului la o **știre/șoc neanticipat** (schimbarea riscului pe fereastră scurtă), nu diferențele de **nivel** între țări — nivelul de stabilitate e deja „prețuit” în prețul de deschidere a anului; *(ii)* în echilibru, țările cu stabilitate mai mare au **primă de risc ex-ante mai mică**, deci un **randament așteptat mai mic** (canalul primei de risc acționează **în sens opus** canalului de șocuri de cash-flow!). Pe un an anume cu șocuri mari (2024), canalul șocurilor idiosincratice domină ambele niveluri WGI. |
| **Ma, Wei & Gao (2024)** | Riscul politic perceput de firme crește **riscul de crash** (`NCSKEW`, `DUVOL`: coef. +0,0723\*\*\* și +0,0440\*\*\* cu FE), atenuat de implicarea politică | **PARȚIAL COMPATIBIL pe ideea că riscul se manifestă pe cozi/asimetrie (non-Gauss), dar INFIRMĂM efectul liniar pe MEDIA randamentelor și a moderării `esi × pol_stab`** | **Infirmat pe medie:** efectele liniare de nivel sunt toate nesemnificative (p OLS > 0,34 pentru `pol_stab`/`esi`/`interacțiune`). **Compatibil indirect pe formă:** randamentele au cozi groase și asimetrie (kurtosis 5,22, Shapiro p = 0,00014, JB p = 2,7 × 10⁻⁷) — deci fenomenul financiar important se petrece la capetele distribuției, unde regresia OLS a mediei este oarbă. Interacțiunea `esi × pol_stab` (+2,26, **p OLS = 0,226, p HC1 = 0,156**) nu confirmă un efect de moderare semnificativ. **Limită explicită:** noi **nu am calculat `NCSKEW`/`DUVOL`** pe țări → a testa efectul riscului politic pe *skewness-ul realizat* al indicilor bursieri rămâne o direcție viitoare concretă. |

#### Concluzia generală de confruntare cu literatura (gata de sintetizat în secțiunea 5 a infograficului)

1. **Ce infirmăm puternic și consecvent în A1:** existența unui **semnal liniar, robust și generalizabil** prin care stabilitatea politică (`pol_stab`), încrederea economică (`esi`) sau incertitudinea (`epu`) să explice sau să prezică **randamentul anual realizat al indicilor bursieri între cele 80 de țări în 2024**. Aceasta nu e o concluzie slabă de tip „nu avem dovezi” — am testat forme funcționale alternative (log, polinom, dummy, interacțiuni), am corectat pentru heteroscedasticitate (BP p < 0,00021, HC1 peste tot), am izolat outlierii (Cook, Argentina) și am testat predicția pe CV imbricat și pe 10 seed-uri. În toate, coeficienții de interes au p OLS și p HC1 în general **> 0,2**, semne instabile și predicție out-of-sample cel mult la nivelul mediei istorice.
2. **Ce confirmăm din literatură:** literatura nu promite un R² mare pe variația randamentelor. Rezultatul nostru de **R² 7,8%–10,7% (ajustat 2,9%–4,6%)** și **R² OOF față de naiv negativ** este **perfect compatibil cu R²-urile de 0,2%–6,6% din Chiang (2022)** și cu **instabilitatea de semn și heterogenitatea pantelor din Salisu et al. (2022), Wang (2024) și Elroukh (2026)**. De asemenea, distribuția non-gaussiană a randamentelor (Shapiro p = 0,00014; cozi groase) este în acord cu premisa econometrică a literaturii GARCH/GED și cu studiile axate pe risc de coadă (Ma et al., 2024).
3. **De ce pare o discrepanță față de studiile care *găsesc* efecte semnificative de risc politic/EPU (și de ce NU e o contradicție reală):**
   - *Schimbare (șoc) vs nivel (stoc):* efectele cauzale sau de serii de timp se declanșează de **variații neașteptate** ale incertitudinii/riscului (`Δln EPU` la Chiang, șocul exogen de EPU la Elroukh, lansarea rachetei la Li et al.), nu de faptul că o țară are permanent scor WGI de +1,0 iar alta de −0,5. Pe cross-section de un singur an, riscul cronic este deja incorporat în prețuri, iar randamentul anual realizează diferența dintre ce s-a întâmplat efectiv și ce se aștepta.
   - *Random walk de preț vs risc prețuit:* dacă riscul politic ar fi perfect prețuit ex-ante printr-o primă de risc mai mare pentru țările instabile, atunci **în lipsa șocurilor**, țările cu risc mai mare (stabilitate mai mică) ar trebui să ofere chiar randamente așteptate *mai mari*, nu mai mici! Acest lucru face ca semnul așteptat al lui `pol_stab` pe randamente *realizate* să fie, în fond, o luptă între **canalul primelor de risc** și **canalul șocurilor de vești** — ceea ce explică de ce am observat empiric semne oscilante (−5,50 … +6,14) și coeficienți ne-semnificativi.
   - *Agregarea la nivel de indice național:* Baker & Wurgler și Ma et al. lucrează cu **titluri individuale**; atunci când agregi sute de firme într-un indice bursier național, efectele specifice firmelor cu caracteristici extreme (firmele mici speculative la Baker–Wurgler; firmele cu expunere la text MD&A la Ma et al.) se diversifică/atenuează.
4. **Verdictul pe întrebarea centrală a proiectului (semnal vs zgomot agregat):** rezultatele A1 susțin puternic **ipoteza zgomotului agregat în sensul imprevizibilității** (semnalele macro/încredere/risc observabile nu explică decât ~4% din varianță ajustat, nu bat media în CV, iar regularizarea ML alege explicit modelul cu pante zero). **În același timp, „zgomotul” NU este gaussian** — este un zgomot cu **cozi groase, asimetrie și outlieri puternici**, exact tipul de zgomot generat de șocuri rare și mari în sistemele financiare complexe (atenție la formularea din infografic: nu spunem „am demonstrat Gauss”, ci spunem **„imprevizibilitate apropiată de random walk, dar cu distribuție leptocurtică non-gaussiană”**).

#### Direcții viitoare de cercetare (pentru A1.6.c — fără a le prezenta ca făcute)

1. **De la media anuală la cozi și risc de crash (testarea directă a Ma et al., 2024 pe piețe de țară):** colectarea seriilor zilnice/lunare ale indicilor bursieri pentru cele 80 de țări și calculul unui indicator de risc de coadă per țară (ex. skewness negativă, maximă cădere *max drawdown* sau VaR/CVaR anual), regresat pe WGI/ESI/EPU cu SE HC1.
2. **Proxy mai bune pentru încrederea investitorilor:** înlocuirea/completarea ESI (încredere a consumatorilor/managerilor) cu indici specifici sentimentului bursier (Baker–Wurgler, sondaje AAII, *put/call ratio*, fluxuri de capital sau primul factor principal din indicatori de sentiment — conectat direct la Baker & Wurgler, 2006).
3. **Captarea variației în timp, a canalului valutar și a șocurilor exogene (tăietura *within*):** trecerea de la o singură fotografie 2024 la un **panel multi-anual pe aceleași țări**, cu **efecte fixe de țară și de timp** (pentru a elimina diferențele structurale constante între țări — primele de risc structurale — și șocurile globale comune anului, precum 2020 sau 2022), **separarea canalului valutar** (incluzând variația cursului de schimb față de USD sau comparând randamentul în monedă locală cu cel în USD, având în vedere că `CM.MKT.INDX.ZG` este în USD) și **regresori întârziați (lag pe X)** sau variabile instrumentale pentru a trata endogeneitatea și cauzalitatea inversă semnalate de Gaspar & Xu (2025). *(Explicit de direcție viitoare: aceste estimări de panel NU fac parte din analiza realizată în acest proiect.)*
4. **Instrumente pentru riscul politic:** utilizarea indicilor de șoc geopolitic (`GPR`/`GPRT` din Caldara & Iacoviello, 2022 și Salisu et al., 2022) sau a șocurilor de evenimente (în stilul experimentelor naturale din Li et al., 2024) în locul scorurilor perceptive WGI relativ lente și netede.
5. **Extinderea modelelor ML non-liniare (doar după ce semnalul liniar e validat):** metode pe arbori (Random Forest, Gradient Boosting) sau SVR — menționate în script ca opțiune teoretică, nerulate pentru a nu impune pachete suplimentare (`randomForest`, `xgboost`) pe un eșantion de doar 80 de observații unde am arătat că riscul dominant este **supraajustarea zgomotului**, nu liniaritatea (vezi RESET p = 0,836 / 0,866).

---

## 5. Bibliografie (format APA 7, alfabetic)

> **Cele 8 articole recente (2022–2026)** sunt toate publicate în interiorul ultimilor 5 ani după anul volumului tipărit (și încap și după online-first dacă se folosește criteriul larg 2021–2026 — vezi nota 1 de mai jos). **Baker & Wurgler (2006)** este citat **separat, ca fundament teoretic clasic**, nu se numără printre articolele recente. Formatul este APA a 7-a ediție: *Nume Autor, Inițiale. (An). Titlul articolului cu prima literă majusculă după două puncte. Jurnalul italic, volumul italic(numărul), paginile. https://doi.org/...*

Baker, M. P., & Wurgler, J. (2006). Investor sentiment and the cross-section of stock returns. *The Journal of Finance, 61*(4), 1645–1680. https://doi.org/10.1111/j.1540-6261.2006.00885.x

Caldara, D., & Iacoviello, M. (2022). Measuring geopolitical risk. *American Economic Review, 112*(4), 1194–1225. https://doi.org/10.1257/aer.20191823

Chiang, T. C. (2022). Evidence of economic policy uncertainty and COVID-19 pandemic on global stock returns. *Journal of Risk and Financial Management, 15*(1), Article 28. https://doi.org/10.3390/jrfm15010028

Elroukh, A. W. (2026). Economic policy uncertainty and stock returns in the G7 countries. *Applied Economics Letters, 33*(20), 4028–4032. https://doi.org/10.1080/13504851.2025.2538603

Gaspar, R. M., & Xu, J. (2025). Global patterns in consumer confidence and stock returns. *International Review of Economics & Finance, 104*, Article 104703. https://doi.org/10.1016/j.iref.2025.104703

Li, Z., Liu, J., Liu, J., Liu, X., & Zhu, Y. (2024). The causal effect of political risk on the stock market: Evidence from a natural experiment. *Australian Economic Papers, 63*(1), 145–162. https://doi.org/10.1111/1467-8454.12319

Ma, Y., Wei, Q., & Gao, X. (2024). The impact of political risks on financial markets: Evidence from a stock price crash perspective. *International Journal of Financial Studies, 12*(2), Article 51. https://doi.org/10.3390/ijfs12020051

Salisu, A. A., Lasisi, L., & Tchankam, J.-P. (2022). Historical geopolitical risk and the behaviour of stock returns in advanced economies. *The European Journal of Finance, 28*(9), 889–906. https://doi.org/10.1080/1351847X.2021.1968467

Wang, W. (2024). Investor sentiment and stock market returns: A story of night and day. *The European Journal of Finance, 30*(13), 1437–1469. https://doi.org/10.1080/1351847X.2024.2306942

### Note obligatorii privind bibliografia (pentru consecvență în text și infografic)

1. **Anul tipărit vs online-first (consistență strictă):**
   - Salisu et al.: tipărit iunie **2022** (online 26 august 2021). Citat în text ca **(Salisu et al., 2022)** — nu 2021.
   - Li et al.: tipărit martie **2024** (online 31 iulie 2023). Citat în text ca **(Li et al., 2024)** — nu 2023 (în `BIBLIOGRAFIE.md` vechi era greșit „2023”).
   - Elroukh: tipărit noiembrie **2026** (online 24 iulie 2025). Citat în text ca **(Elroukh, 2026)** — nu 2025 (în `BIBLIOGRAFIE.md` vechi era „2025”).
   - Gaspar & Xu: volumul 104 tipărit în decembrie **2025** (online în 2025) → **2025** în ambele variante. Wang: tipărit septembrie **2024** (online ianuarie 2024) → **2024**.
   - Observație suplimentară utilă la întrebarea profesoarei „de ce Elroukh e 2026?”: chiar și după **data publicării online-first** (2021 pentru Salisu, 2023 pentru Li, 2025 pentru Elroukh), **toate cele 8 articole** rămân într-o fereastră de 5–6 ani calendaristici dinamici și sunt articole publicate în reviste indexate; regula standard APA 7 este anul versiunii citate (volumul cu pagini → anul tipărit).
2. **Numele autorilor (corectat față de metadatele brute Crossref):**
   - La **Gaspar & Xu**, Crossref returnează greșit `given = "Jiaming"` și `family = "Xu"` (și uneori le afișează inversat ca „Jiaming, X.” dintr-o eroare de etichetare a câmpurilor XML JATS de la editor). Numele real al coautorului este **Jiaming Xu** → numele de familie este **Xu**, inițiala prenumelui **J.** În text: **Gaspar și Xu (2025)** / **(Gaspar & Xu, 2025)** — niciodată „Jiaming” ca nume de familie!
   - La **Li et al. (2024)** sunt **5 autori**, cu trei nume de familie identice „Liu” și inițiale diferite: **Jia Liu (J. Liu), Jie Liu (J. Liu), Xiaoyu Liu (X. Liu)** — ambele prime Liu au prenume „Jia” și „Jie” care se inițializează ambele **J.**! Conform regulii APA 7 pentru autori cu aceeași inițială, în bibliografie scriem **`Li, Z., Liu, J., Liu, J., Liu, X., & Zhu, Y.`** (nu le eliminăm și nu le prescurtăm cu *et al.* în referința bibliografică, pentru că sunt 5 autori, sub limita de 20). În text, prima citare și următoarele: **Li et al. (2024)** (pentru 3+ autori, APA 7 folosește *et al.* din prima citare — așadar nici nu avem ambiguitate în text).
   - La **Salisu et al. (2022)** al treilea autor este **Jean-Paul Tchankam** → `Tchankam, J.-P.` (cu cratimă).
   - La **Chiang (2022)** numele complet e **Thomas Chinan Chiang** (verificat în Crossref) → nume de familie **Chiang**, inițiale **T. C.**.
3. **Numele revistelor:** folosim numele oficiale cu articolul hotărât acolo unde îl au în Crossref: ***The Journal of Finance*** și ***The European Journal of Finance*** (nu „European Journal of Finance” fără *The*, așa cum apărea prescurtat în `BIBLIOGRAFIE.md`). Pentru revistele MDPI care nu au pagini clasice ci număr de articol, se scrie în APA 7 `15(1), Article 28` respectiv `12(2), Article 51`, iar la Gaspar & Xu `104, Article 104703` (fără număr de issue, pentru că Crossref nu listează issue pentru volumul 104).

---

## 6. Trasabilitate: de la literatură la obiectele concrete din `Aplicatie1/script.R`

Pentru verificarea orală individuală (30p), fiecare afirmație din literatură este legată de un obiect R concret, rulat și exportat de script:

| Element teoretic / literatură | Obiecte și funcții exacte în `Aplicatie1/script.R` | Fișier de output exportat | Cifra-cheie de spus la oral |
|---|---|---|---|
| **A1.1.a: sinteza literaturii recente + semne așteptate** | Comentariile din secțiunea `## 1.` (blocurile `1.a` și `1.b` din script) + acest fișier | `LITERATURA.md` | 8 studii 2022–2026 + Baker & Wurgler (2006) fundament separat; semnele scrise înainte de date |
| **Heteroscedasticitate ⇒ de ce HC1** | `bptest(m1)`, `bptest(m2)`, `test_white(m2)`, `coeftest(..., vcov = vcovHC(..., type = "HC1"))`, `exporta_coef_hc1()` | `a1_tabel_ols_hc1.csv`, `a1_diagnostice.csv` | `m2` BP p = 5,09 × 10⁻⁵, White p = 1,79 × 10⁻⁴ → OLS rămâne nedeplasat, dar SE clasice sunt incorecte; de aceea `pol_stab` p trece de la 0,658 (OLS) la 0,720 (HC1), iar inflația pare „semnificativă” doar pe HC1 (0,048) și totuși e un artefact al lui ARG |
| **Încredere / sentiment → ESI** | `a1_esi <- a1 %>% filter(!is.na(esi))`, `m_esi <- lm(y_return ~ esi + pol_stab + gdp_growth + inflation + log_gdp_pc, data = a1_esi)` | `a1_tabel_subesantioane.csv`, `a1_robustete.csv` | `esi` = +0,028 (p OLS 0,971 / p HC1 0,958), adj R² = −5,67%; +1 SD ESI = +0,16 pp față de sd(y) = 12,96 pp |
| **EPU → incertitudine** | `m_epu` pe cele 19 țări cu `!is.na(epu)` | `a1_tabel_subesantioane.csv` | `epu` = +0,026 (p OLS 0,503 / p HC1 0,385), semn pozitiv contrar așteptării, dar nesemnificativ |
| **Moderare instituțională / interacțiune (Seminarul 8)** | `m_inter` (`esi * pol_stab`), `m_inter_c` (pe `esi_c` și `pol_stab_c`), `efect_liniar()` (metoda delta + `vcovHC`), `suppressMessages(car::vif(...))` | `a1_robustete.csv`, `a1_efecte_marginale.csv` | Interacțiune +2,263 (p OLS 0,226 / p HC1 0,156); în `m_inter` `coef(esi) = −1,25` e doar la `pol_stab = 0`, iar `coef(pol_stab) = −228,25` e la `esi = 0` (nonsens, ESI ∈ [86,3; 107,3]); în `m_inter_c` efectul ESI la media `pol_stab` e −0,087 (p HC1 = 0,850); VIF termeni 792–820 scad la ≤ 2,49 prin centrare |
| **Neliniaritate în nivelul dezvoltării** | `m3` (`+ I(log_gdp_pc^2)`), `m3_c` (centrat), `resettest()`, `anova(m2, m3)`, `efect_liniar()` | `a1_robustete.csv`, `a1_efecte_marginale.csv`, `a1_neliniaritate_m3.png` | RESET `m1` p = 0,836, `m2` p = 0,866 (formă liniară validă); `m3` pătrat p OLS = 0,257 / p HC1 = 0,447, AIC 713,00 > 712,40; toate efectele marginale au p HC1 între 0,22 și 0,85; punct de întoarcere ~37.410 USD (70% din țări sub, nesemnificativ) |
| **Instituții / grupuri UE vs non-UE (Chow)** | `m_ue`, `m_ue_full`, `anova(m2, m_ue_full)` (Chow clasic), `car::linearHypothesis(..., vcov. = ..., test = "F")` (Wald HC1) | `a1_teste_grupuri.csv` | Media brută UE 0,388% vs non-UE 8,580%, dar `dummy_ue` = −2,64 (**p OLS = 0,629, p HC1 = 0,493**); Chow clasic p OLS = 0,945, Wald HC1 p HC1 = 0,611 → structură comună nerepsinsă |
| **Robustețe la outlieri (Cook) și șomaj** | `cooks.distance(m2)`, prag `4/n = 0,05`, modelele din `lista_rob` (`m1b`, `m2b`, `m2_unemp`, `m2_fara_cook`) | `a1_robustete.csv`, `a1_cook_m2.png` | 9 țări peste prag (max Cook = 1,19); inflația pierde semnificația fără ARG (p HC1 0,048 → 0,68); `pol_stab` schimbă semnul între −5,50 și +6,14, rămânând mereu nesemnificativ |
| **Predictibilitate vs ML / zgomot** | `idx_train` cu `set.seed(2024)`, `m_ols`, `cv_ridge`/`cv_lasso`/`cv_enet` (`glmnet`), `predict(..., interval = "confidence"/"prediction")`, `ic_medie_hc1()`, `k = 10` CV OLS (`rmse_cv`), CV imbricat OOF (`cv_comp`), multi-seed (`stabilitate_split`) | `a1_metrici_test.csv`, `a1_cv_ols.csv`, `a1_cv_comparatie.csv`, `a1_stabilitate_split.csv`, `a1_scenariu_prognoza.csv`, `a1_coeficienti_ml.csv`, `a1_comparatie_rmse_ml.png` | Ridge/Lasso/EN au `lambda.min` la cap de grilă → pante 0 → predicție = media trainului 4,88% = naivul (RMSE 20,09). OLS pe splitul 2024 dă 19,33 doar din noroc de split (locul 2 din 10 seed-uri ca RMSE OLS, dar bate naivul doar în 40% din seed-uri; medie OLS 23,60 vs naiv 20,13; CV imbricat OOF OLS 20,96 vs naiv 20,55) |
| **Verdictul sintetic „confirmă / infirmă”** | Obiectul `validare_literatura` și `ipoteze_sinteza` (secțiunea `6.a`) | `a1_validare_literatura.csv`, `a1_ipoteze_sinteza.csv` | Cele 10 rânduri de sinteză leagă direct fiecare fir de literatură de cifrele din script |
| **Direcții viitoare (NU rezultate ale proiectului)** | Comentariile și blocul `6.c` (fără estimări de panel în script) | Text în `6.c` | Panel cu efecte fixe țară + timp, lag pe X, indici GPR și indicatori de crash (`NCSKEW`/drawdown) |

---

## 7. Checklist de utilizare și stare a livrabilelor

### Deja realizat și verificat

- [x] Selectarea a **8 studii științifice empirice recente** (toate 2022–2026 după anul volumului tipărit, deci strict în ultimii 5 ani: 2022–2026), toate diferite de cele din 2020 din fișierul vechi — plus **Baker & Wurgler (2006)** ca fundament clasic separat (total 9 referințe citate).
- [x] Verificarea metadatelor prin **Crossref API** (DOI, autori, titlu, revistă, volum, număr, pagini/număr articol, an tipărit vs online-first) pentru toate cele 9 lucrări.
- [x] Citirea **textelor integrale și verificarea directă a tabelelor numerice** pentru Chiang (2022) (Tab. 1 și Tab. 4), Ma et al. (2024) (regresii FE, IV, interacțiune) și Salisu et al. (2022) (Tab. 2 „With Control GPR” și rezultate OOS); extragerea magnitudinilor raportate explicit din rezumate pentru Elroukh (2026); descrierea fidelă fără coeficienți inventați pentru celelalte studii.
- [x] Corectarea numerelor și inițialelor greșite din vechile fișiere (`Xu, J.` și nu „Jiaming”; `Chiang, T. C.`; `Baker, M. P. & Wurgler, J.`; `Caldara, D. & Iacoviello, M.`; titlul revistelor *The European Journal of Finance*, *Australian Economic Papers*, *Applied Economics Letters*; eliminarea DOI-ului invalid `10.1002/ijfe.2020` și a studiilor din 2020 din setul principal).
- [x] Sinteza structurată pe regulile profesoarei (Seminarul 7): **Date (eșantion, frecvență, perioadă) → Metodă → Rezultat și magnitudine**, explicit tabelat.
- [x] Redactarea contextului, a ecuațiilor empirice și a **semnelor așteptate înainte de rezultate** (§3 — utilizabilă direct la exercițiul 4 al Seminarului 7: „secțiunile 1 și 2 ale raportului, fără rezultate”).
- [x] Motivarea integrării ML (Ridge/Lasso/Elastic Net, compromisul părtinire–varianță, standardizarea internă `glmnet`, diferența scop explicativ vs predictiv).
- [x] Validarea cu datele proprii din `Aplicatie1/script.R` după rulare completă reușită (exit code 0), cu **p OLS și p HC1 separate peste tot**, IC pentru coeficienți și prognoze (`confidence` OLS + HC1 și `prediction`), teste diagnostice în ordinea Seminarului 7, efecte marginale și centrare conform Seminarului 8.
- [x] Tabel explicit de verdict **„confirmă / infirmă”** per studiu, nuanțat și onest privind limitele de comparabilitate și ce nu am testat direct (§4.7).
- [x] Formulare nuanțată a relației cu „Gauss”: **imprevizibilitate ridicată (zgomot agregat), dar distribuție non-gaussiană cu cozi groase** (Shapiro și JB resping normalitatea — nu spunem că am „demonstrat Gauss”).
- [x] Curățarea oricărei trimiteri la Aplicația 2 ca livrabil realizat: modelele panel apar **exclusiv ca direcții viitoare de cercetare** (A1.6.c).

### Rămâne de făcut de echipă (integrare și predare)

- [ ] Integrarea în `infografic/` a **secțiunii 3** (minim 5 articole recente din §2.1 + metodologie din §3.4 — recomandat toate cele 8 studii recente în tabel compact + Baker & Wurgler menționat ca fundament), a **secțiunii 4** (date, surse, transformări și rezultate din CSV-urile `outputs/`), a **secțiunii 5** (ipoteze inițiale vs rezultate, tabelul „confirmă / infirmă” din §4.7, limite, direcții viitoare) și a **secțiunii 7** (bibliografia APA 7 copiată verbatim din §5).
- [ ] Verificarea faptului că **fiecare cifră din infografic** provine din scriptul R rulat integral (regula eliminatorie: scriptul trebuie să reproducă exact rezultatele din infografic).
- [ ] Completarea **Anexei 1** (nume, roluri, procente de implicare cu suma exact **100%** pentru cei 3 membri ai echipei, semnături).
- [ ] Completarea **declarației de utilizare AI și a tabelului cu instrumentele AI** (inclusiv modelul/versiunea folosită pentru căutarea, sinteza și revizuirea literaturii, redactarea codului și verificarea bibliografică, precum și modalitatea în care echipa a verificat rezultatele).
- [ ] Pregătirea orală individuală pe baza secțiunilor §4 și §6 de aici și a întrebărilor din `Aplicatie1/README.md` (toți cei 3 studenți trebuie să explice variabilele, coeficienții, testele, VIF/centrarea, HC1, Chow, `lambda.min` și CV).
