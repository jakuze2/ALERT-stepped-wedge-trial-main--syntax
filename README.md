# ALERT Study — Main Results Paper: Analysis Code

Stata syntax (do-files) for the ALERT study main results paper, covering the full
pipeline from raw-data cleaning through outcome derivation, modelling and
meta-analysis.

ALERT (Action Leveraging Evidence to Reduce perinatal morTality and morbidity in
sub-Saharan Africa) is a stepped-wedge cluster-randomised trial conducted in 16
hospitals across Benin, Malawi, Tanzania and Uganda.

Project website: https://alert.ki.se · About ALERT: https://alert.ki.se/about-alert/

> This repository contains **analysis syntax only**. It does not contain
> individual-level participant data, which cannot be shared publicly for ethical
> and data-protection reasons.

## Pipeline

The code runs in two stages — **data cleaning** first, then **analysis**.
`0_ALERT_pipeline_master.do` (repository root) documents and chains the full
sequence:

```
  0_ALERT_pipeline_master.do  (orchestrates the stages below)
        │
  DATA CLEANING  (Data cleaning/)                ANALYSIS  (Main analyses/)
  ──────────────────────────────                 ──────────────────────────
  0a. Prepare Benin dataset
  0b. Appending all countries                    2026_06_12_ALERT_Analysis_final_clean.do
  1a. Cleaning per woman             ─────────▶    (outcomes, tables, per-hospital models,
  1a. i. Clean baby morbidity                       export of outcomeX.dta effect estimates)
  1b. Reshaping (wide to long)                            │
                                                          ▼
                                                 2026_06_12_metaanalyses_clean.do
                                                   (metan pooling + forest plots)
```

The cleaning do-files are published **exactly as used for the paper** and the
handoff between them is in-memory (their `use`/`save` lines are commented
templates): run steps 0a → 0b → 1a → 1a.i → 1b in one Stata session, loading
the raw country exports and saving outputs at the points marked in the master
do-file.

## Repository contents

### Root

| File | Purpose |
|------|---------|
| `0_ALERT_pipeline_master.do` | Master pipeline runner — documents and chains the cleaning, analysis and meta-analysis stages. Start here. |

### `Data cleaning/` — raw data preparation

| File | Purpose |
|------|---------|
| `0a. Prepare Benin dataset.do` | Prepare the Benin country dataset. |
| `0b. Appending all countries.do` | Append Benin, Malawi, Tanzania and Uganda into one dataset. |
| `1a. Cleaning per woman.do` | Main per-woman cleaning (variable derivation, recodes, labels). |
| `1a. i. Clean baby morbidity (per woman).do` | Clean baby morbidity variables at the woman level. |
| `1b. Reshaping (wide to long).do` | Reshape from one row per woman to one row per baby. |

### `Main analyses/` — analysis and meta-analysis

| File | Purpose |
|------|---------|
| `2026_06_12_ALERT_Analysis_final_clean.do` | Main analysis: dates, per-protocol / randomisation / intervention / treatment variables, outcome derivation, Table 1–3 descriptives, per-hospital mixed-effects (`melogit` / `mixed`) and `xtgee` models, and export of per-hospital effect estimates to `outcomeX.dta` files. |
| `2026_06_12_metaanalyses_clean.do` | Random-effects meta-analysis (`metan`) of the exported per-hospital estimates — one forest plot per outcome — plus the Supplementary Figure S4 panel. |

### Other

| File | Purpose |
|------|---------|
| `Authors.docx` | Full author list (main authors and ALERT study team). |
| `LICENSE` | MIT License. |

## Analysis overview

The trial uses a stepped-wedge design: hospitals are randomised into four groups
that cross from control to intervention at successive steps. The treatment
indicator (`treat`) marks post-crossover hospital-periods. For each outcome the
code fits a model **per hospital** and stores the treatment log-odds (or mean
difference), its standard error and p-value to a small dataset; `metan` then
pools these 16 estimates into a random-effects summary with a forest plot.

Outcomes exported for meta-analysis include: fresh stillbirths, early perinatal
mortality, low Apgar (<7), neonatal seizures, caesarean section, severe maternal
morbidity, fetal-heart and fetal-monitoring process indicators, resuscitation,
companionship, early ambulation, breastfeeding, and the responsiveness and
respectful-care (mistreatment) scores from exit interviews. Sensitivity
(excluding individual hospitals) and per-protocol variants are also produced.

## Software requirements

* **Stata** (version 17 or later recommended).
* User-written / additional commands: **`metan`**, **`table1`**, and the
  `classify_sga` program used for small-for-gestational-age classification.
  Mixed models use Stata's built-in `melogit`, `mixed`, `xtgee` and `xtlogit`.

Install user commands with, e.g.:

```stata
ssc install metan
ssc install table1
```

## How to run

1. Run the **Data cleaning** do-files in order (`0a` → `0b` → `1a` → `1a. i` →
   `1b`) to build the cleaned analysis datasets.
2. Open `Main analyses/2026_06_12_ALERT_Analysis_final_clean.do`. It is run
   **section by section**: lines consisting of a single `x` / `xx` / `XXXX` are
   *deliberate stop markers* that halt a full top-to-bottom run at the end of
   each block. Run down to a marker, inspect output, then continue. The model
   blocks write `outcomeX.dta` effect-estimate files to the data folder.
3. Open `Main analyses/2026_06_12_metaanalyses_clean.do`, confirm the `cd` path
   (one line near the top) points to that data folder, and run each `metan`
   block to reproduce the pooled estimates and forest plots.

## Paths

Absolute paths in the analysis do-files use the root **`C:\ALERT\Analysis plan\`**.
Update these to your own directory structure before running (the meta-analysis
file centralises its data folder in a single `cd` line at the top).

## Reproducibility notes

The code is archived as used for the published analysis. Independent code
review noted the following for anyone reproducing the work:

* **Data cleaning** (`Data cleaning/`): no user-written packages are needed
  (Stata ≥14). Run in **GUI Stata**, not batch mode (`br` in step 1a.i errors in
  batch), with default `set varabbrev on`. The do-files match French free-text
  exactly as encoded in the raw exports — preserve file encoding when copying.
  The reshape in step 1b requires unique, non-missing `alert_id`. `label define`
  statements error if a step is re-run on the same dataset; restart from a
  fresh load. The pipeline is designed for the appended four-country dataset.
* **Main analysis**: it is run section by section (see stop markers). Some
  blocks were superseded during analysis development and retained for
  transparency — in particular, `outcome5a.dta` (caesarean section) is written
  by more than one block, and the final `melogit`-based block is the one used;
  `estat icc` after each loop reflects the last-fitted hospital model. Loops
  over `forval j=11/44` intentionally span the non-contiguous hospital codes
  (11–14, 21–24, 31–34, 41–44); `capture` skips the empty codes.
* **Outcome definitions** follow the trial protocol; recode conditions are
  retained exactly as run for the paper.

## Citation

If you use this code, please cite: Akuze, J., Alsina, M. del R., Straneo, M., Sun, S., Annerstedt, K., Waiswa, P., ALERT study team, & Hanson, C. (2026). ALERT stepped-wedge trial in Benin, Malawi, Tanzania and Uganda — full Stata pipeline (data cleaning, analysis and meta-analysis) (v1.0.0). Zenodo. https://doi.org/10.5281/zenodo.20671445

## License

Recommended: release the code under the **MIT License** (or another OSI-approved
licence of your choice) so it can be reused with attribution. Add a `LICENSE`
file before publishing.
