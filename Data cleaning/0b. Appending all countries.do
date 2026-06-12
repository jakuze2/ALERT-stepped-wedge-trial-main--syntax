*Author: Kristi Sidney Annerstedt, edited by Jonas Samuelsson & Rosario Alsina
*Purpose: Append all countries
*Date created: 8/12/21
*Last updated: June 20 2023
*Last editor: Rosario Alsina


********************************************************************************
*********FIRST DOWNLOAD DATASETS FROM REDCAP AND SAVE TO YOUR COMPUTER**********
*****For Benin, run "0.Prepare Benin dataset" BEFORE you save the dataset*******
********************************************************************************
*You can find a video on how to do this in the ALERT_Shared folder (ALERT_Shared>STATA do files)

/*Append all countries, starting with Uganda
use "insert your own pathway to Uganda dataset (.dta file)"
append using "insert your own pathway to Benin dataset (.dta file)", nolabel nonotes force
append using "insert your own pathway to Malawi dataset (.dta file)", nolabel nonotes force
append using "insert your own pathway to Tanzania dataset (.dta file)", nolabel nonotes force

*/

*Generate Country code:
gen country = substr( alert_id,1,1)
label var country "Country"
drop if country == " "
drop if country == "0"
drop if country == "5"
drop if country == "8"
drop if country == "9"
drop if country=="7"
drop if country=="A"
drop if country=="n"
destring country, generate(count)
label define count 1 "BJ" 2 "MW" 3 "TZ" 4 "UG"
lab val count count
tab count, m  

*Generate Hospital code:
gen hosp = substr(alert_id,1,2)
label var hosp "Hospital Name"
drop if hosp == "2-"
drop if hosp == "20"
drop if hosp == "27"
drop if hosp == "28"
drop if hosp == "30"
drop if hosp == "39"
drop if hosp == "46"
destring hosp, generate(hospn)
label define hospn 11 "1.1 De Zone Come-Grand Popo Houeyogbe Bop" 12 "1.2 Centre et Dépt Zou-Collines" 13 "1.3 Centre National Hubert Maga" 14 "1.4 Policlinique Bon Samaritan" 21 "2.1 Mchinji" 22 "2.2 Ntcheu D" 23 "2.3 Mitundu Rural" 24 "2.4 St Gabriels" 31 "3.1 Ndanda" 32 "3.2 Mkomaindo" 33 "3.3 Nachingwea" 34 "3.4 Newala district" 41 "4.1 Jinja Regional" 42 "4.2 Kamuli Mission " 43 "4.3 Iganga Referral" 44 "4.4 Bugiri General"
lab val hospn hospn
tab hosp, m 


*Generate Hospital code - correct for Uganda hospital 3:
gen hosp2 = substr(alert_id,1,3)
replace hospn=43 if hosp2 == "443" // Uganda hospital 3 accidently added another number in their ALERT ID - so their hospital starts with 443 instead of 43. Use this command to correct for it.
tab hospn, m 






