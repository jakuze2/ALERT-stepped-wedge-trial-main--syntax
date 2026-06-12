*Author: Rosario Alsina
*Purpose: Level 1 variable cleaning 
*Date created: January 9 2023	
*Last updated: June 2 2023
*Changes: updated label for amd_birth 
*Last editor: Rosario Alsina


***********************************************************************************************************************************************************
*************************************************************FIRST DOWNLOAD DATASETS FROM REDCAP***********************************************************
****************************************For Benin, run "0.Prepare Benin dataset" BEFORE you save the dataset***********************************************
***********************************************************************************************************************************************************

***********************************************************************************************************************************************************
*********************************************************Second run "0.Appending all countries" or use single-country datasets************************************************************
***********************************************************************************************************************************************************

*do "insert your own pathway to 0b. Appending all countries (.do)"


***********************************************************************************************************************************************************
***********************************************************Create month and week variable for filtering****************************************************
***********************************************************************************************************************************************************
***Year 
gen year = year(dofc(q1date))

***Month
gen month = month(dofc(q1date))
replace month = 13 if year == 2022 & month == 1
replace month = 14 if year == 2022 & month == 2
replace month = 15 if year == 2022 & month == 3
replace month = 16 if year == 2022 & month == 4
replace month = 17 if year == 2022 & month == 5
replace month = 18 if year == 2022 & month == 6
replace month = 19 if year == 2022 & month == 7
replace month = 20 if year == 2022 & month == 8
replace month = 21 if year == 2022 & month == 9
replace month = 22 if year == 2022 & month == 10
replace month = 23 if year == 2022 & month == 11
replace month = 24 if year == 2022 & month == 12
replace month = 25 if year == 2023 & month == 1
replace month = 26 if year == 2023 & month == 2
replace month = 27 if year == 2023 & month == 3
replace month = 28 if year == 2023 & month == 4
replace month = 29 if year == 2023 & month == 5
replace month = 30 if year == 2023 & month == 6
replace month = 31 if year == 2023 & month == 7
replace month = 32 if year == 2023 & month == 8
replace month = 33 if year == 2023 & month == 9
replace month = 34 if year == 2023 & month == 10
replace month = 35 if year == 2023 & month == 11
replace month = 36 if year == 2023 & month == 12
replace month = 37 if year == 2024 & month == 1
replace month = 38 if year == 2024 & month == 2
replace month = 39 if year == 2024 & month == 3
replace month = 40 if year == 2024 & month == 4
replace month = 41 if year == 2024 & month == 5
replace month = 42 if year == 2024 & month == 6
replace month = 43 if year == 2024 & month == 7
replace month = 44 if year == 2024 & month == 8
replace month = 45 if year == 2024 & month == 9
replace month = 46 if year == 2024 & month == 10
replace month = 47 if year == 2024 & month == 11
replace month = 48 if year == 2024 & month == 12

***Week
gen week = week(dofc(q1date))


***********************************************************************************************************************************************************
****************************************************************Clean for eligibility criteria*************************************************************
***********************************************************************************************************************************************************

**********************************************************2. BORN IN THE FACILITY (q2ref & q2aqta)*********************************************************
***Ensure the mothers gave birth in the hospital 

*I. First, change q2aqta from missing to after birth: in the q12 open-text question observations were reported as admission after birth and they were missing for q2aqta
replace q2aqta=3 if q2aqta==. & regexm(q12jcom, "after")
					
*II. Drop if women were referred after they gave birth
drop if q2aqta==3 


****************************************************3. BIRTH WEIGHT BETWEEN 1000 AND 5000GRS (q28weight)***************************************************
***A. The weight should be in grams and within 1000 and 5000. 

*I. First, recode all observations to grams
*BABY 1
replace q28weight=q28weight*1000 if q28weight<10
replace q28weight=q28weight/100 if q28weight>99999
replace q28weight=q28weight/10 if q28weight>9999
*BABY 2
replace q28aweight=q28aweight*1000 if q28aweight<10
replace q28aweight=q28aweight/100 if q28aweight>99999
replace q28aweight=q28aweight/10 if q28aweight>9999
*BABY 3
replace q28bweight=q28bweight*1000 if q28bweight<10
replace q28aweight=q28aweight/100 if q28aweight>99999
replace q28aweight=q28aweight/10 if q28aweight>9999

*II. Round up decimals 
replace q28weight= round(q28weight, 1.0)
replace q28aweight= round(q28aweight, 1.0)
replace q28bweight= round(q28bweight, 1.0)

*III. Drop observations below 1000grs: I think it is better to include this cleaning commmand in the long format. 
*BABY 1
drop if q28weight<1000

*IV. Recode observations above the limit to missing
*BABY 1
replace q28weight=. if q28weight>5000
*BABY 2
replace q28aweight=. if q28aweight>5000
*BABY 3
replace q28bweight=. if q28bweight>5000


********************************************************************4. MATERNAL AGE (q3age)****************************************************************
***The mother's age should be within the range (REDCap range: Min: 13 - Max: 49)

*Drop if mother is younger than 13 or older than 49 
drop if (q3age<13 | q3age>50) & q3age!=.


***********************************************************************************************************************************************************
******************************************************************Clean remaining variables****************************************************************
***********************************************************************************************************************************************************


***********************************************************************5. REFERAL (q2ref)******************************************************************
***Ensure that all women who were referred from other facilities (not from home or community) are checked as referred

*Change q2ref to Yes if women were reported as being referred from a lower level facility or other hospitals
replace q2ref=1 if (q2ref==0 | q2ref==.) & (q2bwhe==2 | q2bwhe==3)


***************************************************************6. NUMBER OF PREGNANCIES (q4grav)***********************************************************
***The range should be between 1 and 15

*Make missing if out of range 
replace q4grav=. if q4grav>15 | q4grav<1
tab q4grav, m


*******************************************7. NUMBER OF PREGNANCIES AND OUTCOME OF IMMEDIATE PREVIOUS PREGNANCY******************************************* 
***Outcome should only be checked if q4grav>1. Compare the # of previous pregnancies with the outcome of previous pregnancy and ensure they are aligned.

*Change q4grav to 2 if q5out was checked as 1, 2, 3 or 4
replace q4grav=2 if (q5out==1 | q5out==2 | q5out==3 | q5out==4) & (q4grav==1 | q4grav==.)
tab q4grav q5out, m


*************************************************************8. PREVIOUS PREGNANCIES AND BIRTHS*********************************************************** 
***Compare the # of previous pregnancies with the # of previous births and ensure they are aligned 

*Change q6par to 0 if no previous pregnancy and no outcome
tab q4grav q6par if q6par>0 & q4grav==1, m 
tab q5out q6par if q6par>0 & q4grav==1, m 
replace q6par=0 if q6par!=. & q4grav==1 & q5out==.


***********************************************************9. NUMBER OF PREVIOUS BIRTHS (q6par)************************************************************
***The range should be 0 to 15

*Make missing if out of range
replace q6par=. if q6par>15
tab q6par, m

**********************************************10. PREVIOUS BIRTHS, PREGNANCIES, AND LAST PREGNANCY OUTCOME*************************************************
***Compare the # of previous births with the # of previous pregnancies and ensure they are aligned

*I. Several observations were reported as no previous births but previous pregnancies (q4grav) and outcomes (q5out). Abortion does not constitute a birth, but the other options do, so q6par should be recorded as 1 if q4grav>1 and q5out is checked for stillbirth, neonatal death, or baby alive.
replace q6par=1 if q6par==0 & (q5out== 2| q5out==3 | q5out==4) & q4grav>1
tab q4grav q5out if q6par==0 & q4grav>1, m 

*II. LEVEL 2 CLEANING: *do "insert your own pathway to 00. Data management procedures(.do)"


****************************************************11. PREVIOUS CAESAREAN (q7ces) AND q12jcom*************************************************************
***All reports of previous CS in q12jcom must be checked as Yes for q7ces	

*Change observations reported as NO or missing for "previous CS" but noted "previous CS scar" in q12jcom to q7ces=YES
	**First, homogenise the text 
	*Delete leading and trailing blanks
