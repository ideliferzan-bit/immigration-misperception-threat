

clear all
set more off

use "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean/ESS7_CEEC_analysis_ready.dta", clear

capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output"
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs"
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/regression_graphs"



*creating country fixed effects vars
capture drop country_fe

encode cntry, gen(country_fe)

label var country_fe "Country"

tab country_fe



***GRAPH 1
*adjusted predicted economic threat by subjective financial strain
reg econ_threat c.hh_income i.fin_strain c.age_c i.female c.education i.residence c.lrscale_c i.country_fe, vce(robust)

margins fin_strain

marginsplot, recast(connected) recastci(rcap) plotopts( lcolor("70 100 130") mcolor("70 100 130") msymbol(circle) msize(medlarge) lwidth(medthick)) ciopts( lcolor("70 100 130") lwidth(medthin)) ytitle("Adjusted predicted economic threat, 0–10", size(small)) xtitle("Subjective financial strain", size(small)) ylabel(4.5(.5)7, labsize(small) nogrid) yscale(range(4.5 7)) xlabel( 1 "Comfort." 2 "Coping" 3 "Difficult" 4 "Very diff.", labsize(small) nogrid angle(0)) title("") graphregion(color(white)) plotregion(color(white) lcolor(none)) legend(off)

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/regression_graphs/fig_reg1_adjusted_economic_threat_financial_strain_final.png", replace width(2400)



***GRAPH 2


**GRAPH 2A
*adjusted predicted cultural threat by understanding different people
reg cult_threat c.understand_diff c.follow_trad c.age_c i.female c.education i.residence c.lrscale_c i.country_fe, vce(robust)

margins, at(understand_diff=(1(1)6))

marginsplot, recast(connected) recastci(rcap) plotopts(lcolor("70 100 130") mcolor("70 100 130") msymbol(circle) msize(medlarge) lwidth(medthick)) ciopts(lcolor("70 100 130") lwidth(medthin)) ytitle("Adjusted predicted cultural threat, 0-10", size(small)) xtitle("Importance of understanding different people", size(small)) ylabel(4(.5)6, labsize(small) nogrid format(%3.1f)) yscale(range(4 6)) xlabel(1(1)6, labsize(small) nogrid) title("") note("") caption("") graphregion(color(white)) plotregion(color(white) lcolor(none)) legend(off)

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/regression_graphs/fig_reg2a_cultural_threat_understanding_diff.png", replace width(2400)


**GRAPH 2B
*adjusted predicted cultural threat by following traditions
reg cult_threat c.understand_diff c.follow_trad c.age_c i.female c.education i.residence c.lrscale_c i.country_fe, vce(robust)

margins, at(follow_trad=(1(1)6))

marginsplot, recast(connected) recastci(rcap) plotopts(lcolor("70 100 130") mcolor("70 100 130") msymbol(circle) msize(medlarge) lwidth(medthick)) ciopts(lcolor("70 100 130") lwidth(medthin)) ytitle("Adjusted predicted cultural threat, 0-10", size(small)) xtitle("Importance of following traditions", size(small)) ylabel(4(.5)6, labsize(small) nogrid format(%3.1f)) yscale(range(4 6)) xlabel(1(1)6, labsize(small) nogrid) title("") note("") caption("") graphregion(color(white)) plotregion(color(white) lcolor(none)) legend(off)

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/regression_graphs/fig_reg2b_cultural_threat_follow_traditions.png", replace width(2400)	
	
	

***GRAPH 3


**GRAPH 3A
*adjusted predicted economic threat by signed misperception
reg econ_threat c.misper c.hh_income i.fin_strain c.age_c i.female c.education i.residence c.lrscale_c i.country_fe, vce(robust)

tab cntry if e(sample)

margins, at(misper=(-15(5)40))

marginsplot, recast(connected) recastci(rcap) plotopts(lcolor("70 100 130") mcolor("70 100 130") msymbol(circle) msize(medium) lwidth(medthick)) ciopts(lcolor("70 100 130") lwidth(medthin)) ytitle("Adjusted predicted economic threat, 0–10", size(small)) xtitle("Signed misperception, percentage points", size(small)) ylabel(4.5(.5)7, labsize(small) nogrid format(%3.1f)) yscale(range(4.5 7)) xlabel(-15(5)40, labsize(small) nogrid) title("") note("") caption("") legend(off) graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/regression_graphs/fig_reg3_adjusted_economic_threat_misperception.png", replace width(2400)


