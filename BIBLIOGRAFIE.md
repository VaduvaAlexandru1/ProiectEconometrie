# Bibliografie propusă

Studii de specialitate pe care proiectul se poate sprijini (verificate în OpenAlex, 20 dec 2026). Cerința oficială cere **5–10 articole din ultimii 5 ani**; mai jos sunt 10 recomandate + câteva opționale. Toate au DOI.

## A. Încrederea / sentimentul investitorilor (pentru A1)

| # | Studiu | Jurnal | De ce e util |
|---|---|---|---|
| 1 | **Gaspar & Xu (2025)** — *Global patterns in consumer confidence and stock returns* | International Review of Economics & Finance | Cea mai apropiată de A1: încrederea consumatorilor vs randamente bursiere în mai multe țări. DOI: `10.1016/j.iref.2025.104703` |
| 2 | **Wang (2024)** — *Investor sentiment and stock market returns: a story of night and day* | European Journal of Finance | Sentimentul investitorilor → randamente, cu mecanisme zilnice. DOI: `10.1080/1351847x.2024.2306942` |
| 3 | **Baker & Wurgler (2006)** *(fundamental, mai vechi)* | Journal of Finance | Lucrarea clasică ce arată că sentimentul afectează cross-secția randamentelor; se citează ca fundament teoretic. DOI: `10.1111/j.1540-6261.2006.00885.x` |

## B. Incertitudinea de politică economică (EPU) (pentru A1 + A2)

| # | Studiu | Jurnal | De ce e util |
|---|---|---|---|
| 4 | **Chiang (2022)** — *Evidence of Economic Policy Uncertainty and COVID-19 Pandemic on Global Stock Returns* | Journal of Risk and Financial Management | EPU → randamente globale, relevant pentru efectele de timp din A2. DOI: `10.3390/jrfm15010028` |
| 5 | **Asafo-Adjei et al. (2020)** — *Economic Policy Uncertainty and Stock Returns of Africa: A Wavelet Coherence Analysis* | Discrete Dynamics in Nature and Society | EPU × randamente în mai multe țări, metodă spectrală. DOI: `10.1155/2020/8846507` |
| 6 | **Elroukh (2025)** — *Economic policy uncertainty and stock returns in the G7 countries* | Applied Economics Letters | Panel de țări G7, foarte aproape de structura A2. DOI: `10.1080/13504851.2025.2538603` |
| 7 | **Chiang (2020)** — *Economic policy uncertainty and stock returns — evidence from the Japanese market* | Quantitative Finance and Economics | Studiu de caz pe o piață dezvoltată. DOI: `10.3934/qfe.2020020` |
| 8 | **Liao, Hou & Shen (2020)** — *The impact of economic policy uncertainty on stock returns: the role of corporate environmental responsibility* | International Journal of Finance & Economics | EPU → randamente cu un canal de moderare (util pentru ideea de interacțiune). DOI: `10.1002/ijfe.2020` |

## C. Risc politic / geopolitic (pentru A1 + A2)

| # | Studiu | Jurnal | De ce e util |
|---|---|---|---|
| 9 | **Caldara & Iacoviello (2022)** — *Measuring Geopolitical Risk* | American Economic Review | Construiește indicele GPR folosit în literatură; justifică variabilele de risc politic. DOI: `10.1257/aer.20191823` |
| 10 | **Li, Liu & Liu (2023)** — *The causal effect of political risk on the stock market: Evidence from a natural experiment* | Australian Economic Papers | Design cauzal pentru risc politic → piață; util la discuția de endogeneitate. DOI: `10.1111/1467-8454.12319` |

## Opționale (dacă vrei mai mult de 10)

- **Hoque & Zaidi (2020)** — risc geopolitic global vs randamente în economii emergente fragile, Borsa Istanbul Review, `10.1016/j.bir.2020.05.001`
- **Salisu et al. (2021)** — risc geopolitic istoric vs randamente în economii avansate, European Journal of Finance, `10.1080/1351847x.2021.1968467`
- **Ma, Wei & Gao (2024)** — riscul politic și „crash risk" pe piețele financiare, IJFS, `10.3390/ijfs12020051`

## Cum le folosim în lucrare

- **Secțiunea teoretică**: ce spun studiile despre legătura încredere / EPU / risc politic → randamente (A1, A2).
- **Justificarea variabilelor**: EPU → coloana `epu`; risc politic → `pol_stab` (WGI) și literatura GPR; încredere → `esi`.
- **Metodologie**: Elroukh (2025) și Chiang (2022) pentru panel/global, Li et al. (2023) pentru discuția de cauzalitate.
- **Discuții**: comparația rezultatelor noastre (R² ≈ 8%, fără semnal) cu literatura, care în general găsește efecte semnificative pe serii de timp sau piețe specifice → diferența se explică prin frecvență, țară și metodă.

*Sursele au fost căutate în OpenAlex (căutare pe titlu + abstract, 2020-2025). Pot prelua abstractele sau textul integral pentru cele open-access dacă vrei să le citești.*
