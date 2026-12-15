* Jadelyn Lopez
* Sweden and Italy 

***********************************************************

clear all
set more off

* IMPORTANT NOTES FROM PDF BY SOLT ON SWIID9_7.DTA
* "gini_disp: Estimate of Gini index of inequality in equivalized (square root scale) household disposable (post-tax, post-transfer) income, using Luxembourg Income Study data as the standard.
* gini_mkt: Estimate of Gini index of inequality in equivalized (square root scale) household market (pre-tax, pre-transfer) income, using Luxembourg Income Study data as the standard.
* abs_red: Estimated absolute redistribution, the number of Gini-index points market-income inequality is reduced due to taxes and transfers: the difference between the gini_mkt and gini_disp
* rel_red: Estimated relative redistribution, the percentage reduction in market-income inequality due to taxes and transfers: the difference between the gini_mkt and gini_disp, divided by gini_mkt, multiplied by 100."

* opening dataset
use "swiid9_7.dta", clear

* Focusing on Italy and Sweden for this, so keeping gini information only on those countries
keep if inlist(country, "Italy", "Sweden")
bysort country (year): keep if year == year[_N]

generate cntry = ""
replace cntry = "IT" if country == "Italy"
replace cntry = "SE" if country == "Sweden"

save "swiid9_7_clean.dta", replace

* loading ESS data, focusing on only ESS round 11 and focusing only on Italy and Sweden, so keeping only that data
use "ESS1e06_7-ESS11e04_2.dta", clear

keep if essround == 11
keep if inlist(cntry, "IT", "SE")

* merging ESS 11 data with SWIID 9.7 data that is restricted to only Italy and Sweden
mi set wide
mi merge m:1 cntry using "swiid9_7_clean.dta", keep(match)

save "ess11_swiid_merged.dta", replace

* label variables in the merged data for clarity, and also to be able to see on my dofile what I am coding exactly
use "ess11_swiid_merged.dta", clear

label variable trstprl   "Trust in Country's Parliament (0-10)"
label variable trstplt   "Trust in Politicians (0-10)"
label variable trstprt   "Trust in Political Parties (0-10)"
label variable stfgov    "Satisfaction with National Government (0-10)"
label variable stfdem    "Satisfaction with Democracy (0-10)"
label variable stfhlth   "Healthcare Evaluation (0-10)"
label variable hinctnta  "Household Total Net Income Decile (1-10)"
label variable agea      "Age"
label variable eduyrs    "Years of Education"
label variable gini_mkt  "Market-Income Gini Index"
label variable gini_disp "Disposable-Income Gini Index"
label variable rel_red   "Relative Redistribution (%)"
label variable abs_red   "Absolute Redistribution"

* generating binary indicator variable, Italy = 1, Sweden = 0
generate italy = 0
replace italy = 1 if cntry == "IT"
label variable italy "Italy (1 = Italy, 0 = Sweden)"
label define country_lbl 0 "Sweden" 1 "Italy"
label values italy country_lbl
tab italy

generate female = (gndr == 2) if !missing(gndr)
label variable female "Female"
tab female

* going to compress 10-point income deciles and 0-10 trust/healthcare decile scales into 5 ordered categories
recode hinctnta (1/2 = 1 "Quintile 1 (Lowest)") (3/4 = 2 "Quintile 2") (5/6 = 3 "Quintile 3") ///
(7/8 = 4 "Quintile 4") (9/10 = 5 "Quintile 5 (Highest)"), gen(inc_quintile)
label variable inc_quintile "Household Income Quintile"

recode trstprl (0/1 = 1 "Very Low") (2/3 = 2 "Low") (4/6 = 3 "Moderate") ///
(7/8 = 4 "High") (9/10 = 5 "Very High"), gen(trust_5)
label variable trust_5 "Trust in Parliament (5-Point Scale)"

recode stfhlth (0/1 = 1 "Very Bad") (2/3 = 2 "Bad") (4/6 = 3 "Moderate") ///
               (7/8 = 4 "Good") (9/10 = 5 "Very Good"), gen(health_5)
label variable health_5 "Healthcare Evaluation (5-Point Scale)"

* saving final cleaned dataset for analysis
save "ess11_swiid_merged.dta", replace
