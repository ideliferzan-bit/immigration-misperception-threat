

clear all
set more off

use "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean/ESS7_CEEC_analysis_ready.dta", clear


*opening spare folders
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output"
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs"
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/descriptive_tables"
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/regression_graphs"
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output/regressions"
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output/tables"


*check
tab cntry
count
sum econ_threat cult_threat gen_threat
sum noimbro fb_share misper
tab per_cat, missing


*labeling variables first
label var econ_threat     "Economic threat"
label var cult_threat     "Cultural threat"
label var gen_threat      "General threat"
label var noimbro         "Perceived foreign-born share"
label var fb_share        "Actual foreign-born share"
label var misper          "Signed misperception"
label var hh_income       "Household income"
label var understand_diff "Understanding different people"
label var follow_trad     "Following traditions"
label var lrscale         "Left-right self-placement"
label var lrscale_c       "Left-right self-placement, centered"
label var age             "Age"
label var age_c           "Age, centered"
label var female          "Female respondent"
label var education       "Years of education"



**Descriptive table 1 for main variables 
*check in stata output
tabstat econ_threat cult_threat gen_threat noimbro fb_share misper hh_income understand_diff follow_trad lrscale age female education, stat(n mean sd min max) columns(statistics)


*export to excel
putexcel set "/Users/mustafaideli/Desktop/Thesis_Folder/output/tables/descriptive_statistics_main_variables.xlsx", replace

putexcel A1 = ("Variable") B1 = ("N") C1 = ("Mean") D1 = ("SD") E1 = ("Min") F1 = ("Max")

local row = 2

local vars econ_threat cult_threat gen_threat noimbro fb_share misper hh_income understand_diff follow_trad lrscale age female education

foreach var of local vars {

    quietly summarize `var'

    local label : variable label `var'
    if "`label'" == "" local label "`var'"

    putexcel A`row' = ("`label'")  B`row' = (r(N)) C`row' = (r(mean)) D`row' = (r(sd)) E`row' = (r(min)) F`row' = (r(max))

    local row = `row' + 1
}



**Descriptive table 2 distributional check for fb estimates by country
capture drop high_estimate_50
gen high_estimate_50 = inrange(noimbro, 50, 100) if !missing(noimbro)
label var high_estimate_50 "Estimate of 50 percent or higher"

preserve

collapse (count) valid_n = noimbro (sum) high50 = high_estimate_50 (mean) mean_perceived = noimbro mean_misper = misper (median) median_perceived = noimbro median_misper = misper, by(cntry)

gen high50_percent = 100 * high50 / valid_n


*Create full country names
gen country_name = ""

replace country_name = "Czech Republic" if cntry == "CZ"
replace country_name = "Estonia"        if cntry == "EE"
replace country_name = "Hungary"        if cntry == "HU"
replace country_name = "Lithuania"      if cntry == "LT"
replace country_name = "Poland"         if cntry == "PL"
replace country_name = "Slovenia"       if cntry == "SI"


*Keep only thesis-ready columns
keep country_name valid_n high50 high50_percent mean_perceived median_perceived mean_misper median_misper


*Round display
format high50_percent %4.1f
format mean_perceived %4.1f
format median_perceived %4.1f
format mean_misper %4.1f
format median_misper %4.1f


*Export with custom headers
putexcel set "/Users/mustafaideli/Desktop/Thesis_Folder/output/tables/descriptive_misperception_distribution_by_country.xlsx", replace

putexcel A1 = ("Country") B1 = ("Valid N") C1 = ("Estimates ≥50") D1 = ("% ≥50") E1 = ("Mean perceived share") F1 = ("Median perceived share") G1 = ("Mean signed misperception") H1 = ("Median signed misperception")

local row = 2

