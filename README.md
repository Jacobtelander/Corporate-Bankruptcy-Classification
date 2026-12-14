# Corporate Bankruptcy Classification

Project work for the Machine Learning course at Uppsala University. We compare
regularised logistic regression, random forest and a feedforward neural network
for predicting corporate bankruptcy from financial ratios.

## Data

[Taiwanese Bankruptcy Prediction](https://archive.ics.uci.edu/dataset/572/taiwanese+bankruptcy+prediction),
UCI Machine Learning Repository (CC BY 4.0, DOI 10.24432/C5004D).
6,819 companies listed in Taiwan, 1999–2009, 95 financial indicators and a
bankruptcy label. About 3.2% of the companies went bankrupt.

The data is downloaded by `R/00_download_data.R`. If the download fails, get
the zip file from the UCI page and put `data.csv` in `data/raw/`.

## Shared setup (identical for all models)

These parts are already written and must **not** be changed by individual model
scripts. Any change is agreed by the whole group and re-run once.

| Step | Script | What it fixes |
| --- | --- | --- |
| Split | `R/01_split.R` | One stratified 25% test set and one set of stratified 5-fold CV folds on the training data (seed 2026). Saved in `data/processed/split.rds`, which is committed. |
| Preprocessing | `R/02_preprocess.R` | Cleans names, drops constant columns, standardises with training means and SDs. Random forest uses the raw scale, the other models the standardised features. |
| Helpers | `R/utils.R` | PR-AUC, precision/recall/F1, threshold choice, bootstrap CI, class weights, `save_predictions()`. |
| Evaluation | `R/06_evaluate.R` | Same test metrics and one precision–recall figure for all models. |
| Error analysis | `R/07_error_analysis.R` | Missed bankruptcies, false alarms, errors by group. |

## Writing a model script (`03`, `04`, `05`)

Each model script has a header describing its inputs and required output.
In short, every model must:

1. Tune hyperparameters **only** with the shared folds (`d$folds`), choosing the
   combination with the highest mean CV PR-AUC. Never use `d$y_test` for tuning.
2. Use class weights (`obs_weights()` or `class_weights()` in `utils.R`).
3. Produce out-of-fold probabilities for all training rows with the chosen
   hyperparameters, and test-set probabilities from a model refitted on the
   full training set.
4. Choose its threshold with `choose_threshold(y_train, oof_score)`.
5. Finish with `save_predictions()`, which checks the format.

`06_evaluate.R` then evaluates whichever models have saved predictions.

## How to run

Requires R (≥ 4.3). Shared scripts need `ggplot2`. Suggested model packages:
`glmnet`, `ranger`, `keras3`. Lock package versions with `renv::snapshot()`.

From the project root:

```r
source("R/00_download_data.R")
source("R/01_split.R")       # only once; the split is committed
source("R/02_preprocess.R")
source("R/03_logreg.R")      # each owner runs their model
source("R/04_random_forest.R")
source("R/05_neural_net.R")
source("R/06_evaluate.R")
source("R/07_error_analysis.R")
```

or `source("run_all.R")` once every model is written.

## Working together

- One branch per model (e.g. `logreg`, `random-forest`, `neural-net`), merged
  into `main` by pull request.
- Changes to `01`, `02`, `06`, `07` or `utils.R` are discussed with the group first.
- Commit the predictions in `output/predictions/` so anyone can run the evaluation.

## Repository structure

```
data/raw/            original data (data.csv)
data/processed/      split.rds (committed) and processed.rds (generated)
R/utils.R            shared helper functions
R/00–07_*.R          analysis steps, run in order
output/predictions/  saved predictions per model (committed)
output/tables/       CV results, test metrics, error tables
output/figures/      precision-recall curves
output/models/       fitted models (not committed)
report/              report source (ICML template)
```

## Authors

- Jacob Telander
- _add group members_
