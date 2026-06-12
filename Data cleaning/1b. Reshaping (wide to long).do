*Author: Jonas Samuelsson
*Purpose: Reshape data deom wide to long format to enable analysis per baby
*Date file created: July 5 2022
*Date file last updated: July 19 2023
*Changes: Added additional BW cleaning
*Last editor: María del Rosario Alsina


***********************************************************************************************************************************************************
*************************************************************FIRST DOWNLOAD DATASETS FROM REDCAP***********************************************************
****************************************For Benin, run "0.Prepare Benin dataset" BEFORE you save the dataset***********************************************
***********************************************************************************************************************************************************

***********************************************************************************************************************************************************
****************************************Second run "0.Appending all countries" or use single-country datasets**********************************************
***********************************************************************************************************************************************************

*do "insert your own pathway to 0b. Appending all countries (.do)"

***********************************************************************************************************************************************************
*********************************************************Third run "1a. Cleaning per woman" ************************************************************
***********************************************************************************************************************************************************

*do "insert your own pathway to 1a. Cleaning per woman (.do)"


***********************************************************************************************************************************************************
*********************************************************Fourth run "1a. i. Cleaning baby morbidity" ************************************************************
***********************************************************************************************************************************************************

*do "insert your own pathway to 1a. i. Cleaning baby morbidity (.do)"


***********************************************************************************************************************************************************
************************************************************************RESHAPE DATASET********************************************************************
***********************************************************************************************************************************************************

** Rename child-specific variables (Q23-24,Q26-34,Q36, Q44-48) to put letter indicating child (a-c) at the end of the variable name
rename (q23birth q23abirth q23bbirth) (q23birtha q23birthb q23birthc)
rename (q24mode q24amode q24bmode) (q24modea q24modeb q24modec)
rename (q26pres q26apres q26bpres) (q26presa q26presb q26presc)
rename (q27out q27aout q27bout) (q27outa q27outb q27outc)
rename (q28weight q28aweight q28bweight) (q28weighta q28weightb q28weightc)
rename (q29sex q29asex q29bsex) (q29sexa q29sexb q29sexc)
rename (q30apg q30aapg q30bapg) (q30apga q30apgb q30apgc)
rename (q31lac q31alac q31blac) (q31laca q31lacb q31lacc)
rename (q32resc q32aresc q32bresc) (q32resca q32rescb q32rescc)
qui foreach p in 1 2 3 4 5 6 { 
rename (q33what___`p' q33awhat___`p' q33bwhat___`p') (q33what___`p'a q33what___`p'b q33what___`p'c)
} // loop for multiple response variable
rename (q33nicu q33nicu2 q33nicu3) (q34nicua q34nicub q34nicuc)
rename (q36breast q36abreast q36bbreast) (q36breasta q36breastb q36breastc)
rename (q44status q44astatus q44bstatus) (q44statusa q44statusb q44statusc)
rename (q45status7 q45astatus q45bstatus) (q45statusa q45statusb q45statusc)

** Rename baby morbidity variables
*First drop the "Other illnesses" variables: information in these variables is included in the other options in the "Cleaning baby morbidity" do file and the differences in names can disrupt the running of this do file 
drop q46emorb_mal q46emorb q46gmorb q46gmorb_mal q46lmorb_mal q46lmorb q46nmorb q46nmorb_mal q46smorb_mal q46smorb q46umorb q46umorb_mal q46fmorb q46mmorb q46tmorb    
*BABY 1
rename (q46amorb q46bmorb q46cmorb q46dmorb) (q46amorba q46bmorba q46cmorba q46dmorba)
*BABY 2
rename (q46hmorb q46imorb q46jmorb q46kmorb) (q46amorbb q46bmorbb q46cmorbb q46dmorbb)
*BABY 3
rename (q46omorb q46pmorb q46qmorb q46rmorb) (q46amorbc q46bmorbc q46cmorbc q46dmorbc)
*Rename malformation variable 
rename (malformation_1 malformation_2 malformation_3) (q46malfa q46malfb q46malfc)

*Rename baby intervention variables 
rename (q47aint q47bint q47cint q47dint q47eint) (q47ainta q47binta q47cinta q47dinta q47einta)
rename (q47fint q47gint q47hint q47iint q47jint) (q47aintb q47bintb q47cintb q47dintb q47eintb)
rename (q47kint q47lint q47mint q47nint q47oint) (q47aintc q47bintc q47cintc q47dintc q47eintc)
rename (q48dod q48adod q48bdod) (q48doda q48dodb q48dodc)

*Rename baby-specific time variables 
rename (adm_birth1 adm_birth2 adm_birth3) (adm_birtha adm_birthb adm_birthc)


** reshape using each child-specific variable, creating a new variable "babynr" by the suffixes (a-e)
reshape long q23birth q24mode q26pres q27out q28weight q29sex q30apg q31lac q32resc q34nicu q36breast q44status q45status q48dod q33what___1 q33what___2 q33what___3 q33what___4 q33what___5 q33what___6 q46amorb q46bmorb q46cmorb q46dmorb q46malf q47aint q47bint q47cint q47dint q47eint adm_birth, i(alert_id) j(babynr,string)
replace babynr="1" if babynr=="a" // change babynr to numbers indicating first born, second born etc.
replace babynr="2" if babynr=="b"
replace babynr="3" if babynr=="c"