foreach v of varlist q12jcom {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q12jcom {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q12jcom {
	replace `v' = strlower(`v')
}

	*Rename miscarriage
replace q12jcom="abortion" if regexm(q12jcom, "miscarriage")

	*Now, change observations reported as NO or missing for "previous CS" but noted "previous CS scar" to q7ces=YES 
replace q7ces=1 if (q7ces==0 | q7ces==.) & regexm(q12jcom, "scar") | regexm(q12jcom, "cicatriciel") | regexm(q12jcom, "caesarean")


******************************************12. NUMBER OF PREVIOUS PREGNANCIES OR BIRTHS AND PREVIOUS CS*****************************************************
***Compare the # of previous pregnancies or previous births with the previous CS variable and ensure they are aligned 

*Change q4grav to 2 if q4grav=1 or missing & q7ces is checked as yes or change q6par to 1 if q6par=0 or missing, q5out is stillbirth, neonatal death or alive at 28 days & q7ces is checked as yes
replace q4grav=2 if (q4grav==1 | q4grav==.) & q7ces==1
replace q6par=1 if (q6par==0 | q6par==.) & q7ces==1 & (q5out==2 | q5out==3 | q5out==4)


****************************************************13. NUMBER OF ANTENATAL CARE VISITS (q8anc)************************************************************
***The range should be between 0 and 12

*Make missing if out of range
replace q8anc=. if q8anc>12


*******************************************14. NUMBER OF ANTENATAL CARE VISITS AND ANTENATAL COMPLICATIONS*************************************************
***Compare # of ANC visits and antenatal complications [q8anc] & [q12 a-i com] and make sure they align

*Recode q8anc=0 to 1 if q12 is checked as YES (not if it is checked NO because that can be wrongly checked and still have not received ANC)
replace q8anc=1 if (q12acom==1 | q12bcom==1 | q12ccom==1 | q12dcom==1 | q12ecom==1 | q12fcom==1 | q12gcom==1 | q12hcom==1 | q12icom==1) & (q8anc==0 | q8anc==.)


******************************************************************15. GESTATIONAL AGE (q9aga)**************************************************************
***A. FORMAT

*I. When data was detringed numbers were turned into three figure integers (i.e., "27sa 2" turned into 272), so we need to divide them to match the format from the other countries
replace q9aga=q9aga/10 if q9aga>100 & q9aga<1000
replace q9aga=q9aga/100 if q9aga>1000 & q9aga<10000
replace q9aga=q9aga/1000 if q9aga>10000

*II. Now, round GA to complete number of weeks
replace q9aga= round(q9aga)

***B. RANGE

*Make missing if out of range (<28 or >44)
replace q9aga=. if q9aga<28 | q9aga>44


****************************************************************16. SYPHILIS RESULTS (q10syp)**************************************************************
***No cleaning
replace q10syp=1 if q10syp==0 & regexm(q12jcom, "sphilis") | regexm(q12jcom, "syphilis")

*******************************************************************17. HIV RESULTS (q11hiv)****************************************************************
***No cleaning


										********************************************************************************
										*********************18. ANTENATAL COMPLICATIONS (q12*com)**********************
										********************************************************************************
*A. MULTIPLE PREGNANCY
*B. HYPERTENSIVE DISORDERS
*C. PRETERM LABOUR
*D. PROM
*E. CARDIAC/RENAL DISEASE
*F. GESTATIONAL DIABETES
*G. DIABETES MELLITUS
*H. MALARIA
*I. SEVERE ANAEMIA
***NO CLEANING

***********************************************************J. OPEN TEXT QUESTION (q12jcom)*****************************************************************
***Data collected in this question overlaps with the other variables, make sure they align 

*For analysis on data collected before May 2022, the open text question is the higher-level variable, so change any of the listed variables to "Yes" if it is reported in the open text and checked as "No" in the other options
	***I. HOMOGENISE THE TEXT **These commands were run when cleaning q7ces**
	*CS: already cleaned 

	*ANAEMIA
*Change from NO to YES for severe anaemia 
replace q12icom=1 if (q12icom==0 | q12icom==.) & regexm(q12jcom, "blood trans") | regexm(q12jcom, "anemie 7g")

	*MULTIPLE GESTATION
*Change q12acom to YES
replace q12acom=1 if regexm(q12jcom, "gÃ©mellaire") | regexm(q12jcom, "twin") & (q12acom==0 | q12acom==.)

	*MALARIA
*Change q12hcom to YES
replace q12hcom=1 if (q12hcom==0 | q12hcom==.) & regexm(q12jcom, "malaria")

	*PROM
*Change q12dcom to YES for observations reported as PROM
replace q12dcom=1 if (q12dcom==0 | q12dcom==.) & regexm(q12jcom, "membranes") | regexm(q12jcom, "prom")

	*HTA
*Change q12bcom from No to Yes
replace q12bcom=1 if (q12bcom==0 | q12bcom==.) & regexm(q12jcom, "hta") | regexm(q12jcom, "hypertension")

	*ECLAMPSIA
*Recode q12bcom to YES
replace q12bcom=1 if regexm(q12jcom, "eclampsia") | regexm(q12jcom, "clampsie") | regexm(q12jcom, "pre eclampsia") | regexm(q12jcom, "pre eclampsie") | regexm(q12jcom, "hellp") & (q12bcom==0 | q12bcom==.)

	*DIABETES 
*Change q12gcom from No to yes/no
replace q12fcom=1 if q12fcom==0 & regexm(q12jcom, "gestational diabetes")

*K. INTRAUTERINE FETAL DEATH
*L. PREVIOUS CS
*M. CORD COMPLICATIONS 
*N. URINARY TRACT INFECTIONS
***NO CLEANING


*************************************************19. ONSET OF LABOUR (q13onq) and INDICATION OF INDUCTION (q13aind)****************************************
***The q13aind* variable should only be visible if the onset of labour is "2. Induced". We checked inconsistencies and we decided that q13aind has higher hierarchy

*Change q13onq to "Induced" if q13aind is checked
replace q13onq=2 if q13aind___1==1 & (q13onq==1 | q13onq==3 | q13onq==.)
replace q13onq=2 if q13aind___2==1 & (q13onq==1 | q13onq==3 | q13onq==.)
replace q13onq=2 if q13aind___3==1 & (q13onq==1 | q13onq==3 | q13onq==.)
replace q13onq=2 if q13aind___4==1 & (q13onq==1 | q13onq==3 | q13onq==.)
replace q13onq=2 if q13aind___5==1 & (q13onq==1 | q13onq==3 | q13onq==.)
replace q13onq=2 if q13aind___6==1 & (q13onq==1 | q13onq==3| q13onq==.)


*20. INDICATION OF INDUCTION (q13aind) and ANTENATAL COMPLICATIONS (q12com - HTA & PROM) - LEVEL 2 CLEANING 


****************************************************************21. CERVICAL DILATION (q14acervix)*********************************************************
***A. The range should be between 0 and 10

*Round up and make missing if out of range
tab q14acervix, m 
replace q14acervix= round(q14acervix, 1.0)
replace q14acervix=. if q14acervix>10


***************************************************************22. AUGMENTATION OF LABOUR (q15aug)*********************************************************
***A. This variable should only be visible if q13onq== 1 or 2 

*Change q15aug to missing if q13onq=3 and mode of birth is CS
replace q15aug=. if q13onq==3 & q15aug==1 & (q24mode==2 | q24amode==2 | q24bmode==2)


*23. FETAL HEARTBEAT AT ADMISSION (q16fet)
***No cleaning


*24. PRE-TERM LABOUR (q17pret)
***No cleaning

*25. PRE-TERM LABOUR AND LUNG MATURATION (q17pret & q17adex) 
***No cleaning

*****************************************************26. TOTAL NUMBER OF DEXAMETHASONE DOSES (q17cdos)*****************************************************
***A. Values range from 1 to 200 and this should be restricted

*Make missing if over 50 doses
replace q17cdos=. if q17cdos>50 

***B. This variable should only be visible if q17adex is YES

*Change q17adex to 1 if number of doses are reported 
replace q17adex=1 if (q17adex==0 | q17adex==. | q17adex==2) & q17cdos>0 & q17cdos!=.


*27. FETAL HEARTBEAT MEASURED IN FIRST STAGE (q18_0fhmeas)
***No cleaning


*******************************************28. FETAL HEARTBEAT ABNORMALITY DURING THE FIRST STAGE (q18anom)********************************************	
***A. Check inconsistencies with skip logic: no cleaning 
***B. Cross-check with q18_0fhmeas 

*Change q18_0fhmeas to YES if an abnormality was detected
replace q18_0fhmeas=1 if q18anom==1 & (q18_0fhmeas==0 | q18_0fhmeas==.)


*************************************************************29. SENIOR MIDWIFE INFORMED (q19binfo)********************************************************
***This variable should only be visible if heartbeat was assessed, and abnormalities were found

*Change q19binfo to No if heartbeat was not measured and no abnormalities were reported
replace q19binfo=0 if q18anom!=1 & q18_0fhmeas!=1 & q19binfo==1


****************************************************************30. DOCTOR ON CALL INFORMED (q19cdoc)******************************************************
***This variable should only be visible if heartbeat was assessed, and abnormalities were found

*Change q19cdoc to No if heartbeat was not measured and no abnormalities were reported
replace q19cdoc=0 if q18anom!=1 & q18_0fhmeas!=1 & q19cdoc==1


*******************************************************************31. DECISION (q19ddec)******************************************************************
***This variable should only be visible if heartbeat was assessed, and abnormalities were found

*Change q19ddec to missing if heartbeat was not measured and no abnormalities were reported
replace q19ddec=. if q18anom!=1 & q18_0fhmeas!=1 & (q19ddec==1 | q19ddec==2)


*************************************************32. DOCUMENTATION OF SECOND STAGE OF LABOR (q20sec)*******************************************************
***B. Check inconsistencies with skip logic: no cleaning


*33. FETAL HEARTBEAT MEASURED IN SECOND STAGE (q21secfet)
***No cleaning

**********************************************34. FETAL HEARTBEAT ABNORMALITY DURING SECOND STAGE (q22path)************************************************
***This variable should only be visible if heartbeat was measured

*Change q21 to yes if fetal heartbeat abnormality was detected
replace q21secfet=1 if q22path==1 & q21secfet==0


*35. WAS THE SENIOR MIDWIFE INFORMED (q22binfo)
***No cleaning


*36. WAS THE DOCTOR ON CALL INFORMED (q22cdoc)
***No cleaning


*37. DECISION (q22ddec)
***No cleaning


******************************************************************38. MODE OF BIRTH (q24)******************************************************************
***A. Align with number of babies: 

*If the observations fulfil the BW, sex, Apgar, and outcome at discharge replace q25babies
replace q25babies=2 if (q25babies==1 | q25babies==.) & (q24amode==1 | q24amode==2 | q24amode==3 | q24amode==4 | q24amode==5) & q28aweight!=. & q29asex!=. & q30aapg!=. & q45astatus!=.
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & (q24bmode==1 | q24bmode==2 | q24bmode==3 | q24bmode==4 | q24bmode==5) & q28bweight!=. & q29bsex!=. & q30bapg!=. & q45bstatus!=.

*If the inconsistencies do not fulfil the criteria, change q24 to missing
replace q24amode=. if (q25babies==1 | q25babies==.) & (q24amode==1 | q24amode==2 | q24amode==3 | q24amode==4 | q24amode==5) & q28aweight==. & q29asex==. & q30aapg==. & q45astatus==.
replace q24bmode=. if (q25babies==1 | q25babies==2 | q25babies==.) & (q24bmode==1 | q24bmode==2 | q24bmode==3 | q24bmode==4 | q24bmode==5) & q28bweight==. & q29bsex==. & q30bapg==. & q45bstatus==.


*39. INDICATION OF OPERATIVE BIRTH (q24*indi)
***No cleaning 


*****************************************40. INDICATION OF OPERATIVE BIRTH - OPEN TEXT QUESTION (q24bindi/dindi/findi)*************************************
***For analysis on data collected before May 2022, this is the higher-level variable, so change any of the listed options to "Yes" if it is reported in the open text and checked as "No" 

*I. HOMOGENISE THE TEXT
*BABY 1
*Delete leading and trailing blanks
foreach v of varlist q24bindi {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q24bindi {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q24bindi {
	replace `v' = strlower(`v')
}

*BABY 2
*Delete leading and trailing blanks
foreach v of varlist q24dindi {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q24dindi {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q24dindi {
	replace `v' = strlower(`v')
}

*BABY 3: THERE ARE NO OBSERVATION FOR THE OPEN TEXT QUESTION FOR BABY 3. THEREFORE, IF THE FOLLOWING COMMANDS ARE RUN, A "TYPE MISMATCH" ERROR COMES UP. THAT IS WHY THE COMMANDS FOR THIS ONE ARE ASTERIXED 
tab q24findi, m 					

*Homogenise the text
*Delete leading and trailing blanks
*foreach v of varlist q24findi {
    *replace `v' = strtrim(`v')
*}

*Delete consecutive internal blanks
*foreach v of varlist q24findi {
   * replace `v' = stritrim(`v')
*}

*Change all to low case 
*foreach v of varlist q24findi {
	*replace `v' = strlower(`v')
*}
			
*II. CHANGE OPTIONS 1-11 TO YES IF REPORTED IN OPEN-TEXT									
***1. FETAL DEATH***
*No observations referred to fetal death
*BABY 1
tab q24bindi  if regexm(q24bindi, "fetal death"), m 
tab q24bindi  if regexm(q24bindi, "fetal") | regexm(q24bindi, "death"), m 
tab q24bindi  if regexm(q24bindi, "death"), m 
*BABY 2
tab q24dindi  if regexm(q24dindi, "fetal death"), m 
tab q24dindi  if regexm(q24dindi, "fetal") | regexm(q24dindi, "death"), m 
tab q24dindi  if regexm(q24dindi, "death"), m 

***2. HYPERTENSIVE DISORDERS***
*BABY 1
*Change q24bindi to checked if hypertensive disorders is noted in the open text question
replace q24aindi___2=1 if regexm(q24bindi, "hta") | regexm(q24bindi, "eclamp") | regexm(q24bindi, "pre eclam") | regexm(q24bindi, "preeclamp") | regexm(q24bindi, "pre-eclamp") | regexm(q24bindi, "crise Ã©clamptique") | regexm(q24bindi, "hypertensive") | regexm(q24bindi, "prÃ©Ã©clampsie") | regexm(q24bindi, "prÃ© Ã©clampsie") | regexm(q24bindi, "Ã©clamptique") | regexm(q24bindi, "hellp") & q24aindi___2==0
*BABY 2
*Change q24dindi to checked if hypertensive disorders is noted in the open text question
replace q24cindi___2=1 if regexm(q24dindi, "hta") | regexm(q24dindi, "eclamp") | regexm(q24dindi, "pre eclam") | regexm(q24dindi, "preeclamp") | regexm(q24dindi, "pre-eclamp") | regexm(q24dindi, "crise Ã©clamptique") | regexm(q24dindi, "hypertensive") | regexm(q24dindi, "prÃ©Ã©clampsie") | regexm(q24dindi, "prÃ© Ã©clampsie") | regexm(q24dindi, "Ã©clamptique") | regexm(q24dindi, "hellp") & q24cindi___2==0

***3. APH***
*BABY 1
*Change q24bindi to checked if antepartum haemorrhage is noted in the open text question
replace q24aindi___3=1 if regexm(q24bindi, "aph") | regexm(q24bindi, "antepartum haemorrhage") & q24aindi___3==0
*BABY 2
*Change q24dindi to checked if antepartum haemorrhage is noted in the open text question
replace q24aindi___3=1 if regexm(q24bindi, "aph") | regexm(q24bindi, "antepartum haemorrhage") & q24aindi___3==0

***4. MULTIPLE PREGNANCY***
*BABY 1
*Change q24bindi to checked if multiple pregnancy is noted in the open text question
replace q24aindi___4=1 if regexm(q24bindi, "multiple pregnancy") | regexm(q24bindi, "grossesse gÃ©mellaire") & q24aindi___4==0
*BABY 2
*Change q24dindi to checked if multiple pregnancy is noted in the open text question
replace q24cindi___4=1 if regexm(q24dindi, "multiple pregnancy") | regexm(q24dindi, "grossesse gÃ©mellaire") & q24cindi___4==0

***5. MALPRESENTATION***
*BABY 1
*Change q24bindi to checked if malpresentation is noted in the open text question
replace q24aindi___5=1 if regexm(q24bindi, "breech") | regexm(q24bindi, "malpresentation") | regexm(q24bindi, "malposition") | regexm(q24bindi, "prÃ©sentation") | regexm(q24bindi, "transversale") | regexm(q24bindi, "transver") | regexm(q24bindi, "presentation") & q24aindi___5==0
*BABY 2
*Change q24dindi to checked if malpresentation is noted in the open text question
replace q24cindi___5=1 if regexm(q24dindi, "breech") | regexm(q24dindi, "malpresentation") | regexm(q24dindi, "malposition") | regexm(q24dindi, "prÃ©sentation") | regexm(q24dindi, "transversale") | regexm(q24dindi, "transver") | regexm(q24dindi, "presentation") & q24cindi___5==0

***6. PROM***
*BABY 1
*Change q24bindi to checked if PROM is noted in the open text question
replace q24aindi___6=1 if regexm(q24bindi, "prom") | regexm(q24bindi, "pre rupture") | regexm(q24bindi, "premature rapture") | regexm(q24bindi, "membranes") | regexm(q24bindi, "prÃ©-rupture") | regexm(q24bindi, "prÃ© rupture") | regexm(q24bindi, "rpm") & q24aindi___6==0
*BABY 2
*Change q24dindi to checked if PROM is noted in the open text question
replace q24cindi___6=1 if regexm(q24dindi, "prom") | regexm(q24dindi, "pre rupture") | regexm(q24dindi, "premature rapture") | regexm(q24dindi, "membranes") | regexm(q24dindi, "prÃ©-rupture") | regexm(q24dindi, "prÃ© rupture") | regexm(q24dindi, "rpm") & q24cindi___6==0

***7. POST-TERM*** 
*BABY 1
*Change q24bindi to checked if post-term is noted in the open text question
replace q24aindi___7=1 if regexm(q24bindi, "post-term") | regexm(q24bindi, "post da") | regexm(q24bindi, "postterm") | regexm(q24bindi, "dÃ©passement de terme")| regexm(q24bindi, "post term") & q24aindi___7==0
*BABY 2
*Change q24dindi to checked if post-term is noted in the open text question
replace q24cindi___7=1 if regexm(q24dindi, "post-term") | regexm(q24dindi, "post da") | regexm(q24dindi, "postterm") | regexm(q24dindi, "dÃ©passement de terme")| regexm(q24dindi, "post term") & q24cindi___7==0

***8. PROLONGED LABOUR***
*BABY 1
*Change q24bindi to checked if prolonged labour is noted in the open text question
replace q24aindi___8=1 if regexm(q24bindi, "prolonged") | regexm(q24bindi, "dÃ©faut d'engagement") | regexm(q24bindi, "dilatation stagnante") | regexm(q24bindi, "dilatation stationnaire") | regexm(q24bindi, "dilatation trainante")| regexm(q24bindi, "poor progress") & q24aindi___8==0
*BABY 2
*Change q24dindi to checked if prolonged labour is noted in the open text question
replace q24cindi___8=1 if regexm(q24dindi, "prolonged") | regexm(q24dindi, "dÃ©faut d'engagement") | regexm(q24dindi, "dilatation stagnante") | regexm(q24dindi, "dilatation stationnaire") | regexm(q24dindi, "dilatation trainante")| regexm(q24dindi, "poor progress") & q24cindi___8==0

***9. OBSTRUCTED LABOUR***
*BABY 1
*Change q24bindi to checked if obstructed labour is noted in the open text question
replace q24aindi___9=1 if regexm(q24bindi, "obstructed") & q24aindi___9==0
*BABY 2
*Change q24dindi to checked if obstructed labour is noted in the open text question
replace q24cindi___9=1 if regexm(q24dindi, "obstructed") & q24cindi___9==0

***10. FETAL DISTRESS***
*BABY 1
*Change q24bindi to checked if fetal distress is noted in the open text question
replace q24aindi___10=1 if regexm(q24bindi, "fetal distress") | regexm(q24bindi, "souffrance fÅtale") | regexm(q24bindi, "anomalie du rythme cardiaque fÅtale") & q24aindi___10==0
*BABY 2
*Change q24dindi to checked if fetal distress is noted in the open text question
replace q24cindi___10=1 if regexm(q24dindi, "fetal distress") | regexm(q24dindi, "souffrance fÅtale") | regexm(q24dindi, "anomalie du rythme cardiaque fÅtale") & q24cindi___10==0

***11. DIABETES***
*BABY 1
*Change q24bindi to checked if diabetes is noted in the open text question
replace q24aindi___11=1 if regexm(q24bindi, "diabetes") & q24aindi___11==0
*BABY 2
*Change q24dindi to checked if diabetes is noted in the open text question
replace q24cindi___11=1 if regexm(q24dindi, "diabetes") & q24cindi___11==0


******************************************************************41. NUMBER OF BABIES (q25babies)*********************************************************
***In 92,820 observations there was only one set of quadruplets and no quintuplets.The command is included in the "Prepare Benin dataset" do file but I also added it here because it was not working otherwise. 
drop if q25babies==4 | q25babies==5


************************************************************42. PRESENTATION OF BABY (q26)*****************************************************************
***A. Align with number of babies

*I. Replace q25babies if the additional baby has BW, sex, Apgar score, and outcome at discharge data
replace q25babies=2 if (q25babies==1 | q25babies==.) & (q26apres==1 | q26apres==2 | q26apres==3) & q28aweight!=. & q29asex!=. & q30aapg!=. & q45astatus!=.
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & (q26bpres==1 | q26bpres==2 | q26bpres==3) & q28bweight!=. & q29bsex!=. & q30bapg!=. & q45bstatus!=.

*II. If the inconsistencies do not fulfil the criteria, change q26 to missing
replace q26apres=. if (q25babies==1 | q25babies==.) & (q26apres==1 | q26apres==2 | q26apres==3) & q28aweight==. & q29asex==. & q30aapg==. & q45astatus==.
replace q26bpres=. if (q25babies==1 | q25babies==2 | q25babies==.) & (q26bpres==1 | q26bpres==2 | q26bpres==3) & q28bweight==. & q29bsex==. & q30bapg==. & q45bstatus==.

***B. Cross-check with indication for operative birth for malpresentation
*If it was an operative birth we cannot change the q26pres variables, so this issue will be solved by creating a Y/N variable (Level 2 do file)



********************************************************************43. BABY'S OUTCOME*********************************************************************
***A. Align with number of babies

*I. Replace q25babies if the additional baby has data for weight, sex, Apgar, and outcome at discharge
replace q25babies=2 if (q25babies==1 | q25babies==.) & (q27aout==1 | q27aout==2 | q27aout==3) & q28aweight!=.  & q29asex!=. & q30aapg!=. & q45astatus!=. 
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & (q27bout==1 | q27bout==2 | q27bout==3) & q28bweight!=. & q29bsex!=. & q30bapg!=. & q45bstatus!=. 

*II. If the inconsistencies do not fulfil the criteria, change q27 to missing
replace q27aout=. if (q25babies==1 | q25babies==.) & (q27aout==1 | q27aout==2 | q27aout==3) & q28aweight==.  & q29asex==. & q30aapg==. & q45astatus==. & q44astatus==.
replace q27bout=. if  (q25babies==1 | q25babies==2 | q25babies==.) & (q27bout==1 | q27bout==2 | q27bout==3) & q28bweight==. & q29bsex==. & q30bapg==. & q45bstatus==. & q44bstatus==.

***B. Check inconsistencies with other outcome variables

*I. If dead at birth, alive at 1H and died within 24H (option 3): change status at 1H to dead
replace q44status=2 if q44status==1 & q45status7==3 & (q27out==2 | q27out==3)
replace q44astatus=2 if q44astatus==1 & q45astatus==3 & (q27aout==2 | q27aout==3)
replace q44bstatus=2 if q44bstatus==1 & q45bstatus==3 & (q27bout==2 | q27bout==3)

*II. If alive at 1H and options 1|2|4|5 at discharge check: 
*Apgar score [q30]: if <5 - Resucitation [q32]: if No - NICU admission [q33]: if No, it should remain as stillbirth and q44 and q45 should be changed to 2 and 3 respectively
replace q45status7=3 if q44status==1 & (q45status7==1 | q45status7==2 | q45status7==4 | q45status7==5) & q30apg<5 & q32resc==0 & q33nicu==0 & (q27out==2 | q27out==3)
replace q44status=2 if q44status==1 & q45status7==3 & q30apg<5 & q32resc==0 & q33nicu==0 & (q27out==2 | q27out==3)
replace q45astatus=3 if q44astatus==1 & q30aapg<5 & q32aresc==0 & q33nicu2==0 & (q27aout==2 | q27aout==3) & (q45astatus==1 | q45astatus==2 | q45astatus==4 | q45astatus==5) 
replace q44astatus=2 if q44astatus==1 & q30aapg<5 & q32aresc==0 & q33nicu2==0 & (q27aout==2 | q27aout==3) & q45astatus==3 
replace q45bstatus=3 if q44bstatus==1 & q30bapg<5 & q32bresc==0 & q33nicu3==0 & (q27bout==2 | q27bout==3) & (q45bstatus==1 | q45bstatus==2 | q45bstatus==4 | q45bstatus==5)
replace q44bstatus=2 if q44bstatus==1 & q30bapg<5 & q32bresc==0 & q33nicu3==0 & (q27bout==2 | q27bout==3) & q45bstatus==3 

*III. If no, then change q27 to alive: 
replace q27out=1 if q44status==1 & (q30apg>5 | q32resc!=0 | q33nicu!=0) & (q27out==2 | q27out==3) & (q45status7==1 | q45status7==2 | q45status7==4 | q45status7==5) 
replace q27aout=1 if q44astatus==1 & (q30aapg>5 | q32aresc!=0 | q33nicu2!=0) & (q27aout==2 | q27aout==3) & (q45astatus==1 | q45astatus==2 | q45astatus==4 | q45astatus==5)
replace q27bout=1 if q44bstatus==1 & (q30bapg>5 | q32bresc!=0 | q33nicu3!=0) & (q27bout==2 | q27bout==3) & (q45bstatus==1 | q45bstatus==2 | q45bstatus==4 | q45bstatus==5)

***C. Check q27 if q44 alive and q45 alive 

*If q27 is missing q44 alive and q45 alive change to alive
replace q27out=1 if q44status==1 & q45status7==1 & q27out==. 
replace q27aout=1 if q44astatus==1 & q45astatus==1 & q27aout==.
replace q27bout=1 if q44bstatus==1 & q45bstatus==1 & q27bout==. 


***********************************************************************44. BABY SEX (q29)******************************************************************
***A. Align with number of babies 

*I. Replace q25babies if the additional baby has data for weight, outcome at birth, Apgar, and outcome at discharge
replace q25babies=2 if (q25babies==1 | q25babies==.) & (q29asex==1 | q29asex==2) & q28aweight!=.  & q27aout!=. & q30aapg!=. & q45astatus!=. 
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & (q29bsex==1 | q29bsex==2) & q28bweight!=. & q27bout!=. & q30bapg!=. & q45bstatus!=. 

*II. If the inconsistencies do not fulfil the criteria, change q27 to missing
replace q29asex=. if (q25babies==1 | q25babies==.) & (q29asex==1 | q29asex==2) & q28aweight==.  & q27aout==. & q30aapg==. & q45astatus==. 
replace q29bsex=. if  (q25babies==1 | q25babies==2 | q25babies==.) & (q29bsex==1 | q29bsex==2) & q28bweight==. & q27bout==. & q30bapg==. & q45bstatus==. 



**************************************************************45. APGAR SCORE AT 5 MINUTES (q30)***********************************************************
***A. Observations should be integers between 0 and 10

*I. Round up decimals to the nearest integer 
replace q30apg= round(q30apg)
replace q30aapg= round(q30aapg)
replace q30bapg= round(q30bapg)

*II. Make missing if out of range (>10)
replace q30apg=. if q30apg>10
replace q30aapg=. if q30aapg>10
replace q30bapg=. if q30bapg>10

***B. Align with number of babies 

*I. Replace q25babies if the additional baby has data for weight, outcome at birth, Apgar, and outcome at discharge
replace q25babies=2 if (q25babies==1 | q25babies==.) & q29asex!=. & q28aweight!=.  & q27aout!=. & q30aapg!=. & q45astatus!=. 
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex!=. & q28bweight!=. & q27bout!=. & q30bapg!=. & q45bstatus!=. 

*II. If the inconsistencies do not fulfil the criteria, change q30 to missing
replace q30aapg=. if (q25babies==1 | q25babies==.) & q29asex==. & q28aweight==.  & q27aout==. & q30aapg!=. & q45astatus==. 
replace q30bapg=. if  (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex==. & q28bweight==. & q27bout==. & q30bap!=. & q45bstatus==. 


******************************************************************46. LACTATE FOR SUBSAMPLE (q31)**********************************************************
***A. This variable is a "text" question but numbers should be entered, so we must run a few commands to destring it

*I. HOMOGENISE THE TEXT
*BABY 1
*Delete leading and trailing blanks
foreach v of varlist q31lac {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q31lac {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q31lac {
	replace `v' = strlower(`v')
}

*BABY 2
*Delete leading and trailing blanks
foreach v of varlist q31alac {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q31alac {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q31alac {
	replace `v' = strlower(`v')
}

*BABY 3
*Delete leading and trailing blanks
foreach v of varlist q31blac {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q31blac {
   replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q31blac {
	replace `v' = strlower(`v')
}

*II. MAKE CHANGES TO DESTRING VARIABLE   
**BABY 1
*br q31lac 
*Change "none" to "."
tab q31lac  if regexm(q31lac, "n"), m 
replace q31lac="." if regexm(q31lac, "n")
*Change "99" to ""
tab q31lac  if regexm(q31lac, "99"), m 
replace q31lac="." if regexm(q31lac, "99")
*Remaining changes
tab q31lac  if regexm(q31lac, "ras") | regexm(q31lac, "oui") | regexm(q31lac, "hb"), m 
replace q31lac="." if regexm(q31lac, "ras") | regexm(q31lac, "oui") | regexm(q31lac, "hb")
**BABY 2
*br q31alac 
tab q31alac  if regexm(q31alac, "n"), m 
replace q31alac="." if regexm(q31alac, "n")
*Change "99" to ""
tab q31alac  if regexm(q31alac, "99"), m 
replace q31alac="." if regexm(q31alac, "99")
**BABY 3
*br q31blac 
*Change "none" to "."
tab q31blac  if regexm(q31blac, "n"), m 
replace q31blac="." if regexm(q31blac, "n")
*Change "99" to ""
tab q31blac  if regexm(q31blac, "99"), m 
replace q31blac="." if regexm(q31blac, "99")

*III. Destring variable
*BABY 1
destring q31lac, replace ignore ("mol, omol, mols, m, l, o, (, mo, oo")
*BABY 2
destring q31alac, replace ignore ("mol, o")
*BABY 3
destring q31blac, replace ignore ("mol")

*IV. When the variable is destringed, numbers are turned into three figure integers, so divide values by 10
*BABY 1
replace q31lac=q31lac/10 if q31lac>50
replace q31lac=q31lac/100 if q31lac>100
*BABY 2
replace q31alac=q31alac/10 if q31alac>50
replace q31alac=q31alac/100 if q31alac>100
*BABY 3
replace q31blac=q31blac/10 if q31blac>50
replace q31blac=q31blac/100 if q31blac>100

***B. Align with number of babies 

*I. Replace q25babies if the additional baby has data for weight, outcome at birth, Apgar, and outcome at discharge
replace q25babies=2 if (q25babies==1 | q25babies==.) & q29asex!=. & q28aweight!=.  & q31alac!=. & q30aapg!=. & q45astatus!=. 
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex!=. & q28bweight!=. & q31blac!=. & q30bapg!=. & q45bstatus!=. 

*II. If the inconsistencies do not fulfil the criteria, change q30 to missing
replace q31alac=. if (q25babies==1 | q25babies==.) & q29asex==. & q28aweight==.  & q30aapg==. & q30aapg!=. & q45astatus==. 
replace q31blac=. if  (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex==. & q28bweight==. & q30bapg==. & q31blac!=. & q45bstatus==. 


*******************************************************************47. RESUCITATION (q32)******************************************************************
***A. Check alignment with q25babies 

*I. Replace q25babies if the additional baby has data for weight, outcome at birth, Apgar, and outcome at discharge
replace q25babies=2 if (q25babies==1 | q25babies==.) & q29asex!=. & q28aweight!=.  & q32aresc!=. & q30aapg!=. & q45astatus!=. 
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex!=. & q28bweight!=. & q32bresc!=. & q30bapg!=. & q45bstatus!=. 

*II. If the inconsistencies do not fulfil the criteria, change q30 to missing
replace q32aresc=. if (q25babies==1 | q25babies==.) & q29asex==. & q28aweight==.  & q30aapg==. & q32aresc!=. & q45astatus==. 
replace q32bresc=. if  (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex==. & q28bweight==. & q30bapg==. & q32bresc!=. & q45bstatus==. 


*********************************************************************48. WHAT WAS DONE (q33)***************************************************************
***Align if there are inconsistencies with skip logic

*Change q32 to YES if it is "No" or missing and q33 is reported
*BABY 1
replace q32resc=1 if (q32resc==0 | q32resc==.) & q33what___1==1
replace q32resc=1 if (q32resc==0 | q32resc==.) & q33what___2==1
replace q32resc=1 if (q32resc==0 | q32resc==.) & q33what___3==1
replace q32resc=1 if (q32resc==0 | q32resc==.) & q33what___4==1
replace q32resc=1 if (q32resc==0 | q32resc==.) & q33what___5==1
replace q32resc=1 if (q32resc==0 | q32resc==.) & q33what___6==1
*BABY 2
replace q32aresc=1 if (q32aresc==0 | q32aresc==.) & q33awhat___1==1
replace q32aresc=1 if (q32aresc==0 | q32aresc==.) & q33awhat___2==1
replace q32aresc=1 if (q32aresc==0 | q32aresc==.) & q33awhat___3==1
replace q32aresc=1 if (q32aresc==0 | q32aresc==.) & q33awhat___4==1
replace q32aresc=1 if (q32aresc==0 | q32aresc==.) & q33awhat___5==1
replace q32aresc=1 if (q32aresc==0 | q32aresc==.) & q33awhat___6==1
*BABY 3
replace q32bresc=1 if (q32bresc==0 | q32bresc==.) & q33bwhat___1==1
replace q32bresc=1 if (q32bresc==0 | q32bresc==.) & q33bwhat___2==1
replace q32bresc=1 if (q32bresc==0 | q32bresc==.) & q33bwhat___3==1
replace q32bresc=1 if (q32bresc==0 | q32bresc==.) & q33bwhat___4==1
replace q32bresc=1 if (q32bresc==0 | q32bresc==.) & q33bwhat___5==1
replace q32bresc=1 if (q32bresc==0 | q32bresc==.) & q33bwhat___6==1


********************************************************************************
***************************49. HIV TEST BABIES (q11b)*************************** 
******************************VARIABLE NOT FOUND********************************
********************************************************************************

										
*****************************************************************50. ART FOR BABY INITIATED (q11cart)******************************************************
***A. Align with skip logic

*Change q11hiv to yes if ART was initiated
replace q11hiv=1 if (q11hiv==2 | q11hiv==3 | q11hiv==.) & q11cart==1
replace q11hiv=1 if (q11hiv==2 | q11hiv==3 | q11hiv==.) & q11cart2==1
replace q11hiv=1 if (q11hiv==2 | q11hiv==3 | q11hiv==.) & q11cart3==1

***B. Align with number of babies

*I. Replace q25babies if the additional baby has data for weight, sex, Apgar, and outcome at discharge
replace q25babies=2 if (q25babies==1 | q25babies==.) & q29asex!=. & q28aweight!=.  & q11cart2!=. & q30aapg!=. & q45astatus!=. 
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex!=. & q28bweight!=. & q11cart3!=. & q30bapg!=. & q45bstatus!=. 

*II. If the inconsistencies do not fulfil the criteria, change q11cart to missing
replace q11cart2=. if (q25babies==1 | q25babies==.) & q29asex==. & q28aweight==.  & q30aapg==. & q11cart2!=. & q45astatus==. 
replace q11cart3=. if  (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex==. & q28bweight==. & q30bapg==. & q11cart3!=. & q45bstatus==. 

***C. Check missing and not documented
*See data collection overview

***************************************************************51. ADMISSION TO NICU (q33nicu)*************************************************************
***A. Align with number of babies 

*I. Replace q25babies if the additional baby has data for weight, sex, Apgar, and outcome at discharge
replace q25babies=2 if (q25babies==1 | q25babies==.) & q29asex!=. & q28aweight!=. & q33nicu2!=. & q30aapg!=. & q45astatus!=. 
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex!=. & q28bweight!=. & q33nicu3!=. & q30bapg!=. & q45bstatus!=. 

*II. If the inconsistencies do not fulfil the criteria, change q33 to missing
replace q33nicu2=. if (q25babies==1 | q25babies==.) & q29asex==. & q28aweight==.  & q30aapg==. & q33nicu2!=. & (q45astatus==. | q45astatus==1) 
replace q33nicu3=. if  (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex==. & q28bweight==. & q30bapg==. & q33nicu3!=. & q45bstatus==. 


*52. AMTSL (q35amtsl)
***No cleaning 

**********************53. INITIATION OF BREASTFEEDING (q36)*********************
***A. Align with q25babies

*I. Replace q25babies if the additional baby has data for weight, sex, Apgar, and outcome at discharge
replace q25babies=2 if (q25babies==1 | q25babies==.) & q29asex!=. & q28aweight!=. & q36abreast!=. & q30aapg!=. & q45astatus!=. 
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex!=. & q28bweight!=. & q36bbreast!=. & q30bapg!=. & q45bstatus!=. 

*II. If the inconsistencies do not fulfil the criteria, change q33 to missing
replace q36abreast=. if (q25babies==1 | q25babies==.) & q29asex==. & q28aweight==.  & q30aapg==. & q36abreast!=. & (q45astatus==. | q45astatus==1) 
replace q36bbreast=. if  (q25babies==1 | q25babies==2 | q25babies==.) & q29bsex==. & q28bweight==. & q30bapg==. & q36bbreast!=. & q45bstatus==. 

***B. Check alignment with outcomes: LEVEL II CLEANING

***C. Check missing and unknown: See data collection overview

*54. BLOOD PRESSURE MEASUREMENT (q37bp)
***No cleaning


*55. COMPANION PRESENT DURING LABOUR (q39comp1)
***No cleaning


*56. COMPANION PRESENT DURING BIRTH (q39comp2)
***No cleaning


*57. HIV TEST OF MOTHER DONE (q40hivm)
***No cleaning 


										********************************************************************************
										****************58. MATERNAL PERINATAL COMPLICATIONS (q41*comp)*****************
										********************************************************************************
													
*A. PRETERM LABOUR
*B. CHORIOAMNIONITIS
*C. PUERPERAL SEPSIS
*D. OTHER INFECTIONS (NON-PUERPERAL)
*E. HYPERTENSIVE DISORDERS
*F. ANTEPARTUM HEMORRHAGE
*G. POSTPARTUM HEMORRHAGE
*H. RUPTURED UTERUS
*I. FETAL DISTRESS
*J. FETAL RETARDATION/SMALL FOR GESTATIONAL AGE
*K. GESTATIONAL DIABETES
***NO CLEANING

**************************************L. OTHER MATERNAL COMPLICATIONS (PERINATAL) - OPEN TEXT QUESTION (q41lcomp)******************************************
***Data collected in this question overlaps with the other variables, make sure they align 

*For analysis on data collected before May 2022, the open text question is the higher-level variable, so change any of the listed variables to "Yes" if it is reported in the open text and checked as "No" in the other options
*I. HOMOGENISE THE TEXT
*Delete leading and trailing blanks
foreach v of varlist q41lcomp {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q41lcomp {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q41lcomp {
	replace `v' = strlower(`v')
}

*II. Change from NO to YES for already collected information 

	*PREVIOUS CS
replace q7ces=1 if (q7ces==0 | q7ces==.) & (regexm(q41lcomp, "scar") | regexm(q41lcomp, "cicatriciel") | regexm(q41lcomp, "caesarean"))	

	*RUPTURED UTERUS
replace q41hcomp=1 if regexm(q41lcom, "uterine rupture") | regexm(q41lcom, "ruptured") 

	*PPH
replace q41gcomp=1 if q41gcomp==0 & regexm(q41lcom, "pph") | regexm(q41lcom, "haemorrhage")

	*APH
replace q41fcomp=1 if regexm(q41lcom, "aph") & q41fcomp==0

**The following variables were added to the questionnaire when the open-text question was removed so there is no need for cleaning

									********************************************************************************
									*****************************59. PERINATAL COMPLICATIONS************************
									********************************************************************************
*A. EPISIOTOMY
*B. REPAIR OF PERINATAL TEAR
*C. MANUAL REMOVAL OF PLACENTA
*D. PROPHYLACTIC ANTIBIOTICS
*E. CURATIVE ANTIBIOTICS
*F. TREATMENT WITH UTEROTONICS
*G. ANTI-CONVULSANTS
*H. ANTI-HYPERTENSIVE TREATMENT
*I. BLOOD TRANSFUSION
*J. LAPAROTOMY FOR RUPTURED UTERUS
*K. HYSTERECTOMY 
***NO CLEANING

*********************************************************L. OTHER PERINATAL INTERVENTIONS (q42lperint)*****************************************************
***Data collected in this question overlaps with the other variables, make sure they align 

*For analysis on data collected before May 2022, the open text question is the higher-level variable, so change any of the listed variables to "Yes" if it is reported in the open text and checked as "No" in the other options
*I. HOMOGENISE TEXT
*Delete leading and trailing blanks
foreach v of varlist q42lperint {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q42lperint {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q42lperint {
	replace `v' = strlower(`v')
}

*II. Change from NO to YES for already collected information 
	*A. Episiotomy
replace q42aperint=1 if regexm(q42lperint, "episiotomy") & (q42aperint==0 | q42aperint==.)

	*B. REPAIR OF PERINATAL TEAR
replace q42bperint=1 if regexm(q42lperint, "cervical tear repairing") | regexm(q42lperint, "mother got cervical tear which was repaired in the theatre under g/a") & (q42bperint==0 | q42bperint==.)

	*C. Manual removal of placenta: no observations 

	*D. Prophylactic antibiotics: no observations 

	*E. Curative antibiotics: no observations 

	*F. Treatment with uterotonics
replace q42fperint=1 if regexm(q42lperint, "uterotonics") | regexm(q42lperint, "misoprostol") | regexm(q42lperint, "misoprosol") & (q42fperint==0 | q42fperint==.)

	*G. Anti-convulsants
replace q42gperint=1 if regexm(q42lperint, "magnesium") | regexm(q42lperint, "seizure") | regexm(q42lperint, "epilepsy") & (q42gperint==0 | q42gperint==.)

	*H. Anti-hypertensive treatment
replace q42hperint=1 if regexm(q42lperint, "hypertensive") | regexm(q42lperint, "hypertension") | regexm(q42lperint, "antihyperten") & (q42hperint==0 | q42hperint==.)

	*I. Blood transfusion
replace q42iperint=1 if regexm(q42lperint, "transfusion") | regexm(q42lperint, "anaemia") & (q42iperint==0 | q42iperint==.)

	*J. Laparotomy for ruptured uterus
replace q42jperint=1 if regexm(q42lperint, "uterine rupture repair") & (q42jperint==0 | q42jperint==.)

	*K. Hysterectomy
replace q42kperint=1 if regexm(q42lperint, "hysterectomy") | regexm(q42lperint, "subtotal") & (q42kperint==0 | q42kperint==.)


****************************************************************60. STATUS OF BABY AT 1H (q44)*************************************************************
***A. Align with q25babies

*I. Replace q25babies if the additional baby has data for weight, sex and Apgar and status at discharge
replace q25babies=2 if (q25babies==1 | q25babies==.) & (q44astatus==1 | q44astatus==2) & q28aweight!=. & q29asex!=. & q30aapg!=. & q45astatus!=.
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & (q44bstatus==1 | q44bstatus==2) & q28bweight!=. & q29bsex!=. & q30bapg!=. & q45bstatus!=.

*II. If the inconsistencies do not fulfil the criteria, change q24 to missing
replace q44astatus=. if (q25babies==1 | q25babies==.) & (q44astatus==1 | q44astatus==2) & q28aweight==. & q29asex==. & q30aapg==. & q45astatus==.
replace q44bstatus=. if (q25babies==1 | q25babies==2 | q25babies==.) & (q44bstatus==1 | q44bstatus==2) & q28bweight==. & q29bsex==. & q30bapg==. & q45bstatus==.

***B. Align with other outcome variables 

*This variable was already aligned with q27 
**If q44=2 and: 
	*I. alive at birth and 1|2|4 at discharge: change q44 to alive
replace q44status=1 if q44status==2 & q27out==1 & (q45status7==1 | q45status7==2 | q45status7==4)
replace q44astatus=1 if q44astatus==2 & q27aout==1 & (q45astatus==1 | q45astatus==2 | q45astatus==4)
replace q44bstatus=1 if q44bstatus==2 & q27bout==1 & (q45bstatus==1 | q45bstatus==2 | q45bstatus==4)

	*II. alive at birth and 5 or missing at discharge: check against weight, sex, Apgar score and breastfeeding, if the observation fulfils the criteria then change q45 to 3
*BABY 1
*br q28weight q29sex q30apg q36breast q27out q44status q45status7 if q44status==2 & q27out==1 & (q45status7==5 | q45status7==.) 
replace q45status7=3 if q44status==2 & q27out==1 & q28weight!=. & q29sex!=. & q30apg!=. & q36breast!=. & (q45status7==5 | q45status7==.)

*BABY 2
*br q28aweight q29asex q30aapg q36abreast q27aout q44astatus q45astatus if q44astatus==2 & q27aout==1 & (q45astatus==5 | q45astatus==.)
replace q45astatus=3 if q44astatus==2 & q27aout==1 & q28aweight!=. & q29asex!=. & q30aapg!=. & q36abreast!=. & (q45astatus==5 | q45astatus==.)

*BABY 3 
*br q28bweight q29bsex q30bapg q36bbreast q27bout q44bstatus q45bstatus if q44bstatus==2 & q27bout==1 & (q45bstatus==5 | q45bstatus==.)
replace q45bstatus=3 if q44bstatus==2 & q27bout==1 & q28bweight!=. & q29bsex!=. & q30bapg!=. & q36bbreast!=. & (q45bstatus==5 | q45bstatus==.)

	*III. dead at birth and q45=1|2|4|5|.: change q45 to dead within 24h (option 3)
replace q45status7=3 if q44status==2 & (q27out==2 | q27out==3) & (q45status7==1 | q45status7==2 | q45status7==4 | q45status7==5 | q45status7==.)
replace q45astatus=3 if q44astatus==2 & (q27aout==2 | q27aout==3) & (q45astatus==1 | q45astatus==2 | q45astatus==4 | q45astatus==5 | q45astatus==.)
replace q45bstatus=3 if q44bstatus==2 & (q27bout==2 | q27bout==3) & (q45bstatus==1 | q45bstatus==2 | q45bstatus==4 | q45bstatus==5 | q45bstatus==.)

**If q44=. and:
	*I. dead at birth and q45=3: change q44 to 2
replace q44status=2 if q44status==. & (q27out==2 | q27out==3) & q45status7==3
replace q44astatus=2 if q44astatus==. & (q27aout==2 | q27aout==3) & q45astatus==3
replace q44bstatus=2 if q44bstatus==. & (q27bout==2 | q27bout==3) & q45bstatus==3
	
	*II. dead at birth and q45=1|2|4: check against weight, sex, Apgar score and breastfeeding
*BABY 1 
*br q28weight q29sex q30apg q36breast q27out q44status q45status7 if q44status==. & (q27out==2 | q27out==3) & (q45status7==1 | q45status7==2 | q45status7==4)
tab q27out if q44status==. & (q27out==2 | q27out==3) & (q45status7==1 | q45status7==2 | q45status7==4)
*NO OBSERVATIONS 
*BABY 2
*br q28aweight q29asex q30aapg q36abreast q27aout q44astatus q45astatus if q44astatus==. & (q27aout==2 | q27aout==3) & (q45astatus==1 | q45astatus==2 | q45astatus==4)
*NO OBSERVATIONS 
*BABY 3
*br q28bweight q29bsex q30bapg q36bbreast q27bout q44bstatus q45bstatus if q44bstatus==. & (q27bout==2 | q27bout==3) & (q45bstatus==1 | q45bstatus==2 | q45bstatus==4)
*NO OBSERVATIONS 

	*III. alive at birth and q45=1|2|4: change q44 to alive
replace q44status=1 if q44status==. & q27out==1 & (q45status7==1 | q45status7==2 | q45status7==4)
replace q44astatus=1 if q44astatus==. & q27aout==1 & (q45astatus==1 | q45astatus==2 | q45astatus==4)
replace q44bstatus=1 if q44bstatus==. & q27bout==1 & (q45bstatus==1 | q45bstatus==2 | q45bstatus==4)

	*IV. alive at birth and q45=3: check weight, sex, Apgar score and breastfeeding

*BABY 1 
*br q28weight q29sex q30apg q36breast q27out q44status q45status7 if q44status==. & q27out==1 & q45status7==3
*NO OBSERVATIONS

*BABY 2
*br q28aweight q29asex q30aapg q36abreast q27aout q44astatus q45astatus if q44astatus==. & q27aout==1 & q45astatus==3
*NO OBSERVATIONS

*BABY 3
*br q28bweight q29bsex q30bapg q36bbreast q27bout q44bstatus q45bstatus if q44bstatus==. & q27bout==1 & q45bstatus==3
*NO OBSERVATIONS

	*V. alive or dead at birth and q45=5|.: do not change
	

***********************************************************61. STATUS AT DISCHARGE/REFERRAL/7DAYS (q45)****************************************************
***A. Align with q25babies

*I. Replace q25babies if the additional baby has data for weight, sex and Apgar and breastfeeding
replace q25babies=2 if (q25babies==1 | q25babies==.) & q36abreast!=. & q28aweight!=. & q29asex!=. & q30aapg!=. & q45astatus!=.
replace q25babies=3 if (q25babies==1 | q25babies==2 | q25babies==.) & q36bbreast!=. & q28bweight!=. & q29bsex!=. & q30bapg!=. & q45bstatus!=.

*II. If the inconsistencies do not fulfil the criteria, change q45 to missing
replace q45astatus=. if (q25babies==1 | q25babies==.) & q36abreast==. & q28aweight==. & q29asex==. & q30aapg==. & q45astatus!=.
replace q45bstatus=. if (q25babies==1 | q25babies==2 | q25babies==.) & q36bbreast==. & q28bweight==. & q29bsex==. & q30bapg==. & q45bstatus!=.

***B. Align with other outcome variables

*If q27 or q44 are missing and the two other outcome variables are reported the value should be changed as follows: 
*I. q27 to alive if q44 and q45 are reported as alive
replace q27out=1 if q27out==. & q44status==1 & (q45status7==1 | q45status7==2 | q45status7==4)
replace q27aout=1 if q27aout==. & q44astatus==1 & (q45astatus==1 | q45astatus==2 | q45astatus==4)
replace q27bout=1 if q27bout==. & q44bstatus==1 & (q45bstatus==1 | q45bstatus==2 | q45bstatus==4)

*II. q44 to alive if q27 and q45 are reported as alive
replace q44status=1 if q27out==1 & q44status==. & (q45status7==1 | q45status7==2 | q45status7==4)
replace q44astatus=1 if q27aout==1 & q44astatus==. & (q45astatus==1 | q45astatus==2 | q45astatus==4)
replace q44bstatus=1 if q27bout==1 & q44bstatus==. & (q45bstatus==1 | q45bstatus==2 | q45bstatus==4)

*III. q44 to dead if q27 and q45 are reported as dead 
replace q44status=2 if (q27out==2 | q27out==3) & q44status==. & q45status7==3
replace q44astatus=2 if (q27aout==2 | q27aout==3) & q44astatus==. & q45astatus==3
replace q44bstatus=2 if (q27bout==2 | q27bout==3) & q44bstatus==. & q45bstatus==3

*IV. q45 to dead within 24H if q27 or q44 are reported as dead
replace q45status7=3 if (q27out==2 | q27out==3) | q44status==2 & q27out!=. & q44status!=. 

***********************************************************62. BABY MORBIDITY (q46)****************************************************
*Due to differences between countries in variable names this variable is cleaned in a separate do file

***********************************************************63. BABY INTERVENTIONS (q47)****************************************************
*No cleaning


***************************64. DATE OF BABY DISCHARGE/REFERRAL/DEATH KNOWN? (dodknown)************************
*No cleaning

*****************************65. STATUS OF MOTHER (q49)*************************
*No cleaning

**********66. DATE OF MOTHER DISCHARGE/REFERRAL/DEATH KNOWN? (dodknown)*********
*No cleaning


********************************************************************************
****************************Check time variables********************************
********************************************************************************
*67. DATE OF ADMISSION (q1date)
*68. START OF LABOUR (q14start)
*69. DATE OF 1ST DEXAMETHASONE INJECTION (q17bdextim)
*70. DIAGNOSIS OF HEARTBEAT ABNORMALITY DURING FIRST STAGE (q19awhen)
*71. DATE OF DECISION 1ST STAGE (q10etimedec)
*72. START OF SECOND STAGE (q20asec)
*73. DIAGNOSIS OF FETAL ABNORMALITY 2ND STAGE (q22awhen)
*74. DATE OF DECISION 2ND STAGE (q22etimedec)
*75. DATE OF BIRTH (q23)
*76. DATE OF BABY DISCHARGE/REFERRAL/DEATH (q48)
*77. DATE OF MOTHER DISCHARGE/REFERRAL/DEATH (q50mdod)
*No cleaning



********************************************************************************
*************************Create time variables**********************************
********************************************************************************
**The automatic time variables did not calculate - drop and recalculate below
drop dur_stage1 dur_stage2 decbir_tim dur_ppdod


****************************78. DURATION OF FIRST STAGE*************************
gen dur_stage1 = hours(q20asec-q14start)
replace dur_stage1 = ceil(dur_stage1) // round up to the nearest hour
replace dur_stage1 = . if dur_stage1 < 0 // remove the negative numbers
sum dur_stage1, d
label var dur_stage1 "Duration of first stage of labor - hrs"


***************************79. DURATION OF SECOND STAGE*************************
gen dur_stage2 = hours(q23birth-q20asec)
replace dur_stage2 = ceil(dur_stage2) // round up to the nearest hour
replace dur_stage2 = . if dur_stage2 < 0 // remove the negative numbers
sum dur_stage2, d
label var dur_stage2 "Duration of 2nd stage of labor - hrs"


******************************80. DURATION OF LABOUR****************************
gen lol = hours(q23birth - q14start)
replace lol = floor(lol) // to round down
****Review how many dates have negative #'s. This means the birth time was earlier than the start of labor
replace lol = . if lol < 0 // remove the negative numbers
sum lol, d
label var lol "Duration of labor"


************************81. DECISION TO BIRTH - FIRST STAGE*********************
gen decbir_tim = minutes(q23birth- q10etimedec)
replace decbir_tim = ceil(decbir_tim) // Round up to the nearest minute
replace decbir_tim = . if decbir_tim < 0 // Remove the negative numbers
label var decbir_tim "Duration of the 1st stage abnormality detected to birth (in minutes)"


***********************82. DECISION TO BIRTH - SECOND STAGE*********************
gen decbir_tim2 = minutes(q23birth- q22etimedec)
replace decbir_tim2 = ceil(decbir_tim2) // Round up to the nearest minute
replace decbir_tim2 = . if decbir_tim2 < 0 // Remove the negative numbers
label var decbir_tim2 "Duration of the 2nd stage abnormality detected to birth (in minutes)"


*************************83. TIME FROM ADMISSION TO BIRTH***********************
*We need to have three different variables to keep the data after reshaping
*BABY 1
gen adm_birth1 = hours(q23birth - q1date)
*To round down
replace adm_birth1 = floor(adm_birth) 
*Remove the negative numbers
replace adm_birth1 = . if adm_birth < 0 
label var adm_birth1 "Adm-birth time (in hours)"
tab adm_birth1, m 

*BABY 2
gen adm_birth2 = hours(q23abirth - q1date)
*To round down
replace adm_birth2 = floor(adm_birth2) 
*Remove the negative numbers
replace adm_birth2 = . if adm_birth2 < 0 
label var adm_birth2 "Adm-birth time (in hours) - Baby 2"
tab adm_birth2, m 
tab adm_birth2 if q25babies==2 | q25babies==3, m 


*BABY 3
gen adm_birth3 = hours(q23bbirth - q1date)
*To round down
replace adm_birth3 = floor(adm_birth3) 
*Remove the negative numbers
replace adm_birth3 = . if adm_birth3 < 0 
label var adm_birth3 "Adm-birth time (in hours) - Baby 3"
tab adm_birth3, m 
tab adm_birth3 if q25babies==3, m 

********************************84. LENGTH OF STAY******************************
gen los = hours(q50mdod-q1date)
replace los = ceil(los)
replace los = . if los < 0 // remove the negative numbers
label var los "Length of stay in hours"
		