forvalues i = 1/`=_N' {
    putexcel A`row' = (country_name[`i']) B`row' = (valid_n[`i']) C`row' = (high50[`i']) D`row' = (high50_percent[`i']) E`row' = (mean_perceived[`i']) F`row' = (median_perceived[`i']) G`row' = (mean_misper[`i']) H`row' = (median_misper[`i'])
             
    local row = `row' + 1
}

restore



**GRAPH 1
*Actual and perceived foreign-born population share by country
preserve

collapse (mean) actual_share=fb_share (mean) perceived_share=noimbro, by(cntry country)

sort actual_share

graph bar actual_share perceived_share, over(cntry, sort(actual_share) label(angle(0) labsize(small))) bar(1, color("200 200 200")) bar(2, color("70 100 130")) blabel(bar, format(%4.1f) position(outside) size(vsmall)) legend(order(1 "Actual foreign-born share" 2 "Mean perceived share") position(6) rows(1) size(small) region(lcolor(none))) ytitle("Percent", size(small)) ylabel(0(5)25, labsize(small) nogrid) title("") note("") caption("") graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/descriptive_tables/fig1_actual_perceived_share.png", replace width(2400)

restore



**GRAPH 2
*Relative misperception of the foreign-born population share
preserve

collapse (mean) actual_share=fb_share (mean) perceived_share=noimbro (mean) mean_misper=misper (count) n_valid_estimates=noimbro, by(cntry country)

gen misper_ratio = perceived_share / actual_share
label var misper_ratio "Perceived Share Relative to Actual Share"

list cntry country actual_share perceived_share mean_misper misper_ratio n_valid_estimates, clean

graph bar misper_ratio, over(cntry, sort(misper_ratio) descending label(angle(0) labsize(small))) bar(1, color("70 100 130")) blabel(bar, format(%4.2f) position(outside) size(vsmall)) ytitle("Perceived share / actual share", size(small)) ylabel(0(1)6, labsize(small) nogrid) title("") note("") caption("") graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/descriptive_tables/fig2_relative_misperception_ratio.png", replace width(2400)

restore



**GRAPH 3
*Distribution of signed foreign-born population misperception by country
capture drop country_misper_order
gen country_misper_order = .

replace country_misper_order = 1 if cntry == "EE"
replace country_misper_order = 2 if cntry == "CZ"
replace country_misper_order = 3 if cntry == "LT"
replace country_misper_order = 4 if cntry == "PL"
replace country_misper_order = 5 if cntry == "HU"
replace country_misper_order = 6 if cntry == "SI"

label define country_misper_order_lbl 1 "EE" 2 "CZ" 3 "LT" 4 "PL" 5 "HU" 6 "SI", replace

label values country_misper_order country_misper_order_lbl

graph box misper if !missing(misper), over(country_misper_order, label(angle(0) labsize(small))) nooutsides yline(0, lcolor(gs8) lpattern(dash)) ytitle("Signed misperception, percentage points", size(small)) ylabel(-20(10)50, labsize(small) nogrid) yscale(range(-20 50)) title("") note("") caption("") graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/descriptive_tables/fig3_distribution_signed_misperception_country.png", replace width(2400)



**GRAPH 4
*Herda's perception categories
capture drop per_cat4
gen per_cat4 = per_cat
replace per_cat4 = 4 if missing(noimbro)

label define per_cat4_lbl 1 "Underestimation" 2 "Accurate estimation" 3 "Overestimation" 4 "No estimate", replace

label values per_cat4 per_cat4_lbl
label var per_cat4 "Perception Categories Including No Estimate"

capture drop under_p accurate_p over_p noestimate_p

gen under_p      = 100 * (per_cat4 == 1)
gen accurate_p   = 100 * (per_cat4 == 2)
gen over_p       = 100 * (per_cat4 == 3)
gen noestimate_p = 100 * (per_cat4 == 4)

label var under_p      "Underestimation"
label var accurate_p   "Accurate estimation"
label var over_p       "Overestimation"
label var noestimate_p "No estimate"

tabstat under_p accurate_p over_p noestimate_p, by(cntry) stat(mean)

graph bar (mean) under_p accurate_p over_p noestimate_p, over(cntry, label(angle(0) labsize(small))) stack bar(1, color("170 190 205")) bar(2, color("95 130 155")) bar(3, color("45 70 95")) bar(4, color("225 230 235")) legend(order(1 "Underestimation" 2 "Accurate estimation" 3 "Overestimation" 4 "No estimate") position(6) rows(2) size(small) region(lcolor(none))) ytitle("Percent of respondents", size(small)) ylabel(0(20)100, labsize(small) nogrid) title("") note("") caption("") graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/descriptive_tables/fig4_perception_categories_country.png", replace width(2400)



**GRAPH 5
*check for mean threat levels by the perceptions
tabstat econ_threat cult_threat gen_threat, by(per_cat) stat(n mean sd)

graph bar (mean) econ_threat cult_threat gen_threat, over(per_cat, label(angle(0) labsize(small))) bar(1, color("130 65 65")) bar(2, color("85 115 140")) bar(3, color("125 125 125")) blabel(bar, format(%4.1f) position(outside) size(vsmall)) legend(order(1 "Economic threat" 2 "Cultural threat" 3 "General threat") position(6) rows(1) size(small) region(lcolor(none))) ytitle("Mean threat score, 0–10", size(small)) ylabel(0(2)10, labsize(small) nogrid) title("") note("") caption("") graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/descriptive_tables/fig5_threat_by_perception_category.png", replace width(2400)



**GRAPH 6
preserve

collapse (mean) mean_misper = misper mean_econ_threat = econ_threat mean_cult_threat = cult_threat mean_gen_threat = gen_threat, by(cntry)


*create country specific label positions
capture drop labelpos_econ
gen labelpos_econ = 12

replace labelpos_econ = 6  if cntry == "EE"  
replace labelpos_econ = 12 if cntry == "CZ"
replace labelpos_econ = 12 if cntry == "HU"
replace labelpos_econ = 12 if cntry == "LT"
replace labelpos_econ = 12 if cntry == "PL"
replace labelpos_econ = 12 if cntry == "SI"

twoway (scatter mean_econ_threat mean_misper, mcolor("70 100 130") msymbol(circle) msize(medium) mlabel(cntry) mlabsize(small) mlabcolor("70 100 130") mlabvposition(labelpos_econ)) (lfit mean_econ_threat mean_misper, lcolor(black) lwidth(medthick)), ytitle("Mean economic threat, 0–10", size(small)) xtitle("Mean signed misperception, percentage points", size(small)) ylabel(0(2)10, labsize(small) nogrid) xlabel(0(2)12, labsize(small) nogrid) legend(off) title("") note("") caption("") graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/descriptive_tables/fig6_country_misperception_economic_threat.png", replace width(2400)

restore



**GRAPH 7
preserve

collapse (mean) mean_misper = misper mean_econ_threat = econ_threat mean_cult_threat = cult_threat mean_gen_threat = gen_threat, by(cntry)


*create country-specific label positions
capture drop labelpos_cult
gen labelpos_cult = 12

replace labelpos_cult = 6  if cntry == "EE"  
replace labelpos_cult = 12 if cntry == "CZ"
replace labelpos_cult = 12 if cntry == "HU"
replace labelpos_cult = 12 if cntry == "LT"
replace labelpos_cult = 12 if cntry == "PL"
replace labelpos_cult = 12 if cntry == "SI"

twoway (scatter mean_cult_threat mean_misper, mcolor("70 100 130") msymbol(circle) msize(medium) mlabel(cntry) mlabsize(small) mlabcolor("70 100 130") mlabvposition(labelpos_cult)) (lfit mean_cult_threat mean_misper, lcolor(black) lwidth(medthick)), ytitle("Mean cultural threat, 0–10", size(small)) xtitle("Mean signed misperception, percentage points", size(small)) ylabel(0(2)10, labsize(small) nogrid) xlabel(0(2)12, labsize(small) nogrid) legend(off) title("") note("") caption("") graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/descriptive_tables/fig7_country_misperception_cultural_threat.png", replace width(2400)

restore


