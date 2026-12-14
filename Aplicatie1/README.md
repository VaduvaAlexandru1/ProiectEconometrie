# Aplicația 1 — Regresie pe date transversale + introducere în ML

## Scop

Explicăm **de ce diferă performanța bursieră între țări** într-un singur an (ex. 2024), folosind încrederea investitorilor, riscul politic și controale macro. Apoi comparăm modelul econometric clasic cu modele ML (regularizate), pentru a evidenția diferența explicativ vs predictiv.

## Eșantion

- **Unitate:** țară (≈ 35–40 țări OECD/UE), **sau** acțiune individuală (N mare), dacă vrei putere statistică mai mare.
- **Moment:** un an reprezentativ (eventual media ultimilor 2–3 ani pentru stabilitate).
- **Split:** train / test (ex. 70/30) pentru evaluare în afara eșantionului.

## Variabile

| Tip | Variabilă |
|---|---|
| Y | randament anual indice bursier / volatilitate realizată |
| X interes | încredere consumatori (ESI), stabilitate politică (WGI), EPU |
| Controale | creștere PIB, inflație, șomaj, rata dobânzii |
| Dummy | criză, an electoral, regiune |

## Pași metodologici

1. **EDA:** descriptive, histograme, matrice de corelații, valori extreme.
2. **Diagnostic „Gauss”:** teste de normalitate pe randamente și reziduuri (Jarque–Bera, Shapiro), discuție random walk / EMH.
3. **Model OLS multiplu:** estimare, interpretare economică a coeficienților.
4. **Validare:** semnificație parametri, R² ajustat, teste ipoteze clasice (heteroscedasticitate, multicoliniaritate/VIF, normalitate reziduuri) + corecții (erori robuste).
5. **Evaluare predictivă:** RMSE, MAE, MAPE, R² ajustat pe setul de test.
6. **Extinderi:** formă log-log / polinomială, dummy, termeni de interacțiune (ex. încredere × stabilitate politică).
7. **Regularizare + ML:** Ridge, Lasso, Elastic Net; opțional Random Forest / Gradient Boosting.
8. **Comparație:** model econometric optim vs modele ML; discuție interpretabilitate vs acuratețe.

## Rezultat așteptat

- coeficienți semnificativi și cu semn economic plauzibil pentru încredere / stabilitate politică;
- o parte din variație rămâne neexplicată → argument pentru „zgomot agregat” (pattern emergent), nu neapărat semnal emoțional.

## Pachete R sugerate

`readxl`, `dplyr`, `ggplot2`, `corrplot`, `lmtest`, `sandwich`, `car`, `glmnet`, `randomForest`, `caret` / `tidymodels`, `moments`, `tseries`.

## Livrabile

- secțiunea A1 din infografic (grafice + tabel coeficienți + comparație modele);
- secțiunea A1 din scriptul R, comentată și reproductibilă;
- extrasul de date folosit (CSV).