drop if q24mode==. // drop all automatically created births that do not have mode of birth, as reshaping gives each mother 5 births

** relabel variables
label variable q24mode "24. Mode of birth"
label define q24model 1 "1. Spontaneous vaginal" 2 "2. Caesarean section" 3 "3. Vacuum extraction" 4 "4. Forceps" 5 "5. Assisted breech"
label values q24mode q24model

label variable q26pres "26. Presentation of baby"
label define q26presl 1 "1. Cephalic" 2 "2. Breech" 3 "3. Transverse" 
label values q26pres q26presl

label variable q27out "27. Babys outcome"
label define q27outl 1 "1. Alive" 2 "2. Fresh stillbirth" 3 "3. Macerated stillbirth"
label values q27out q27outl

label variable q28weight "28. Birthweight in grams"

label variable q29sex "29. Baby sex"
label define q29sexl 1 "Female" 2 "Male" 
label values q29sex q29sexl

label variable q30apg "30. APGAR at 5 min"

label variable q31lac "31. Lactate for sub-sample"

label variable q32resc "32. Any resuscitation, Stimulation/ suction"
label define q32rescl 1 "Yes" 0 "No" 
label values q32resc q32rescl

label variable q34nicu "34. Admission to NICU/NCU"
label define q34nicul 1 "Yes" 0 "No" 
label values q34nicu q34nicul

label variable q36breast "36. When was breastfeeding initiated?"
label define q36breastl 1 "1. Yes, within one hour after birth" 2 "2. Yes, between 1 hour and 24 hours after birth" 3 "3. Yes, after first day" 4 "4. Breastfeeding was not initiated before discharge or at 7 completed days after birth" 9 "5. Unknown" 
label values q36breast q36breastl

label variable q44status "44. Status of baby 1 at 1 hour"
label define q44statusl 1 "Alive" 2 "Dead"
label values q44status q44statusl

label variable q45status "45. Status of baby at day of discharge or referral or day 7"
label define q45statusl 1 "1. Alive" 2 "2. Alive and referred to higher facility" 3 "3. Died within 24 h" 4 "4. Died after 24 h" 5 "5. Unknown" 
label values q45status q45statusl

label variable q48dod "48. Date of discharge, referral or death"

label variable q33what___1 "33. If yes, what was done ? (choice=1. Stimulation)"
label variable q33what___2 "33. If yes, what was done ? (choice=2. Suction)"
label variable q33what___3 "33. If yes, what was done ? (choice=3. Bag & mask)"
label variable q33what___4 "33. If yes, what was done ? (choice=4. Chest compressions)"
label variable q33what___5 "33. If yes, what was done ? (choice=5. CPAP)"
label variable q33what___6 "33. If yes, what was done ? (choice=6. Unknown)"
label define q33what___1l 0 "Unchecked" 1 "Checked" 
label define q33what___2l 0 "Unchecked" 1 "Checked" 
label define q33what___3l 0 "Unchecked" 1 "Checked" 
label define q33what___4l 0 "Unchecked" 1 "Checked" 
label define q33what___5l 0 "Unchecked" 1 "Checked" 
label define q33what___6l 0 "Unchecked" 1 "Checked"
label values q33what___1 q33what___1l
label values q33what___2 q33what___2l
label values q33what___3 q33what___3l
label values q33what___4 q33what___4l
label values q33what___5 q33what___5l
label values q33what___6 q33what___6l


label variable q46amorb "46a. Asphyxia/hypoxic-ischemic insult"
label variable q46bmorb "46b. Seizures any/ever"
label variable q46cmorb "46c. Preterm birth"
label variable q46dmorb "46d. Neonatal Infection"
label variable q46malf "46e. Malformations"
label define q46amorbl 1 "Yes" 0 "No" 
label define q46bmorbl 1 "Yes" 0 "No" 
label define q46cmorbl 1 "Yes" 0 "No" 
label define q46dmorbl 1 "Yes" 0 "No" 
label define q46malfl 1 "Yes" 0 "No" 
label values q46amorb q46amorbl
label values q46bmorb q46bmorbl
label values q46cmorb q46cmorbl
label values q46dmorb q46dmorbl
label values q46malf q46malfl


label variable q47aint "47a. Referred to NICU/NCU in hospitals"
label variable q47bint "47b. Referred to NICU/NCU in another hospital"
label variable q47cint "47c. Antibiotics"
label variable q47dint "47d. MG-sulfate for neuroprotection of neonate"
label variable q47eint "47e. Kangaroo Mother Care (KMC)"
label define q47aintl 1 "Yes" 0 "No" 
label define q47bintl 1 "Yes" 0 "No" 
label define q47cintl 1 "Yes" 0 "No" 
label define q47dintl 1 "Yes" 0 "No" 
label define q47eintl 1 "Yes" 0 "No" 
label values q47aint q47aintl
label values q47bint q47bintl
label values q47cint q47cintl
label values q47dint q47dintl
label values q47eint q47eintl

lab var adm_birth "Time from admission to birth"


*save "long_data.dta"

*Drop additional babies with BW<1000grs
drop if q28weight<1000
