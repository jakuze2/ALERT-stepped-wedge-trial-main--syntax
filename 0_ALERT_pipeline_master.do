//=============================================================================
//  Program:    0_ALERT_pipeline_master.do
//  Project:    ALERT Study (stepped-wedge trial, Benin/Malawi/Tanzania/Uganda)
//  Task:       Master pipeline runner - documents and chains the full sequence
//              from raw-data cleaning to analysis and meta-analysis.
//  Author:     Joseph Akuze
//
//  PIPELINE
//  ========
//   STAGE 1  Data cleaning          (folder: "Data cleaning")   - steps 0a-1b
//   STAGE 2  Main analysis          (folder: "Main analyses")   - run section
//            by section; exports per-hospital outcomeX.dta estimates
//   STAGE 3  Meta-analysis (metan)  (folder: "Main analyses")   - pools the
//            exported estimates, one forest plot per outcome
//
//  IMPORTANT - how the cleaning stage works
//  ----------------------------------------
//  The cleaning do-files are published exactly as used for the paper. They
//  contain NO active use/save statements: the handoff between steps is
//  IN-MEMORY, so Stage 1 must be run in ONE Stata (GUI) session, in order,
//  with you loading the raw country exports and saving the outputs at the
//  marked points. Raw data are not distributed with this code.
//=============================================================================

*------------------------------------------------------------------------------
* Set this to the folder containing this do-file (the repository root)
*------------------------------------------------------------------------------
global ALERTCODE "C:\ALERT\Analysis plan\Main results paper\ALERT paper revision\tracked_final\Dofiles"

*==============================================================================
* STAGE 1 - DATA CLEANING  (run in one session; do-files unchanged, as published)
*==============================================================================

* Step 0 - load the raw Benin REDCap export yourself, e.g.:
*   use "<your path>\Benin_raw.dta", clear

do "$ALERTCODE\Data cleaning\0a. Prepare Benin dataset.do"

* ... save the prepared Benin dataset, then load Uganda and append
*     Benin / Malawi / Tanzania (see the commented template inside 0b):

do "$ALERTCODE\Data cleaning\0b. Appending all countries.do"

* The appended 4-country dataset is now in memory. Continue without clearing:

do "$ALERTCODE\Data cleaning\1a. Cleaning per woman.do"

do "$ALERTCODE\Data cleaning\1a. i. Clean baby morbidity (per woman).do"

do "$ALERTCODE\Data cleaning\1b. Reshaping (wide to long).do"

* ... save the resulting long (per-baby) dataset yourself, e.g.:
*   save "<your path>\long_data.dta", replace

*==============================================================================
* STAGE 2 - MAIN ANALYSIS
*==============================================================================
* Do NOT 'do' this file top-to-bottom: it is designed to be run SECTION BY
* SECTION (single x / xx / XXXX lines are deliberate stop markers). Open it
* in the Do-file Editor and run block by block:
*
*   "$ALERTCODE\Main analyses\2026_06_12_ALERT_Analysis_final_clean.do"
*
* This stage derives outcomes, produces the descriptive tables
* (Results_Table1.xlsx), and exports per-hospital effect estimates
* (outcomeX.dta files) used by Stage 3.

*==============================================================================
* STAGE 3 - META-ANALYSIS
*==============================================================================
* Requires the outcomeX.dta files from Stage 2 and the metan package
* (ssc install metan). Each block can be run independently:
*
*   "$ALERTCODE\Main analyses\2026_06_12_metaanalyses_clean.do"