**GRAPH 3B
*adjusted predicted economic threat by signed misperception, by country
reg econ_threat c.misper##i.country_fe c.hh_income i.fin_strain c.age_c i.female c.education i.residence c.lrscale_c, vce(robust)

tab cntry if e(sample)

testparm i.country_fe#c.misper

margins country_fe, at(misper=(-15(5)40))

marginsplot, xdimension(misper) recast(line) noci plotopts(lwidth(medthick)) ytitle("Adjusted predicted economic threat, 0–10", size(small)) xtitle("Signed misperception, percentage points", size(small)) ylabel(4(.5)7, labsize(small) nogrid format(%3.1f)) yscale(range(4 7)) xlabel(-15(5)40, labsize(small) nogrid) title("") note("") caption("") legend(position(6) rows(2) size(small) region(lcolor(none))) graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/regression_graphs/fig_reg3_economic_threat_misperception_by_country.png", replace width(3000)



***GRAPH 4
*country marginal effects of signed misperception on cultural threat
capture drop misper10
gen misper10 = misper / 10
label var misper10 "Signed misperception, 10 percentage-point units"


* Create country order for this graph
capture drop country_mfx_order
gen country_mfx_order = .

replace country_mfx_order = 1 if cntry == "HU"
replace country_mfx_order = 2 if cntry == "LT"
replace country_mfx_order = 3 if cntry == "EE"
replace country_mfx_order = 4 if cntry == "PL"
replace country_mfx_order = 5 if cntry == "SI"
replace country_mfx_order = 6 if cntry == "CZ"

label define country_mfx_order_lbl 1 "HU" 2 "LT" 3 "EE" 4 "PL" 5 "SI" 6 "CZ", replace

label values country_mfx_order country_mfx_order_lbl
label var country_mfx_order "Country"


*model with country misperception slopes
reg cult_threat c.misper10##i.country_mfx_order c.understand_diff c.follow_trad c.age_c i.female c.education i.residence c.lrscale_c, vce(robust)


*do country-specific misperception slopes differ
testparm i.country_mfx_order#c.misper10


*marginal effects by country
margins country_mfx_order, dydx(misper10)

marginsplot, horizontal recast(scatter) recastci(rcap) plotopts(msymbol(circle) mcolor("70 100 130") msize(medlarge)) ciopts(lcolor("70 100 130") lwidth(medthin)) xline(0, lcolor(gs8) lpattern(dash)) xtitle("Change in cultural threat for a 10-point increase in misperception", size(small)) ytitle("") xlabel(-.20(.10).30, labsize(small) nogrid format(%4.2f)) xscale(range(-.20 .32)) ylabel(, labsize(small) nogrid) title("") note("") caption("") legend(off) graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/regression_graphs/fig_reg4_marginal_effect_misperception_cultural_threat_country_ordered.png", replace width(2400)



***GRAPH 5
*adjusted predicted signed misperception by household income

reg misper c.hh_income i.fin_strain c.understand_diff c.follow_trad c.age_c i.female c.education i.residence c.lrscale_c i.country_fe, vce(robust)

tab cntry if e(sample)

margins, at(hh_income=(1(1)10))

marginsplot, recast(connected) recastci(rcap) plotopts(lcolor("70 100 130") mcolor("70 100 130") msymbol(circle) msize(medium) lwidth(medthick)) ciopts(lcolor("70 100 130") lwidth(medthin)) yline(0, lcolor(gs8) lpattern(dash)) ytitle("Adjusted predicted signed misperception, percentage points", size(small)) xtitle("Household income decile", size(small)) ylabel(-2(2)10, labsize(small) nogrid format(%3.0f)) yscale(range(-2 10)) xlabel(1 "1 Lowest" 2 "2" 3 "3" 4 "4" 5 "5" 6 "6" 7 "7" 8 "8" 9 "9" 10 "10 Highest", labsize(vsmall) nogrid angle(0)) title("") note("") caption("") legend(off) graphregion(color(white)) plotregion(color(white) lcolor(none))

graph export "/Users/mustafaideli/Desktop/Thesis_Folder/output/graphs/regression_graphs/fig_reg5_predicted_misperception_household_income.png", replace width(2400)




	
	
	
	
	
	
	
