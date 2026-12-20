# Dicționar de date

Generat de `date/collect_data.py` (ultima rulare: 20 dec 2026). Toate datele provin din surse publice, descărcate direct prin API.

## Structura folderului

| Fișier / Folder | Conținut |
|---|---|
| `collect_data.py` | Colectorul (Python) — descarcă, unifică și exportă totul. Rulează: `python collect_data.py` |
| `raw/` | Descărcările brute, neatinse (JSON World Bank per indicator, JSON Eurostat, EPU `.xlsx`) pentru trasabilitate |
| `panel_master.csv` | Tabel lung: țară × an, **2.569 rânduri**, **215 țări**, ani **2014–2025**, toate variabilele disponibile |
| `a1_cross_section.csv` | Felia pentru A1: anul **2024**, **80 țări** cu date complete pe variabilele de bază |
| `a2_panel.csv` | Felia pentru A2: **2015–2024**, **78 țări × 10 ani = 780 obs.**, panel echilibrat |

## Coloane

| Coloană | Sursă (cod) | Unitate | Definiție | Transformare |
|---|---|---|---|---|
| `country_iso3` | World Bank | cod | Cod țară ISO3 | — |
| `country_name` | World Bank | text | Numele țării (engleză) | — |
| `year` | — | an | Anul observației | — |
| `y_return` | World Bank `CM.MKT.INDX.ZG` | % | Randamentul anual al indicelui bursier principal (S&P Global Equity Indices, % YoY) | — |
| `pol_stab` | World Bank `GOV_WGI_PV.EST` | scor (−2.5…+2.5) | Stabilitate politică / absența violenței (Worldwide Governance Indicators, estimate) | — |
| `esi` | Eurostat `ei_bssi_m_r2` | indice (~100) | Economic Sentiment Indicator (doar țări UE) | media aritmetică a celor 12 luni ale anului (serie ajustată sezonier) |
| `epu` | policyuncertainty.com `All_Country_Data.xlsx` | indice | Economic Policy Uncertainty (20 țări) | media aritmetică a lunilor anului |
| `gdp_growth` | World Bank `NY.GDP.MKTP.KD.ZG` | % | Creștere PIB real (%) | — |
| `inflation` | World Bank `FP.CPI.TOTL.ZG` | % | Inflație CPI (%) | — |
| `unemployment` | World Bank `SL.UEM.TOTL.NE.ZS` | % | Șomaj total (%) | — |
| `gdp_pc` | World Bank `NY.GDP.PCAP.CD` | USD curenți | PIB / locuitor | — |
| `lending_rate` | World Bank `FR.INR.LEND` | % | Rata dobânzii la creditare | acoperire parțială |
| `interest_rate_3m` | Eurostat `irt_st_m` (IRT_M3) | % | Rata dobânzii pe piața monetară la 3 luni | media lunară pe an; acoperire mică — folosiți `lending_rate` ca principal |

## Reguli de selecție a eșantioanelor

- **A1 (`a1_cross_section.csv`):** anul **2024**, toate țările la care `y_return`, `pol_stab`, `gdp_growth`, `inflation` și `gdp_pc` sunt complete → **80 de țări**.
- **A2 (`a2_panel.csv`):** anii **2015–2024**, doar țările cu aceleași variabile complete în fiecare din cei 10 ani → **78 de țări**, panel echilibrat (780 obs.).
- Sub-eșantioanele pentru ESI/EPU se delimitează în analiză (robustețe), nu în CSV-ul de bază.

## Acoperire și limitări (important pentru interpretare)

- **`esi`**: doar țări UE → **26 de țări** în A1, 260 din 780 obs. în A2.
- **`epu`**: 20 țări → **19** în A1, 190 obs. în A2.
- **`interest_rate_3m`**: acoperire foarte mică (7 țări în A1) → se folosește `lending_rate` (30 țări în A1) sau se renunță la dobândă ca control.
- **`unemployment`**: 65/80 în A1, 680/780 în A2 (goluri World Bank, documentate, nu imputate).
- **Outliers de tratat explicit în analiză** (nu sunt eliminate din date): ex. Argentina 2024 cu inflație de ~220 %, Kenya/Pakistan/Sri Lanka cu randamente anuale de +68…+74 %. Recomandare: winsorizare sau eliminare justificată + robustețe.
- `y_return` este randamentul indicelui principal al fiecărei piețe (nu al unui indice unic global) → comparabil ca procent, dar heterogen ca indice.

## Reproductibilitate

1. `python collect_data.py` (necesită internet; Python 3 cu `pandas`, `requests`, `openpyxl`).
2. Analiza econometrică (A1/A2) se face **în R**, citind direct `a1_cross_section.csv` / `a2_panel.csv` (cerința oficială).
