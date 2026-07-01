

clear
use "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean/ESS7_CEEC_clean.dta", clear



*Merging the Eurostat actual foreign-born share
merge m:1 cntry using "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean/eurostat_fb_share_CEEC_2014.dta", keepusing(country fb_pop total_pop fb_share)
tab _merge



*Matching all of the observations
assert _merge == 3
drop _merge



*Checking merged variables and making it constant for all countries
describe cntry country fb_pop total_pop fb_share

list cntry country fb_pop total_pop fb_share if _n <= 20, clean

tabstat fb_share, by(cntry) stat(n mean min max)

bysort cntry: egen fb_share_min = min(fb_share)
bysort cntry: egen fb_share_max = max(fb_share)

assert fb_share_min == fb_share_max if !missing(fb_share)
drop fb_share_min fb_share_max

assert !missing(fb_share)
assert inrange(fb_share, 0, 100)



*Creating misperception variables (positive = overestimation / negative = underestimation / close to zero = accurate estimation)
capture drop misper

gen misper = noimbro - fb_share if !missing(noimbro, fb_share)

label var misper "Signed misperception of foreign-born population share"

sum misper, detail

tabstat noimbro fb_share misper, by(cntry) stat(n mean sd min max)



*Herda's Perception Categories (1 = underestimation / 2 = accurate estimation / 3 = overestimation)
capture drop per_cat

gen per_cat = .

replace per_cat = 1 if noimbro < 0.8 * fb_share & !missing(noimbro, fb_share)

replace per_cat = 2 if noimbro >= 0.8 * fb_share & noimbro <= 1.2 * fb_share & !missing(noimbro, fb_share)

replace per_cat = 3 if noimbro > 1.2 * fb_share & !missing(noimbro, fb_share)

label define per_cat_lbl 1 "Underestimation" 2 "Accurate Estimation" 3 "Overestimation", replace

label values per_cat per_cat_lbl
label var per_cat "Herda's Perception Categories"

tab per_cat, missing
tab cntry per_cat, row



***Model specific samples

*Realistic threat model sample
capture drop sample_econ

gen sample_econ = !missing(econ_threat, misper, hh_income, fin_strain, age_c, female, education, residence, lrscale_c)
label var sample_econ "Analytical Sample for Realistic Threat Model"


*Symbolic threat model sample
capture drop sample_cult

gen sample_cult = !missing(cult_threat, misper, understand_diff, follow_trad, age_c, female, education, residence, lrscale_c)
label var sample_cult "Analytical Sample for Symbolic Threat Model"


*General threat robustness
capture drop sample_gen

gen sample_gen = !missing(gen_threat, misper, age_c, female, education, residence, lrscale_c)
label var sample_gen "Analytical Sample for General Threat Model"



*Misperception model sample
capture drop sample_misper

gen sample_misper = !missing(misper, hh_income, fin_strain, understand_diff, follow_trad, age_c, female, education, residence, lrscale_c)
label var sample_misper "Analytical Sample for Signed Misperception Model"


tab sample_econ
tab sample_cult
tab sample_gen
tab sample_misper

tab cntry sample_econ, row
tab cntry sample_cult, row
tab cntry sample_gen, row
tab cntry sample_misper, row



*Check for missing vars
misstable summarize econ_threat cult_threat gen_threat noimbro fb_share misper per_cat hh_income fin_strain understand_diff follow_trad age_c female education residence lrscale_c sample_econ sample_cult sample_gen sample_misper



*To save, is to care
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean"

save "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean/ESS7_CEEC_analysis_ready.dta", replace








