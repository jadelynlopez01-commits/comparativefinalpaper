* Jadelyn Lopez
* Sweden and Italy - Analysis & Poster Replication
***********************************************************
clear all
set more off

* load final cleaned dataset
use "ess11_swiid_merged.dta", clear

* have to include 1-5 categories for ologit-table
* need a predicted probability graph for each outcome of the y
* need to show how income is related to parliamentary trust for each level

* when running interaction, care about the statistical significance of the interaction terms
* when having interaction term, base term does not have the same meaning anymore

* here am looking over data and checking values to see if everything I want for analysis is included
describe trust_5 health_5 inc_quintile trstprl stfhlth hinctnta agea female eduyrs italy

* checking data again
summarize trust_5 health_5 inc_quintile trstprl stfhlth hinctnta agea female eduyrs italy

* looking over in a table
tab1 italy trust_5 health_5 inc_quintile

* check sample sizes for Research Design section of my paper for all variables with information on Sweden and Italy before starting analysis (n = )
* for paper and presentation (descriptive statistics)
tab italy trust_5, row
tab italy health_5, row

tab italy if !missing(trust_5, health_5, inc_quintile, agea, female, eduyrs)
* note for writing, n = 2,961

************************************************************************
* ORDERED LOGIT MODELS
************************************************************************

* running ordered logit for model 1 in paper (provides data for H1 & H2)
* dependent variable (trust_5) is parliamentary trust on 5-point scale (collapsed from 0-10 trstprl)
* controls (c.) are c.agea (age in years), i.female (binary gender), and c.eduyrs (years of education)
ologit trust_5 i.inc_quintile i.italy c.agea i.female c.eduyrs

* est store to save model for later
estimates store m1_trust_base

* running ordered logit for model 2 in paper (testing H3)
* including income x country interaction term on parliamentary trust
* tests whether the positive relationship between household income and political trust is different in Italy in comparison to Sweden
ologit trust_5 i.inc_quintile##i.italy c.agea i.female c.eduyrs

* est store to save model for later
estimates store m2_trust_int

* new model: model 3 (healthcare baseline model, results for H2)
ologit health_5 i.inc_quintile i.italy c.agea i.female c.eduyrs

* est store to save model for later
estimates store m3_health_base

* new model: model 4, looking at healthcare evaluations (looking at both baseline and interaction healthcare evaluations)
* dependent variable here is switched to health_5 (collapsed from 0-10 stfhlth evaluation of national health services)
* testing whether household income creates steeper gap in healthcare evaluations in Italy's mixed system (where 1/4 have private insurance) in comparison to Sweden (7% have private insurance)
ologit health_5 i.inc_quintile##i.italy c.agea i.female c.eduyrs

* est store to save model for later
estimates store m4_health_int

* exploratory gender extension: women and men subsamples for healthcare evaluation
ologit health_5 i.inc_quintile##i.italy c.agea c.eduyrs if female == 1
estimates store m5_health_women

ologit health_5 i.inc_quintile##i.italy c.agea c.eduyrs if female == 0
estimates store m6_health_men

* here doing regression table
* combining stored ologit models into a single table regression
* star levels (* 0.10 ** 0.05), for p < 0.10 and p < 0.05
* labels are full descriptives indicating what relationships are being evaluated
estout m1_trust_base m2_trust_int m3_health_base m4_health_int m5_health_women m6_health_men using "lopez-ologit-table.txt", replace ///
	cells(b(fmt(3) star) se(par)) ///
	starlevels(* 0.10 ** 0.05) ///
	nobaselevels ///
	drop(cut*) ///
	label ///
	stats(N ll r2_p, fmt(0 2 3) labels("Observations" "Log Likelihood" "Pseudo R2")) ///
	mlabel("Trust (Base)" "Trust (Int.)" "Health (Base)" "Health (Int.)" "Health (Women)" "Health (Men)") ///
	collabels(none) eqlabels("", none)

************************************************************************
* VISUALS
************************************************************************

* figure 1: macrolevel market v. disposable gini (SWIID 9.7)
* preserve protects individual level ESS dataset while collapsing to country-level means
preserve

* average across gini index (gini market and gini disposable income) in SWIID
egen mkt_mean  = rowmean(*_gini_mkt)
egen disp_mean = rowmean(*_gini_disp)

* collapsing dataset to one row per country for visualization (Sweden v. Italy)
collapse (mean) mkt_mean disp_mean, by(italy)

