

clear all
set more off

*Load
use "/Users/mustafaideli/Desktop/Thesis_Folder/ESS_Native_dta/ESS7e02_3.dta", clear



*Keeping relevant variables
keep essround idno anweight pweight cntry brncntr mocntr facntr noimbro imbgeco imueclt imwbcnt imdfetn hinctnta hincfel agea gndr domicil eduyrs lrscale ipudrst imptrad

format essround %1.0f



*Restrict country sample
keep if regexm(cntry, "^(CZ|EE|HU|LT|PL|SI)$")

tab cntry



*Restrict sample to native-born respondents with native-born parents
tab brncntr
tab mocntr
tab facntr

keep if brncntr == 1 & mocntr == 1 & facntr == 1

tab cntry
count



***DEPENDENT VARIABLES (reverse coded)

*Recode ESS missing values
recode imbgeco imueclt imwbcnt (77 88 99 = .)

gen econ_threat = 10 - imbgeco if !missing(imbgeco)
label var econ_threat "Realistic/economic threat perception from immigration"

gen cult_threat = 10 - imueclt if !missing(imueclt)
label var cult_threat "Symbolic/cultural threat perception from immigration"

gen gen_threat = 10 - imwbcnt if !missing(imwbcnt)
label var gen_threat "General threat perception from immigration"

assert inrange(econ_threat, 0, 10) if !missing(econ_threat)
assert inrange(cult_threat, 0, 10) if !missing(cult_threat)
assert inrange(gen_threat, 0, 10) if !missing(gen_threat)

tab econ_threat, missing
tab cult_threat, missing
tab gen_threat, missing



***PERCEIVED FOREIGN-BORN POPULATION SHARE

*Recode answers
recode noimbro (777 888 999 = .)

label var noimbro "Perceived foreign-born population share"

assert inrange(noimbro, 0, 100) if !missing(noimbro)

tab noimbro, missing
summ noimbro, detail



***INDIVIDUAL-LEVEL VARIABLES

** 1-Socioeconomic security
*Household income
*Note: Estonia has no valid household-income observations and is therefore excluded from models that include hh_income
rename hinctnta hh_income
recode hh_income (77 88 99 = .)

label var hh_income "Household income decile"

tab hh_income, missing
tab cntry if missing(hh_income)


*Subjective financial strain
recode hincfel (7 8 9 = .)

gen fin_strain = .
replace fin_strain = 1 if hincfel == 1
replace fin_strain = 2 if hincfel == 2
replace fin_strain = 3 if hincfel == 3
replace fin_strain = 4 if hincfel == 4

label define fin_lbl 1 "Financially comfortable" 2 "Financially coping" 3 "Financial difficulty" 4 "High financial difficulty", replace

label values fin_strain fin_lbl
label var fin_strain "Subjective financial strain"

tab fin_strain, missing


** 2-Cultural security / cultural value orientations
*Reversed so that higher values indicate stronger importance/endorsement of the respective value orientation
recode ipudrst imptrad (7 8 9 = .)

gen understand_diff = 7 - ipudrst if !missing(ipudrst)
label var understand_diff "Importance of understanding different people"

gen follow_trad = 7 - imptrad if !missing(imptrad)
label var follow_trad "Importance of following traditions"

assert inrange(understand_diff, 1, 6) if !missing(understand_diff)
assert inrange(follow_trad, 1, 6) if !missing(follow_trad)

sum understand_diff follow_trad
tabstat understand_diff follow_trad, stat(n mean sd min max)




***CONTROLS

*Gender
gen female = .
replace female = 0 if gndr == 1
replace female = 1 if gndr == 2

label define female_lbl 0 "Male" 1 "Female", replace
label values female female_lbl
label var female "Female respondent"

tab female, missing


*Age
rename agea age
replace age = . if age >= 999

label var age "Age"

gen age_c = age
summ age_c if !missing(age_c)
replace age_c = age_c - r(mean)

label var age_c "Age, mean-centered"

sum age age_c


*Education
rename eduyrs education
replace education = . if education >= 77

label var education "Years of education"

tab education, missing
summ education


*Residence
rename domicil residence
replace residence = . if residence > 5

label var residence "Place of residence"

tab residence, missing


*Political orientation
recode lrscale (77 88 99 = .)

label var lrscale "Left-right political orientation"

gen lrscale_c = lrscale
summ lrscale_c if !missing(lrscale_c)
replace lrscale_c = lrscale_c - r(mean)

label var lrscale_c "Left-right political orientation, mean-centered"

sum lrscale lrscale_c
tab lrscale, missing



*Missing-value overview
misstable summarize econ_threat cult_threat gen_threat noimbro hh_income fin_strain understand_diff follow_trad age age_c female education residence lrscale lrscale_c



*Final checks
tab cntry
count

tabstat econ_threat cult_threat gen_threat noimbro hh_income fin_strain understand_diff follow_trad age female education residence lrscale, stat(n mean sd min max)



*Save
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean"

save "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean/ESS7_CEEC_clean.dta", replace
