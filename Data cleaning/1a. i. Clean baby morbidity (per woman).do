*Author: Rosario Alsina
*Purpose: Cleaning baby morbidity variables
*Date created: May 2 2023	
*Last updated: May 2 2023
*Last editor: Rosario Alsina		
		
		
		
		
		
		
							************************************************************************************
							******************************62. BABY MORBIDITY (q46)******************************
							************************************************************************************
**BABY 1**										
*A. ASPHYXIA
tab q46amorb, m
bysort count: tab q46amorb, m 

*B. SEIZURES
tab q46bmorb, m
bysort count: tab q46bmorb, m 

*C. PRETERM
tab q46cmorb, m 
bysort count: tab q46cmorb, m 

*D. NEONATAL INFECTION
tab q46dmorb, m 
bysort count: tab q46dmorb, m 

*E. MALFORMATIONS
*There is a discrepancy in the naming of this variable between countries
							*BENIN AND UGANDA
tab q46emorb_mal, m 
tab q46emorb_mal if count==1 | count==4, m 

							*MALAWI AND TANZANIA
tab q46emorb, m 
tab q46emorb if count==2 | count==3, m 
*This variable does not have a value label, so I created it
lab de q46emorb_ 1 "Yes" 0 "No"
lab val q46emorb q46emorb_ 

*Create a variable to include all babies with a malformation
gen malformation_1=.
replace malformation_1=1 if q46emorb==1 | q46emorb_mal==1
replace malformation_1=0 if q46emorb==0 | q46emorb_mal==0
lab var malformation_1 "Malformations - Baby 1"
lab de malf1_ 1 "Yes" 0 "No"
lab val malformation_1 malf1_
tab malformation_1, m 
bysort count: tab malformation_1, m 


**BABY 2**										
*H. ASPHYXIA
tab q46hmorb, m
bysort count: tab q46hmorb, m 

*I. SEIZURES
tab q46imorb, m
bysort count: tab q46imorb, m 

*J. PRETERM
tab q46jmorb, m 
bysort count: tab q46jmorb, m 

*K. NEONATAL INFECTION
tab q46kmorb, m 
bysort count: tab q46kmorb, m 

*L. MALFORMATIONS
*There is a discrepancy in the naming of this variable between countries
							*BENIN AND UGANDA
tab q46lmorb_mal, m 
tab q46lmorb_mal if count==1 | count==4, m 

							*MALAWI AND TANZANIA
tab q46lmorb, m 
tab q46lmorb if count==2 | count==3, m 
*This variable does not have a value label, so I created it
lab de q46lmorb_ 1 "Yes" 0 "No"
lab val q46lmorb q46lmorb_ 

*Create a variable to include all babies with a malformation
gen malformation_2=.
replace malformation_2=1 if q46lmorb==1 | q46lmorb_mal==1
replace malformation_2=0 if q46lmorb==0 | q46lmorb_mal==0
lab var malformation_2 "Malformations - Baby 2"
lab de malf2_ 1 "Yes" 0 "No"
lab val malformation_2 malf2_
tab malformation_2, m 
bysort count: tab malformation_2, m 


**BABY 3**										
*O. ASPHYXIA
tab q46omorb, m
bysort count: tab q46omorb, m 

*P. SEIZURES
tab q46pmorb, m
bysort count: tab q46pmorb, m 

*Q. PRETERM
tab q46qmorb, m 
bysort count: tab q46qmorb, m 

*R. NEONATAL INFECTION
tab q46rmorb, m 
bysort count: tab q46rmorb, m 

*S. MALFORMATIONS
*There is a discrepancy in the naming of this variable between countries
							*BENIN AND UGANDA
tab q46smorb_mal, m 
tab q46smorb_mal if count==1 | count==4, m 
bysort count: tab q46smorb_mal if count==1 | count==4, m 

							*MALAWI AND TANZANIA
tab q46smorb, m 
tab q46smorb if count==2 | count==3, m 
*This variable does not have a value label, so I created it
lab de q46smorb_ 1 "Yes" 0 "No"
lab val q46smorb q46smorb_ 

*Create a variable to include all babies with a malformation
gen malformation_3=.
replace malformation_3=1 if q46smorb==1 | q46smorb_mal==1
replace malformation_3=0 if q46smorb==0 | q46smorb_mal==0
lab var malformation_3 "Malformations - Baby 2"
lab de malf3_ 1 "Yes" 0 "No"
lab val malformation_3 malf3_
tab malformation_3, m 
bysort count: tab malformation_3, m 




							****************************OPEN TEXT QUESTIONS**********************************


*TYPE OF MALFORMATION 
***Data collected in this question overlaps with the other variables, make sure they align 

