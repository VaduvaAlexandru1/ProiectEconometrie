# Aplicația 2 — Model de regresie pe date de tip panel

## Scop

Analizăm **evoluția în timp, în aceeași țară**, a relației dintre performanța bursieră, încrederea investitorilor și riscul politic. Panelul rezolvă ce nu poate A1: șocurile comune în timp și caracteristicile fixe ale țărilor.

## Structură panel

- **Unități (i):** ≈ 35–40 țări.
- **Timp (t):** 2015–2024 (10 ani) → panel echilibrat / aproape echilibrat.
- **Observații:** ~350–400.

## Variabile

Aceleași variabile de bază ca în A1:

| Tip | Variabilă |
|---|---|
| Y | randament anual indice bursier / volatilitate |
| X interes | încredere (ESI), stabilitate politică (WGI), EPU |
| Controale | creștere PIB, inflație, șomaj, rata dobânzii |
| Transformări | logaritmare, standardizare, X laggat (pentru cauzalitate inversă) |

## Pași metodologici

1. **Configurare panel:** structură `i × t`, verificare valori lipsă și echilibru.
2. **Specificare model:** ecuație cu Y, X de interes și controale; justificare economică.
3. **Alegere FE vs RE:**
   - test Hausman (FE vs RE);
   - eventual test Breusch–Pagan LM (RE vs pooled OLS).
4. **Estimare model adecvat:**
   - FE cu efecte fixe de țară **și de timp** (absorb șocurile politice comune);
   - erori standard clusterizate pe țară.
5. **Teste pe reziduuri (opțional):** heteroscedasticitate, autocorelare, normalitate.
6. **Interpretare:** coeficienți în interiorul țării (within), semn și magnitudine economică.
7. **Scenarii de prognoză (opțional):** variație a încrederii / riscului politic → impact estimat pe Y.

## Rezultat așteptat

- efect within al încrederii și riscului politic asupra performanței bursiere;
- separarea clară între „efect de țară” (FE) și „efect de moment” (FE timp);
- validare/invalidare a ideii că pattern-urile sunt doar zgomot.

## Pachete R sugerate

`plm`, `lmtest`, `sandwich`, `clubSandwich`, `dplyr`, `ggplot2`, `stargazer` / `modelsummary`.

## Livrabile

- secțiunea A2 din infografic (tabel FE/RE, test Hausman, grafice evoluție);
- secțiunea A2 din scriptul R, comentată și reproductibilă;
- extrasul panel (CSV lung: țară, an, variabile).
