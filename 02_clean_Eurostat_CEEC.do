

clear all
set more off

*Import Eurostat
import excel "/Users/mustafaideli/Desktop/Thesis_Folder/Eurostat_data/eurostat_fb_share_CEEC.xlsx", firstrow clear



***Basic cleaning

*Drop empty rows
drop if missing(cntry)

*Drop empty columns if they exist
capture drop F G

*Standardize country code
replace cntry = upper(trim(cntry))



*Keep relevant countries only
keep if regexm(cntry, "^(CZ|EE|HU|LT|PL|SI)$")



*Check variable structure
describe
list cntry country fb_pop total_pop, clean



*Ensure population variables are numeric
capture destring fb_pop, replace ignore(", ")
capture destring total_pop, replace ignore(", ")



*Calculate actual foreign-born population share
capture drop fb_share

gen fb_share = (fb_pop / total_pop) * 100



*Labels
label var cntry "Country code"
label var country "Country name"
label var fb_pop "Foreign-born population, 2014"
label var total_pop "Total population, 2014"
label var fb_share "Actual foreign-born population share, 2014"

format fb_pop total_pop %12.0fc
format fb_share %6.2f



*Checks
sort cntry

list cntry country fb_pop total_pop fb_share, clean

assert !missing(cntry)
assert !missing(fb_pop)
assert !missing(total_pop)
assert !missing(fb_share)

assert fb_pop > 0
assert total_pop > 0
assert fb_pop < total_pop
assert inrange(fb_share, 0, 100)

isid cntry

tab cntry
count
assert r(N) == 6



***Note

*Poland's Eurostat foreign-born population value may be marked as provisional in Eurostat metadata. The value is retained because it is the official published Eurostat figure for the ESS Round 7 reference period.



*Save cleaned Eurostat dataset
capture mkdir "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean"

save "/Users/mustafaideli/Desktop/Thesis_Folder/dta_clean/eurostat_fb_share_CEEC_2014.dta", replace