*For analysis on data collected before May 2022, the open text question is the higher-level variable, so change any of the listed variables to "Yes" if it is reported in the open text and checked as "No" in the other options

*I. HOMOGENISE TEXT
*BABY 1
*Delete leading and trailing blanks
foreach v of varlist q46fmorb {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q46fmorb {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q46fmorb {
	replace `v' = strlower(`v')
}

*BABY 2
*Delete leading and trailing blanks
foreach v of varlist q46mmorb {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q46mmorb {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q46mmorb {
	replace `v' = strlower(`v')
}

*BABY 3
*NO OBSERVATIONS
*Delete leading and trailing blanks
*foreach v of varlist q46tmorb {
    *replace `v' = strtrim(`v')
*}

*Delete consecutive internal blanks
*foreach v of varlist q46tmorb {
    *replace `v' = stritrim(`v')
*}

*Change all to low case 
*foreach v of varlist q46tmorb {
	*replace `v' = strlower(`v')
*}

*II. ALIGN OPTIONS WITH OPEN TEXT

	*A. Asphyxia
replace q46amorb=1 if regexm(q46fmorb, "asphy") & q46amorb==0
replace q46hmorb=1 if regexm(q46mmorb, "asphy") & q46hmorb==0

	*B. Seizures
tab q46fmorb q46bmorb if regexm(q46fmorb, "seizure") | regexm(q46fmorb, "epilep"), m
*NO OBSERVATIONS
tab q46mmorb q46imorb if regexm(q46mmorb, "seizure") | regexm(q46mmorb, "epilep"), m
*NO OBSERVATIONS

	*C. Preterm
replace q46cmorb=1 if regexm(q46fmorb, "petite prÃ©maturitÃ©") | regexm(q46fmorb, "preterm") & q46cmorb==0
replace q46jmorb=1 if regexm(q46mmorb, "petite prÃ©maturitÃ©") | regexm(q46mmorb, "preterm") & q46jmorb==0

	*D. Neonatal infection
replace q46dmorb=1 if regexm(q46fmorb, "infection nÃ©onatale") | regexm(q46fmorb, "neonatal infection") | regexm(q46fmorb, "infection maternelle fÅtale") | regexm(q46fmorb, "infection materno fÅtale") & q46dmorb==0
tab q46mmorb q46kmorb if regexm(q46mmorb, "infection nÃ©onatale") | regexm(q46mmorb, "neonatal infection") | regexm(q46mmorb, "infection maternelle fÅtale") | regexm(q46mmorb, "infection materno fÅtale"), m
*NO OBSERVATIONS

*III. CHECK OTHER INFORMATION INCLUDED IN THE OPEN TEXT
br q46fmorb q46mmorb if (malformation_1==1 | malformation_2==1)

*OTHER ILLNESSES 
***Data collected in this question overlaps with the other variables, make sure they align 

*For analysis on data collected before May 2022, the open text question is the higher-level variable, so change any of the listed variables to "Yes" if it is reported in the open text and checked as "No" in the other options*BABY 1 (q46gmorb_mal)

*I. CHECK IF THERE ARE OBSERVATIONS AND HOMOGENISE TEXT
*BABY 1
							***BENIN AND UGANDA***
tab q46gmorb, m 
tab q46gmorb_mal, m 

*Delete leading and trailing blanks
foreach v of varlist q46gmorb {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q46gmorb {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q46gmorb {
	replace `v' = strlower(`v')
}

							***MALAWI AND TANZANIA***
*Delete leading and trailing blanks
foreach v of varlist q46gmorb_mal {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q46gmorb_mal {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q46gmorb_mal {
	replace `v' = strlower(`v')
}


*BABY 2
							***BENIN, TANZANIA, AND UGANDA***
tab q46nmorb, m 
tab q46nmorb_mal, m 
*Delete leading and trailing blanks
foreach v of varlist q46nmorb {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q46nmorb {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q46nmorb {
	replace `v' = strlower(`v')
}

									***MALAWI***
*Delete leading and trailing blanks
foreach v of varlist q46nmorb_mal {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q46nmorb_mal {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q46nmorb_mal {
	replace `v' = strlower(`v')
}


*BABY 3
tab q46umorb, m 
*No relevant information
tab q46umorb_mal, m 
*NO OBSERVATIONS

							***BENIN AND UGANDA***
*Delete leading and trailing blanks
foreach v of varlist q46umorb {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q46umorb {
    replace `v' = stritrim(`v')
}

*Change all to low case 
foreach v of varlist q46umorb {
	replace `v' = strlower(`v')
}


*Delete leading and trailing blanks
*foreach v of varlist q46umorb_mal {
  *  replace `v' = strtrim(`v')
*}

*Delete consecutive internal blanks
*foreach v of varlist q46umorb_mal {
 *   replace `v' = stritrim(`v')
*}

*Change all to low case 
*foreach v of varlist q46umorb_mal {
*	replace `v' = strlower(`v')
*}

*II. ALIGN OPTIONS WITH OPEN TEXT

	*A. Asphyxia
*BABY 1
tab q46amorb if regexm(q46gmorb_mal, "asphy") | regexm(q46gmorb, "asphy"), m 	
replace q46amorb=1 if regexm(q46gmorb_mal, "asphy") |regexm(q46gmorb, "asphy") & q46amorb==0
*BABY 2
tab q46hmorb if regexm(q46nmorb, "asphy") | regexm(q46nmorb_mal, "asphy"), m
*NO OBSERVATIONS
*BABY 3
tab q46omorb if regexm(q46umorb, "asphy"), m 
*NO OBSERVATIONS


	*B. Seizures
*BABY 1
tab q46bmorb if regexm(q46gmorb_mal, "seizure") | regexm(q46gmorb_mal, "epilep") | regexm(q46gmorb, "seizure") | regexm(q46gmorb, "epilep"), m
replace q46bmorb=1 if regexm(q46gmorb_mal, "seizure") | regexm(q46gmorb_mal, "epilep") | regexm(q46gmorb, "seizure") | regexm(q46gmorb, "epilep") & q46bmorb==0
*BABY 2
tab q46imorb if regexm(q46nmorb, "seizure") | regexm(q46nmorb, "epilep") | regexm(q46nmorb_mal, "seizure") | regexm(q46nmorb_mal, "epilep"), m
*NO OBSERVATIONS
*BABY 3
tab q46pmorb if regexm(q46umorb, "seizure") | regexm(q46umorb, "epilep"), m 
*NO OBSERVATIONS


	*C. Preterm
*BABY 1
tab q46cmorb if regexm(q46gmorb_mal, "petite prÃ©maturitÃ©") | regexm(q46gmorb_mal, "preterm") | regexm(q46gmorb, "petite prÃ©maturitÃ©") | regexm(q46gmorb, "preterm"), m
*NO OBSERVATIONS
*BABY 2
tab q46jmorb if regexm(q46nmorb, "petite prÃ©maturitÃ©") | regexm(q46nmorb, "preterm") | regexm(q46nmorb_mal, "petite prÃ©maturitÃ©") | regexm(q46nmorb_mal, "preterm"), m
*NO OBSERVATIONS
*BABY 3
tab q46qmorb if regexm(q46umorb, "petite prÃ©maturitÃ©") | regexm(q46umorb, "preterm") 
*NO OBSERVATIONS


	*D. Neonatal infection
*BABY 1
tab q46dmorb if regexm(q46gmorb_mal, "infection nÃ©onatale") | regexm(q46gmorb_mal, "neonatal infection") | regexm(q46gmorb_mal, "infection maternelle fÅtale") | regexm(q46gmorb_mal, "infection materno fÅtale") | regexm(q46gmorb, "infection nÃ©onatale") | regexm(q46gmorb, "neonatal infection") | regexm(q46gmorb, "infection maternelle fÅtale") | regexm(q46gmorb, "infection materno fÅtale"), m
replace q46dmorb=1 if regexm(q46gmorb_mal, "infection nÃ©onatale") | regexm(q46gmorb_mal, "neonatal infection") | regexm(q46gmorb_mal, "infection maternelle fÅtale") | regexm(q46gmorb_mal, "infection materno fÅtale") | regexm(q46gmorb, "infection nÃ©onatale") | regexm(q46gmorb, "neonatal infection") | regexm(q46gmorb, "infection maternelle fÅtale") | regexm(q46gmorb, "infection materno fÅtale") & q46dmorb==0
*BABY 2
tab q46kmorb if regexm(q46nmorb, "infection nÃ©onatale") | regexm(q46nmorb, "neonatal infection") | regexm(q46nmorb, "infection maternelle fÅtale") | regexm(q46nmorb, "infection materno fÅtale") |  regexm(q46nmorb_mal, "infection nÃ©onatale") | regexm(q46nmorb_mal, "neonatal infection") | regexm(q46nmorb_mal, "infection maternelle fÅtale") | regexm(q46nmorb_mal, "infection materno fÅtale"), m
*NO OBSERVATIONS
*BABY 3
tab q46rmorb if regexm(q46umorb, "infection nÃ©onatale") | regexm(q46umorb, "neonatal infection") | regexm(q46umorb, "infection maternelle fÅtale") | regexm(q46umorb, "infection materno fÅtale")
*NO OBSERVATIONS


				
										