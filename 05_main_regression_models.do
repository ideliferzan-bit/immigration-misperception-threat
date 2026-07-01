

clear all
set more off

use "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean/ESS7_CEEC_analysis_ready.dta", clear


estimates clear


*creating folders for regression results
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output"
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output/regressions"



*run before regressions (country fixed effects prep)
capture drop country_id
encode cntry, gen(country_id)
label var country_id "Country fixed effects"

tab cntry country_id



*** Analytic Samples

*economic threat model sample (for h1a and h2a)
capture drop sample_econ_main
gen sample_econ_main = !missing(econ_threat, misper, hh_income, fin_strain, age_c, female, education, residence, lrscale_c, country_id)

label var sample_econ_main "Analytical Sample for Realistic Threat Models"


*cultural threat model sample (for h1b and h2b)
capture drop sample_cult_main
gen sample_cult_main = !missing(cult_threat, misper, understand_diff, follow_trad, age_c, female, education, residence, lrscale_c, country_id)

label var sample_cult_main "Analytical Sample for Symbolic Threat Models"


*predictors of signed misperception sample (for h3a and h3b)
capture drop sample_misper_main
gen sample_misper_main = !missing(misper, hh_income, fin_strain, lrscale_c, understand_diff, follow_trad, age_c, female, education, residence, country_id)

label var sample_misper_main "Analytical Sample for Signed Misperception Models"


*general threat robustness
capture drop sample_gen_main
gen sample_gen_main = !missing(gen_threat, misper, age_c, female, education, residence, lrscale_c, country_id)

label var sample_gen_main "Analytical sample for general threat robustness model"



*check for analytic samples
tab sample_econ_main
tab sample_cult_main
tab sample_misper_main
tab sample_gen_main

tab cntry sample_econ_main, row
tab cntry sample_cult_main, row
tab cntry sample_misper_main, row
tab cntry sample_gen_main, row



*** Individual-level Hypothesis

**socioeconomic security and perceived economic threat (H1a)

*Model E1 - controls and country fixed effects
reg econ_threat age_c female education i.residence lrscale_c i.country_id if sample_econ_main == 1, vce(robust)

testparm i.country_id

estimates store e1


*Model E2 - socioeconomic security, controls, and country fixed effects
reg econ_threat hh_income i.fin_strain age_c female education i.residence lrscale_c i.country_id if sample_econ_main == 1, vce(robust)

testparm i.country_id

estimates store e2



**cultural values and perceived cultural threat (H1b)

*Model C1 - controls and country fixed effects
reg cult_threat age_c female education i.residence lrscale_c i.country_id if sample_cult_main == 1, vce(robust)

testparm i.country_id

estimates store c1


*Model C2 - cultural values, controls, and country fixed effects
reg cult_threat understand_diff follow_trad age_c female education i.residence lrscale_c i.country_id if sample_cult_main == 1, vce(robust)

testparm i.country_id

estimates store c2



*** Misperception Hypothesis

**signed misperception and perceived economic threat (H2a)

*Model E3 - signed misperception, economic threat, controls, and country fixed effects
reg econ_threat misper hh_income i.fin_strain age_c female education i.residence lrscale_c i.country_id if sample_econ_main == 1, vce(robust)

testparm i.country_id

estimates store e3


**signed misperception and perceived cultural threat (H2b)

*Model C3 - signed misperception, cultural threat, controls, and country fixed effects
reg cult_threat misper understand_diff follow_trad age_c female education i.residence lrscale_c i.country_id if sample_cult_main == 1, vce(robust)

testparm i.country_id

estimates store c3



*** Individual-level Predictors of Foreign-born Population Misperception

**subjective financial strain and signed misperception (H3a)

*Model M1 - controls and country fixed effects
reg misper age_c female education i.residence i.country_id if sample_misper_main == 1, vce(robust)

testparm i.country_id

estimates store m1


*Model M2 - objective and subjective economic position
reg misper hh_income i.fin_strain age_c female education i.residence i.country_id if sample_misper_main == 1, vce(robust)

testparm i.country_id

estimates store m2


**political orientation and signed misperception (H3b)

*Model M3 - political orientation, cultural values, controls, and country fixed effects
reg misper lrscale_c understand_diff follow_trad age_c female education i.residence i.country_id if sample_misper_main == 1, vce(robust)

testparm i.country_id

estimates store m3


*Model M4 - full model for signed misperception
reg misper hh_income i.fin_strain lrscale_c understand_diff follow_trad age_c female education i.residence i.country_id if sample_misper_main == 1, vce(robust)

testparm i.country_id

estimates store m4



*** Robustness check for general threat

reg gen_threat misper age_c female education i.residence lrscale_c i.country_id if sample_gen_main == 1, vce(robust)

testparm i.country_id

estimates store g1



*** Exporting the tables


*H1a and H1b
esttab e1 e2 c1 c2 using "/Users/mustafaideli/Desktop/Thesis_Folder/output/regressions/table1_individual_level_hypotheses.rtf", replace se b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) label compress nogaps drop(*.country_id) stats(N r2, labels("Observations" "R-squared") fmt(0 3)) title("Individual-Level Predictors of Perceived Immigration Threat")


*H2a and H2b
esttab e3 c3 g1 using "/Users/mustafaideli/Desktop/Thesis_Folder/output/regressions/table2_signed_misperception_and_threat.rtf", replace se b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) label compress nogaps drop(*.country_id) stats(N r2, labels("Observations" "R-squared") fmt(0 3)) title("Signed Misperception and Perceived Immigration Threat")


*H3a and H3b
esttab m1 m2 m3 m4 using "/Users/mustafaideli/Desktop/Thesis_Folder/output/regressions/table3_predictors_of_signed_misperception.rtf", replace se b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) label compress nogaps drop(*.country_id) stats(N r2, labels("Observations" "R-squared") fmt(0 3)) title("Individual-Level Predictors of Signed Foreign-Born Population Misperception")




