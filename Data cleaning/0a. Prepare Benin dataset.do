*Author: Rosario Alsina
*Purpose: Preparing Benin dataset for appending 
*Date created: November 30 2022
*Last updated: March 21 2023
*Last editor: Rosario Alsina

********************************************************************************
*********************Download the Benin dataset from RedCap*********************
********************************************************************************

*CLEAN GESTATIONAL AGE (q9aga)
*This do file should be run before saving the dataset or appending it to other countries, otherwise, all q9aga values for Benin are changed to missing. This happens because Benin collected q9aga as a string variable, so it has both numeric and non-numeric characters. Run the following command to solve this issue: 

*First: homogenise the text
*Change all characters to low case 
foreach v of varlist q9aga {
	replace `v' = ustrlower(`v')
}

*Delete leading and trailing blanks
foreach v of varlist q9aga {
    replace `v' = strtrim(`v')
}

*Delete consecutive internal blanks
foreach v of varlist q9aga {
    replace `v' = stritrim(`v')
}

*Second: destring the variable using the ignore option (these ignored characters work for datasets downloaded until November 30 2022, you might need to update them for later versions)
destring q9aga, replace ignore ("+, s, a, j, o, u, r, s, e, t, m, i, prã©sumã©, inconnu, terme, ., p, l, inconnu, inconnue, ã, imprã©cis, mois, sa, sa+, sa.et, jours, jrs, et, plus, jour, k")

*Third: once the data is detringed numbers are turned into three figure integers (i.e., "27sa 2" turns into 272), so now we need to change them to fit the format from the other countries by dividing by 100
replace q9aga=q9aga/10 if q9aga>100

*Fourth: some values are reported as weeks.days (i.e., 38.6), so I recoded GA to the nearest value 
replace q9aga = round(q9aga)
tab q9aga, m

*CLEAN NUMBER OF BABIES
*Out of 92,820 observations there is only one set of quadruplets and no quintuplets. So, a decision was made to remove all baby 4 & 5 variables. These commands are included here so that the general cleaning do file runs smoothly using individual country datasets.

*First: remove babies 4 & 5
drop if q25babies==4 | q25babies==5

*Second: remove all baby 4 & 5 variables
drop q23cbirth q23dbirth q24cmode q24dmode q24gindi___1 q24gindi___2 q24gindi___3 q24gindi___4 q24gindi___5 q24gindi___6 q24gindi___7 q24gindi___8 q24gindi___9 q24gindi___10 q24gindi___11 q24gindi___12 q24gindi___13 q24gindi___14 q24gindi___15 q24hindi q24iindi___1 q24iindi___2 q24iindi___3 q24iindi___4 q24iindi___5 q24iindi___6 q24iindi___7 q24iindi___8 q24iindi___9 q24iindi___10 q24iindi___11 q24iindi___12 q24iindi___13 q24iindi___14 q24iindi___15 q24jindi q26cpres q26dpres q27cout q27dout q28cweight q28dweight q29csex q29dsex q30capg q30dapg q31clac q31dlac q32cresc q33cwhat___1 q33cwhat___2 q33cwhat___3 q33cwhat___4 q33cwhat___5 q33cwhat___6 q32dresc q33dwhat___1 q33dwhat___2 q33dwhat___3 q33dwhat___4 q33dwhat___5 q33dwhat___6 q11cart4 q11cart5 q33nicu4 q33nicu5 q36cbreast q36dbreast q44cstatus q44dstatus q45cstatus q45dstatus q46vmorb q46wmorb q46xmorb q46ymorb q46zmorb q461morb q462morb q46b5morb q46b5amorb q46b5bmorb q46b5cmorb q46b5dmorb q46b5emorb q46b5fmorb q47pint q47qint q47rint q47sint q47tint q47uint q47vint q47wint q47xint q47yint dodknown4 q48cdod dodknown5 q48ddod


*Now the resulting dataset can be saved