* plot using bar chart comparing market gini to disposable income gini inequality
graph bar mkt_mean disp_mean, over(italy) scheme(s1color) ///
	bar(1, color(navy)) ///
	bar(2, color(gold*1.2)) ///
	blabel(bar, format(%4.1f)) ///
	ytitle("Gini Index (0-100 Scale)") ///
	ylabel(0(10)60, angle(horizontal) labsize(small)) ///
	legend(position(6) rows(1) label(1 "Market-Income Gini") label(2 "Disposable-Income Gini")) ///
	title("Market vs. Disposable Income Inequality in Sweden and Italy", size(medium)) ///
	name(fig1_ginis, replace)
graph export "lopez-fig1-ginis.png", replace
restore


* figure 2: predicted probability of healthcare evaluation across all 5 categories (model 4)
* only make graphs of statistically significant results (m4_health_int has significant interaction terms)
* restore model 4 healthcare interaction estimates
estimates restore m4_health_int

* outcome 1: very bad (0-1)
margins italy, at(inc_quintile=(1(1)5) (mean) agea female eduyrs) predict(outcome(1))
marginsplot, scheme(s1color) ///
	plotopts(msize(vsmall)) ///
	plot1opts(lcolor(navy) mcolor(navy) msymbol(circle) lpattern(solid)) ///
	ci1opts(color(navy%25) lwidth(none)) ///
	plot2opts(lcolor(gold*1.2) mcolor(gold*1.2) msymbol(triangle) lpattern(dash)) ///
	ci2opts(color(gold%30) lwidth(none)) ///
	recastci(rarea) ///
	xtitle("Household Income Quintile (1 = Lowest, 5 = Highest)") ///
	ytitle("Pr(Very Bad Healthcare Evaluation)") ///
	xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", labsize(small)) ///
	ylabel(, angle(horizontal) labsize(small)) ///
	legend(ring(0) bplacement(12) rows(1) order(3 "Sweden" 4 "Italy")) ///
	title("Predicted Probability of Very Bad Healthcare Evaluation (0-1)", size(medium)) ///
	name(fig2_health_out1, replace)
graph export "lopez-fig2-health-out1.png", replace

* outcome 2: bad (2-3)
margins italy, at(inc_quintile=(1(1)5) (mean) agea female eduyrs) predict(outcome(2))
marginsplot, scheme(s1color) ///
	plotopts(msize(vsmall)) ///
	plot1opts(lcolor(navy) mcolor(navy) msymbol(circle) lpattern(solid)) ///
	ci1opts(color(navy%25) lwidth(none)) ///
	plot2opts(lcolor(gold*1.2) mcolor(gold*1.2) msymbol(triangle) lpattern(dash)) ///
	ci2opts(color(gold%30) lwidth(none)) ///
	recastci(rarea) ///
	xtitle("Household Income Quintile (1 = Lowest, 5 = Highest)") ///
	ytitle("Pr(Bad Healthcare Evaluation)") ///
	xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", labsize(small)) ///
	ylabel(, angle(horizontal) labsize(small)) ///
	legend(ring(0) bplacement(12) rows(1) order(3 "Sweden" 4 "Italy")) ///
	title("Predicted Probability of Bad Healthcare Evaluation (2-3)", size(medium)) ///
	name(fig2_health_out2, replace)
graph export "lopez-fig2-health-out2.png", replace

* outcome 3: moderate (4-6)
margins italy, at(inc_quintile=(1(1)5) (mean) agea female eduyrs) predict(outcome(3))
marginsplot, scheme(s1color) ///
	plotopts(msize(vsmall)) ///
	plot1opts(lcolor(navy) mcolor(navy) msymbol(circle) lpattern(solid)) ///
	ci1opts(color(navy%25) lwidth(none)) ///
	plot2opts(lcolor(gold*1.2) mcolor(gold*1.2) msymbol(triangle) lpattern(dash)) ///
	ci2opts(color(gold%30) lwidth(none)) ///
	recastci(rarea) ///
	xtitle("Household Income Quintile (1 = Lowest, 5 = Highest)") ///
	ytitle("Pr(Moderate Healthcare Evaluation)") ///
	xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", labsize(small)) ///
	ylabel(, angle(horizontal) labsize(small)) ///
	legend(ring(0) bplacement(12) rows(1) order(3 "Sweden" 4 "Italy")) ///
	title("Predicted Probability of Moderate Healthcare Evaluation (4-6)", size(medium)) ///
	name(fig2_health_out3, replace)
