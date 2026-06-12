//=============================================================================
//  Program:    metaanalyses_clean.do
//  Project:    ALERT Study (stepped-wedge trial)
//  Task:       Random-effects meta-analysis (metan) of the per-hospital
//              effect estimates exported by ALERT_Analysis_final.do.
//              One metan / forest plot per exported outcome dataset.
//  Author:     Joseph Akuze
//  Software:   Stata, metan
//
//  Each block loads the relevant outcomeX.dta (per-hospital treat_beta,
//  treat_se, pvalue) and pools with metan. Binary outcomes are pooled on
//  the odds-ratio scale (eform); the two exit-interview score outcomes
//  (responsiveness, mistreatment) are continuous mean differences.
//=============================================================================

* Folder where ALERT_Analysis_final.do saved the exported outcome datasets.
* Edit this single line if you run the file on a different machine.
cd "C:\ALERT\Analysis plan\2023_09_04_DATA\"

**# Second stage of labour monitoring documented (q20sec)
use "outcomex.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospn) rcols(pvalue) forestplot(astext(49)) ///
	favours(worse documentation # better documentation) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Fresh stillbirths - SENSITIVITY (Nachingwea/hospn 33 excluded)
use "outcome1_SENSITIVITY.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(fewer fresh stillbirths # more fresh stillbirths) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Early perinatal mortality (eperi)
use "outcome2_newMAY.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(fewer early perinatal deaths # more early perinatal deaths) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Low Apgar score <7 (lowapg)
use "outcome3_new22.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(fewer low Apgar # more low Apgar) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Neonatal seizures (seizures)
use "outcome4_new.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(fewer seizures # more seizures) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Caesarean section - PRIMARY (CS)
* outcome5a.dta is the primary CS effect-estimate file. Depending on which model
* block last wrote it, the hospital id column is named hosp or hospn - if metan
* errors on lcols, switch hosp <-> hospn.
use "outcome5a.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hosp) rcols(pvalue) forestplot(astext(49)) ///
	favours(other modes of delivery # CS mode of delivery) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Caesarean section - PER-PROTOCOL (CS)
use "outcome5_PerProtocol.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(other modes of delivery # CS mode of delivery) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Caesarean section - SENSITIVITY (hospn 33 excluded)
use "outcome5a_SENSITIVITY2.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(other modes of delivery # CS mode of delivery) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Caesarean section - SENSITIVITY (Mitundu/hospn 23 excluded)
use "outcome5a_SENSITIVITY.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(other modes of delivery # CS mode of delivery) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Severe maternal morbidity (matmorb)
use "outcome10_new.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(less morbidity # more morbidity) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Responsiveness final score - exit interviews (mixed model)
use "outcomeX_responsive_NEW.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random effect(Effect) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(less responsiveness # more responsiveness) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Mistreatment / respectful care final score - exit interviews (mixed model)
use "outcomeX_mistreatment_NEW.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random effect(Effect) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower respectful treatment # higher respectful treatment) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Fetal heart check on admission (q16fet_p)
use "outcomex_fetalheart_admiss.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hh) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Fetal heart check on admission - alt coding (q16fet_p)
use "outcomex_fetalheart_check_NEW.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospn) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Fetal monitoring documented 1st stage (q18_0fhmeas_p)
use "outcomex_fetmon_1ststage.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hh) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Fetal monitoring documented 2nd stage (q21secfet)
use "outcomex_fetmon_2ndstage3.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hh) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Resuscitation for babies with Apgar <7 (resapg2)
use "outcomex_resusitation.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hh) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Companion present during labour - e-registry (q39comp1_p)
use "outcome11a_new.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Companion present during birth - e-registry (q39comp2_p)
use "outcome12a_new.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Companion during labour - exit interviews (s7q1_comp_cat)
use "outcomeX_companion_1st_New.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Companion during birth - exit interviews (s7q2_stay_cat)
use "outcomeX_companion_2nd_New.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Early ambulation - exit interviews (early_ambulat)
use "outcomeX_early_ambulat_NEW.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Breastfeeding within 1 hour after CS birth (q36breast_p2)
use "outcome7_new2_CS_birth.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hh) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

**# Immediate breastfeeding - exit interviews (immediate_feed)
use "outcomeX_immediatfeed_NEW.dta", clear
format pvalue %9.4f
metan treat_beta treat_se, random eform effect(Odds Ratio) ///
	lcols(hospnam) rcols(pvalue) forestplot(astext(49)) ///
	favours(lower rate # higher rate) textsize(117) boxsca(80) xsize(8) ysize(6)

//=============================================================================
//  Supplementary Figure S4 - combine individual forest plots into one panel
//  (run after the .gph files above have been saved by the blocks of interest)
//=============================================================================
graph combine ///
	"C:\ALERT\Analysis plan\Main results paper\ALERT paper revision\tracked_final\Final Figures\S4a_fsb.gph" ///
	"C:\ALERT\Analysis plan\Main results paper\ALERT paper revision\tracked_final\Final Figures\S4b_eperi.gph" ///
	"C:\ALERT\Analysis plan\Main results paper\ALERT paper revision\tracked_final\Final Figures\S4c_CS.gph" ///
	"C:\ALERT\Analysis plan\Main results paper\ALERT paper revision\tracked_final\Final Figures\S4d_hie.gph" ///
	"C:\ALERT\Analysis plan\Main results paper\ALERT paper revision\tracked_final\Final Figures\S4e_Responsive.gph" ///
	"C:\ALERT\Analysis plan\Main results paper\ALERT paper revision\tracked_final\Final Figures\S4f_Mistreat.gph" 