graph export "lopez-fig2-health-out3.png", replace

* outcome 4: good (7-8)
margins italy, at(inc_quintile=(1(1)5) (mean) agea female eduyrs) predict(outcome(4))
marginsplot, scheme(s1color) ///
	plotopts(msize(vsmall)) ///
	plot1opts(lcolor(navy) mcolor(navy) msymbol(circle) lpattern(solid)) ///
	ci1opts(color(navy%25) lwidth(none)) ///
	plot2opts(lcolor(gold*1.2) mcolor(gold*1.2) msymbol(triangle) lpattern(dash)) ///
	ci2opts(color(gold%30) lwidth(none)) ///
	recastci(rarea) ///
	xtitle("Household Income Quintile (1 = Lowest, 5 = Highest)") ///
	ytitle("Pr(Good Healthcare Evaluation)") ///
	xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", labsize(small)) ///
	ylabel(, angle(horizontal) labsize(small)) ///
	legend(ring(0) bplacement(12) rows(1) order(3 "Sweden" 4 "Italy")) ///
	title("Predicted Probability of Good Healthcare Evaluation (7-8)", size(medium)) ///
	name(fig2_health_out4, replace)
graph export "lopez-fig2-health-out4.png", replace

* outcome 5: very good (9-10)
margins italy, at(inc_quintile=(1(1)5) (mean) agea female eduyrs) predict(outcome(5))
marginsplot, scheme(s1color) ///
	plotopts(msize(vsmall)) ///
	plot1opts(lcolor(navy) mcolor(navy) msymbol(circle) lpattern(solid)) ///
	ci1opts(color(navy%25) lwidth(none)) ///
	plot2opts(lcolor(gold*1.2) mcolor(gold*1.2) msymbol(triangle) lpattern(dash)) ///
	ci2opts(color(gold%30) lwidth(none)) ///
	recastci(rarea) ///
	xtitle("Household Income Quintile (1 = Lowest, 5 = Highest)") ///
	ytitle("Pr(Very Good Healthcare Evaluation)") ///
	xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", labsize(small)) ///
	ylabel(, angle(horizontal) labsize(small)) ///
	legend(ring(0) bplacement(12) rows(1) order(3 "Sweden" 4 "Italy")) ///
	title("Predicted Probability of Very Good Healthcare Evaluation (9-10)", size(medium)) ///
	name(fig2_health_out5, replace)
graph export "lopez-fig2-health-out5.png", replace


* figure 3: exploratory gender extension (women vs. men subsamples for good healthcare evaluation, outcome 4)

* women subsample
estimates restore m5_health_women
margins italy, at(inc_quintile=(1(1)5) (mean) agea eduyrs) predict(outcome(4))
marginsplot, scheme(s1color) ///
	plotopts(msize(vsmall)) ///
	plot1opts(lcolor(navy) mcolor(navy) msymbol(circle) lpattern(solid)) ///
	ci1opts(color(navy%25) lwidth(none)) ///
	plot2opts(lcolor(gold*1.2) mcolor(gold*1.2) msymbol(triangle) lpattern(dash)) ///
	ci2opts(color(gold%30) lwidth(none)) ///
	recastci(rarea) ///
	xtitle("Household Income Quintile (1 = Lowest, 5 = Highest)") ///
	ytitle("Pr(Good Healthcare Evaluation)") ///
	xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", labsize(small)) ///
	ylabel(, angle(horizontal) labsize(small)) ///
	legend(ring(0) bplacement(12) rows(1) order(3 "Sweden" 4 "Italy")) ///
	title("Women: Good Healthcare Evaluation Across Income (7-8)", size(medium)) ///
	name(fig3_health_women, replace)
graph export "lopez-fig3-health-women.png", replace

* men subsample
estimates restore m6_health_men
margins italy, at(inc_quintile=(1(1)5) (mean) agea eduyrs) predict(outcome(4))
marginsplot, scheme(s1color) ///
	plotopts(msize(vsmall)) ///
	plot1opts(lcolor(navy) mcolor(navy) msymbol(circle) lpattern(solid)) ///
	ci1opts(color(navy%25) lwidth(none)) ///
	plot2opts(lcolor(gold*1.2) mcolor(gold*1.2) msymbol(triangle) lpattern(dash)) ///
	ci2opts(color(gold%30) lwidth(none)) ///
	recastci(rarea) ///
	xtitle("Household Income Quintile (1 = Lowest, 5 = Highest)") ///
	ytitle("Pr(Good Healthcare Evaluation)") ///
	xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", labsize(small)) ///
	ylabel(, angle(horizontal) labsize(small)) ///
	legend(ring(0) bplacement(12) rows(1) order(3 "Sweden" 4 "Italy")) ///
	title("Men: Good Healthcare Evaluation Across Income (7-8)", size(medium)) ///
	name(fig3_health_men, replace)
graph export "lopez-fig3-health-men.png", replace


* with ologit, make a predicted probability graph for 1-2 category, for 3-4 category, for 5-6, 7-8, 9-10
* include in final presentation

* for presentation (no tables)
estimates restore m2_trust_int

margins italy, at(inc_quintile=(1(1)5) (mean) agea eduyrs female=0) predict(outcome(4))

marginsplot, scheme(s1color) ///
    plot1opts(lcolor(navy) mcolor(navy) msymbol(circle)) ///
    plot2opts(lcolor(gold) mcolor(gold) msymbol(square)) ///
    recastci(rarea) ///
    ci1opts(color(navy%25) lwidth(none)) ///
    ci2opts(color(gold%30) lwidth(none)) ///
    xlabel(1 "Q1 (Lowest)" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5 (Highest)") ///
    ylabel(#5, grid angle(0)) ///
    xtitle("Household Income Quintile") ///
    ytitle("Predicted Probability of Trusting Parliament") ///
    title("Parliamentary Trust Across Income: Sweden vs. Italy") ///
    legend(order(3 "Sweden" 4 "Italy") position(6) rows(1))

graph export "lopez-fig-trust-margins.png", replace


************** need to plot coefficients of italy (comp06plotcoeffcients)
preserve
clear
set obs 8

generate quintile = ceil(_n/2) + 1     // income quintile (2 = Q2, 3 = Q3, 4 = Q4, 5 = Q5)
generate italy    = mod(_n-1, 2)       // country indicator (0 = sweden, 1 = italy)
generate bhat     = .                  // point estimate of conditional log-odds coefficient
generate bhat_lo  = .                  // lower bound of 95% confidence interval
generate bhat_hi  = .                  // upper bound of 95% confidence interval

* here are establishing quintiles
forvalues q = 2/5 {

    * sweden (italy = 0)
    estimates restore m4_health_int
    nlcom _b[`q'.inc_quintile], post

    local row_swe = (`q'-2)*2 + 1
    replace bhat    = _b[_nl_1]     in `row_swe'
    replace bhat_hi = r(table)[5,1] in `row_swe'
    replace bhat_lo = r(table)[6,1] in `row_swe'

    * italy (italy = 1)
    estimates restore m4_health_int
    nlcom _b[`q'.inc_quintile] + _b[`q'.inc_quintile#1.italy], post

    local row_ita = (`q'-2)*2 + 2
    replace bhat    = _b[_nl_1]     in `row_ita'
    replace bhat_hi = r(table)[5,1] in `row_ita'
    replace bhat_lo = r(table)[6,1] in `row_ita'
}

* sweden left italy right
generate xpos = quintile - 0.2 if italy == 0
replace  xpos = quintile + 0.2 if italy == 1

* log-odds coefficients
twoway rspike bhat_lo bhat_hi xpos if italy == 0, scheme(s1color) lcolor(navy) lwidth(medthick) ///
 || scatter bhat xpos if italy == 0, mcolor(navy) msymbol(O) msize(medlarge) ///
 || rspike bhat_lo bhat_hi xpos if italy == 1, lcolor(gold) lwidth(medthick) ///
 || scatter bhat xpos if italy == 1, mcolor(gold) msymbol(T) msize(medlarge) ///
    yline(0, lpattern(dash) lcolor(gs8)) ///
    xlabel(2 "Q2 vs. Q1" 3 "Q3 vs. Q1" 4 "Q4 vs. Q1" 5 "Q5 vs. Q1") ///
    xscale(range(1.5 5.5)) ///
    ylabel(#5, grid angle(0)) ///
    xtitle("Household Income Quintile (Reference = Q1 Lowest)") ///
    ytitle("Conditional Ordered Logit Coefficient (Log-Odds)") ///
    title("Income Effects on Healthcare Evaluations: Sweden vs. Italy") ///
    legend(order(2 "Sweden" 4 "Italy") position(6) rows(1))

graph export "lopez-fig-coef-italy.png", replace
restore
