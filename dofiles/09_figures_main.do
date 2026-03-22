/*******************************************************************************
 09_figures_main.do
 AEJ-style main and appendix figures for YPGS Paper 1
 Aligned with 08_tables_main.do

 PURPOSE
   - Produce publication-quality figures aligned with the final tables
   - Use AEJ-style clean monochrome graphics
   - Keep estimands and samples consistent with 08_tables_main.do

 OUTPUT
   Main text
     Figure_1_participation_prevalence.pdf
     Figure_2_participation_AMEs.pdf
     Figure_3_harm_unadjusted_means.pdf
     Figure_4_harm_adjusted_effects.pdf

   Appendix
     Figure_A1_mi_participation.pdf
     Figure_A2_mi_harm.pdf

 NOTES
   - No loops
   - No user-written graph packages
   - Main participation figure uses complete-case AMEs, matching Table 2
   - MI robustness figures use MI coefficients, matching Tables A2 and A3
*******************************************************************************/

version 18.0
clear all
set more off

capture log close
*log using "${log}/09_figures_main.log", replace text

*===============================================================================
* 0. Housekeeping and graph style
*===============================================================================

capture mkdir "fig"

set scheme s2mono

graph set window fontface "Arial Narrow"
graph set print fontface  "Arial Narrow"

local f_title      "medium"
local f_subtitle   "small"
local f_axis       "small"
local f_tick       "small"
local f_note       "vsmall"
local f_markerlab  "small"

local lw_thin      "medthin"
local lw_med       "medium"

local ms_main      "small"
local ms_alt       "small"

*===============================================================================
* 1. Verify core files
*===============================================================================

capture confirm file "${processed}/ypgs_2022_2024_common_analysis.dta"
if _rc != 0 {
    di as error "File not found: ${processed}/ypgs_2022_2024_common_analysis.dta"
    exit 601
}

capture confirm file "${processed}/ypgs_2022_2024_pooled.dta"
if _rc != 0 {
    di as error "File not found: ${processed}/ypgs_2022_2024_pooled.dta"
    exit 601
}

*===============================================================================
* PART I. FIGURE 1. PARTICIPATION PREVALENCE BY GAMBLING TYPE
* Complete-case participation sample
*===============================================================================

use "${processed}/ypgs_2022_2024_common_analysis.dta", clear

keep if samp_rq1 == 1

assert problem1 == 1
assert !missing(g1_any, g2_any, g3_any)

quietly mean g1_any g2_any g3_any
matrix M = e(b)
matrix V = e(V)

clear
set obs 3

generate byte order = _n
generate str20 group = ""
replace group = "Arcade"          in 1
replace group = "Informal"        in 2
replace group = "Age-restricted"  in 3

generate mean = .
generate lb   = .
generate ub   = .

replace mean = M[1,1] in 1
replace mean = M[1,2] in 2
replace mean = M[1,3] in 3

replace lb = mean - 1.96*sqrt(V[1,1]) in 1
replace lb = mean - 1.96*sqrt(V[2,2]) in 2
replace lb = mean - 1.96*sqrt(V[3,3]) in 3

replace ub = mean + 1.96*sqrt(V[1,1]) in 1
replace ub = mean + 1.96*sqrt(V[2,2]) in 2
replace ub = mean + 1.96*sqrt(V[3,3]) in 3

generate mean_pct = 100*mean
generate lb_pct   = 100*lb
generate ub_pct   = 100*ub

twoway ///
    (rcap lb_pct ub_pct order, lwidth(`lw_med') lcolor(black)) ///
    (scatter mean_pct order, msymbol(D) msize(`ms_main') mcolor(black) ///
        mlabel(mean_pct) mlabposition(12) mlabformat(%4.1f) mlabsize(`f_markerlab') mlabcolor(black)) ///
    , ///
    xlabel(1 "Arcade" 2 "Informal" 3 "Age-restricted", labsize(`f_tick')) ///
    ylabel(0(10)60, labsize(`f_tick') angle(0) format(%2.0f)) ///
    xtitle("") ///
    ytitle("Prevalence (%)", size(`f_axis')) ///
    title("Participation prevalence by gambling type", size(`f_title')) ///
    subtitle("Complete-case participation sample, 95% confidence intervals", size(`f_subtitle')) ///
    legend(off) ///
    xscale(range(0.5 3.5)) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    yline(0, lcolor(gs10) lpattern(solid) lwidth(vthin)) ///
    name(fig1_participation, replace)

graph export "fig/Figure_1_participation_prevalence.pdf", replace

*===============================================================================
* PART II. FIGURE 2. ADJUSTED AMEs FROM PARTICIPATION MODELS
* Complete-case AMEs, aligned with Table 2 Panel A
*===============================================================================

use "${processed}/ypgs_2022_2024_common_analysis.dta", clear

keep if samp_rq1 == 1

assert problem1 == 1
assert !missing(g1_any, g2_any, g3_any)
assert !missing(Exactage, gender, Ethnicity, imd, famgam_yes, adultcaresx)
assert !missing(Motive1, Motive2, Motive3, Motive4, Motive5)
assert !missing(survey_year, school_cluster, w_rq1)
assert w_rq1 > 0

quietly probit g1_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_rq1], vce(cluster school_cluster)

quietly margins, dydx(1.Motive1 1.Motive2 1.Motive3 1.Motive4 1.Motive5 ///
                     1.famgam_yes 2.gender) post
matrix B1 = e(b)
matrix V1 = e(V)

quietly probit g2_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_rq1], vce(cluster school_cluster)

quietly margins, dydx(1.Motive1 1.Motive2 1.Motive3 1.Motive4 1.Motive5 ///
                     1.famgam_yes 2.gender) post
matrix B2 = e(b)
matrix V2 = e(V)

quietly probit g3_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_rq1], vce(cluster school_cluster)

quietly margins, dydx(1.Motive1 1.Motive2 1.Motive3 1.Motive4 1.Motive5 ///
                     1.famgam_yes 2.gender) post
matrix B3 = e(b)
matrix V3 = e(V)

clear
set obs 21

generate byte xpos = _n
generate str28 covar = ""
generate str18 outcome = ""
generate ame = .
generate lb  = .
generate ub  = .

replace covar = "Monetary motive"          in 1
replace covar = "Entertainment motive"     in 2
replace covar = "Loneliness motive"        in 3
replace covar = "Cognitive motive"         in 4
replace covar = "Boredom motive"           in 5
replace covar = "Family gambling exposure" in 6
replace covar = "Girl/female"              in 7

replace covar = "Monetary motive"          in 8
replace covar = "Entertainment motive"     in 9
replace covar = "Loneliness motive"        in 10
replace covar = "Cognitive motive"         in 11
replace covar = "Boredom motive"           in 12
replace covar = "Family gambling exposure" in 13
replace covar = "Girl/female"              in 14

replace covar = "Monetary motive"          in 15
replace covar = "Entertainment motive"     in 16
replace covar = "Loneliness motive"        in 17
replace covar = "Cognitive motive"         in 18
replace covar = "Boredom motive"           in 19
replace covar = "Family gambling exposure" in 20
replace covar = "Girl/female"              in 21

replace outcome = "Arcade"         in 1/7
replace outcome = "Informal"       in 8/14
replace outcome = "Age-restricted" in 15/21

replace ame = B1[1,1] in 1
replace ame = B1[1,2] in 2
replace ame = B1[1,3] in 3
replace ame = B1[1,4] in 4
replace ame = B1[1,5] in 5
replace ame = B1[1,6] in 6
replace ame = B1[1,7] in 7

replace ame = B2[1,1] in 8
replace ame = B2[1,2] in 9
replace ame = B2[1,3] in 10
replace ame = B2[1,4] in 11
replace ame = B2[1,5] in 12
replace ame = B2[1,6] in 13
replace ame = B2[1,7] in 14

replace ame = B3[1,1] in 15
replace ame = B3[1,2] in 16
replace ame = B3[1,3] in 17
replace ame = B3[1,4] in 18
replace ame = B3[1,5] in 19
replace ame = B3[1,6] in 20
replace ame = B3[1,7] in 21

replace lb = ame - 1.96*sqrt(V1[1,1]) in 1
replace lb = ame - 1.96*sqrt(V1[2,2]) in 2
replace lb = ame - 1.96*sqrt(V1[3,3]) in 3
replace lb = ame - 1.96*sqrt(V1[4,4]) in 4
replace lb = ame - 1.96*sqrt(V1[5,5]) in 5
replace lb = ame - 1.96*sqrt(V1[6,6]) in 6
replace lb = ame - 1.96*sqrt(V1[7,7]) in 7

replace lb = ame - 1.96*sqrt(V2[1,1]) in 8
replace lb = ame - 1.96*sqrt(V2[2,2]) in 9
replace lb = ame - 1.96*sqrt(V2[3,3]) in 10
replace lb = ame - 1.96*sqrt(V2[4,4]) in 11
replace lb = ame - 1.96*sqrt(V2[5,5]) in 12
replace lb = ame - 1.96*sqrt(V2[6,6]) in 13
replace lb = ame - 1.96*sqrt(V2[7,7]) in 14

replace lb = ame - 1.96*sqrt(V3[1,1]) in 15
replace lb = ame - 1.96*sqrt(V3[2,2]) in 16
replace lb = ame - 1.96*sqrt(V3[3,3]) in 17
replace lb = ame - 1.96*sqrt(V3[4,4]) in 18
replace lb = ame - 1.96*sqrt(V3[5,5]) in 19
replace lb = ame - 1.96*sqrt(V3[6,6]) in 20
replace lb = ame - 1.96*sqrt(V3[7,7]) in 21

replace ub = ame + 1.96*sqrt(V1[1,1]) in 1
replace ub = ame + 1.96*sqrt(V1[2,2]) in 2
replace ub = ame + 1.96*sqrt(V1[3,3]) in 3
replace ub = ame + 1.96*sqrt(V1[4,4]) in 4
replace ub = ame + 1.96*sqrt(V1[5,5]) in 5
replace ub = ame + 1.96*sqrt(V1[6,6]) in 6
replace ub = ame + 1.96*sqrt(V1[7,7]) in 7

replace ub = ame + 1.96*sqrt(V2[1,1]) in 8
replace ub = ame + 1.96*sqrt(V2[2,2]) in 9
replace ub = ame + 1.96*sqrt(V2[3,3]) in 10
replace ub = ame + 1.96*sqrt(V2[4,4]) in 11
replace ub = ame + 1.96*sqrt(V2[5,5]) in 12
replace ub = ame + 1.96*sqrt(V2[6,6]) in 13
replace ub = ame + 1.96*sqrt(V2[7,7]) in 14

replace ub = ame + 1.96*sqrt(V3[1,1]) in 15
replace ub = ame + 1.96*sqrt(V3[2,2]) in 16
replace ub = ame + 1.96*sqrt(V3[3,3]) in 17
replace ub = ame + 1.96*sqrt(V3[4,4]) in 18
replace ub = ame + 1.96*sqrt(V3[5,5]) in 19
replace ub = ame + 1.96*sqrt(V3[6,6]) in 20
replace ub = ame + 1.96*sqrt(V3[7,7]) in 21

encode covar, gen(covar_id)

twoway ///
    (rcap lb ub covar_id if outcome=="Arcade", horizontal lwidth(`lw_med') lcolor(black)) ///
    (scatter covar_id ame if outcome=="Arcade", msymbol(D) msize(`ms_main') mcolor(black)) ///
    , ///
    yscale(reverse) ///
    ylabel(1(1)7, valuelabel labsize(`f_tick') angle(0)) ///
    xlabel(-0.20(0.10)0.20, labsize(`f_tick') format(%4.2f)) ///
    xline(0, lcolor(gs8) lpattern(solid) lwidth(vthin)) ///
    xtitle("Average marginal effect", size(`f_axis')) ///
    ytitle("") ///
    title("Arcade gambling", size(`f_title')) ///
    subtitle("Complete-case AMEs, 95% confidence intervals", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(g_arcade, replace)

twoway ///
    (rcap lb ub covar_id if outcome=="Informal", horizontal lwidth(`lw_med') lcolor(black)) ///
    (scatter covar_id ame if outcome=="Informal", msymbol(D) msize(`ms_main') mcolor(black)) ///
    , ///
    yscale(reverse) ///
    ylabel(1(1)7, valuelabel labsize(`f_tick') angle(0)) ///
    xlabel(-0.20(0.10)0.20, labsize(`f_tick') format(%4.2f)) ///
    xline(0, lcolor(gs8) lpattern(solid) lwidth(vthin)) ///
    xtitle("Average marginal effect", size(`f_axis')) ///
    ytitle("") ///
    title("Informal gambling", size(`f_title')) ///
    subtitle("Complete-case AMEs, 95% confidence intervals", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(g_informal, replace)

twoway ///
    (rcap lb ub covar_id if outcome=="Age-restricted", horizontal lwidth(`lw_med') lcolor(black)) ///
    (scatter covar_id ame if outcome=="Age-restricted", msymbol(D) msize(`ms_main') mcolor(black)) ///
    , ///
    yscale(reverse) ///
    ylabel(1(1)7, valuelabel labsize(`f_tick') angle(0)) ///
    xlabel(-0.20(0.10)0.20, labsize(`f_tick') format(%4.2f)) ///
    xline(0, lcolor(gs8) lpattern(solid) lwidth(vthin)) ///
    xtitle("Average marginal effect", size(`f_axis')) ///
    ytitle("") ///
    title("Age-restricted gambling", size(`f_title')) ///
    subtitle("Complete-case AMEs, 95% confidence intervals", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(g_regulated, replace)

graph combine g_arcade g_informal g_regulated, cols(3) ///
    imargin(vsmall) ///
    graphregion(color(white) margin(medium)) ///
    name(fig2_ame, replace)

graph export "fig/Figure_2_participation_AMEs.pdf", replace

*===============================================================================
* PART III. FIGURE 3. UNADJUSTED DSM HARM BY GAMBLING TYPE
* Descriptive companion figure
*===============================================================================

use "${processed}/ypgs_2022_2024_common_analysis.dta", clear

keep if samp_main == 1

assert problem1 == 1
assert !missing(dsm_total, g1_any, g2_any, g3_any)

preserve
quietly mean dsm_total, over(g1_any)
matrix A1 = e(b)
matrix AV1 = e(V)

clear
set obs 2
generate byte x = _n
generate mean = .
generate lb = .
generate ub = .
generate str8 status = ""
replace status = "No"  in 1
replace status = "Yes" in 2

replace mean = A1[1,1] in 1
replace mean = A1[1,2] in 2
replace lb   = mean - 1.96*sqrt(AV1[1,1]) in 1
replace lb   = mean - 1.96*sqrt(AV1[2,2]) in 2
replace ub   = mean + 1.96*sqrt(AV1[1,1]) in 1
replace ub   = mean + 1.96*sqrt(AV1[2,2]) in 2

twoway ///
    (rcap lb ub x, lwidth(`lw_med') lcolor(black)) ///
    (scatter mean x, msymbol(D) msize(`ms_main') mcolor(black) ///
        mlabel(mean) mlabposition(12) mlabformat(%4.2f) mlabsize(`f_markerlab') mlabcolor(black)) ///
    , ///
    xlabel(1 "No" 2 "Yes", labsize(`f_tick')) ///
    ylabel(0(1)4, labsize(`f_tick') angle(0) format(%2.0f)) ///
    xtitle("Arcade gambling", size(`f_axis')) ///
    ytitle("Mean DSM-IV-MR-J score", size(`f_axis')) ///
    title("Arcade gambling and DSM harm", size(`f_title')) ///
    subtitle("Unadjusted means, 95% confidence intervals", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(g_harm1, replace)
restore

preserve
quietly mean dsm_total, over(g2_any)
matrix A2 = e(b)
matrix AV2 = e(V)

clear
set obs 2
generate byte x = _n
generate mean = .
generate lb = .
generate ub = .
generate str8 status = ""
replace status = "No"  in 1
replace status = "Yes" in 2

replace mean = A2[1,1] in 1
replace mean = A2[1,2] in 2
replace lb   = mean - 1.96*sqrt(AV2[1,1]) in 1
replace lb   = mean - 1.96*sqrt(AV2[2,2]) in 2
replace ub   = mean + 1.96*sqrt(AV2[1,1]) in 1
replace ub   = mean + 1.96*sqrt(AV2[2,2]) in 2

twoway ///
    (rcap lb ub x, lwidth(`lw_med') lcolor(black)) ///
    (scatter mean x, msymbol(D) msize(`ms_main') mcolor(black) ///
        mlabel(mean) mlabposition(12) mlabformat(%4.2f) mlabsize(`f_markerlab') mlabcolor(black)) ///
    , ///
    xlabel(1 "No" 2 "Yes", labsize(`f_tick')) ///
    ylabel(0(1)4, labsize(`f_tick') angle(0) format(%2.0f)) ///
    xtitle("Informal gambling", size(`f_axis')) ///
    ytitle("Mean DSM-IV-MR-J score", size(`f_axis')) ///
    title("Informal gambling and DSM harm", size(`f_title')) ///
    subtitle("Unadjusted means, 95% confidence intervals", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(g_harm2, replace)
restore

preserve
quietly mean dsm_total, over(g3_any)
matrix A3 = e(b)
matrix AV3 = e(V)

clear
set obs 2
generate byte x = _n
generate mean = .
generate lb = .
generate ub = .
generate str8 status = ""
replace status = "No"  in 1
replace status = "Yes" in 2

replace mean = A3[1,1] in 1
replace mean = A3[1,2] in 2
replace lb   = mean - 1.96*sqrt(AV3[1,1]) in 1
replace lb   = mean - 1.96*sqrt(AV3[2,2]) in 2
replace ub   = mean + 1.96*sqrt(AV3[1,1]) in 1
replace ub   = mean + 1.96*sqrt(AV3[2,2]) in 2

twoway ///
    (rcap lb ub x, lwidth(`lw_med') lcolor(black)) ///
    (scatter mean x, msymbol(D) msize(`ms_main') mcolor(black) ///
        mlabel(mean) mlabposition(12) mlabformat(%4.2f) mlabsize(`f_markerlab') mlabcolor(black)) ///
    , ///
    xlabel(1 "No" 2 "Yes", labsize(`f_tick')) ///
    ylabel(0(1)4, labsize(`f_tick') angle(0) format(%2.0f)) ///
    xtitle("Age-restricted gambling", size(`f_axis')) ///
    ytitle("Mean DSM-IV-MR-J score", size(`f_axis')) ///
    title("Age-restricted gambling and DSM harm", size(`f_title')) ///
    subtitle("Unadjusted means, 95% confidence intervals", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(g_harm3, replace)
restore

graph combine g_harm1 g_harm2 g_harm3, cols(3) ///
    imargin(vsmall) ///
    graphregion(color(white) margin(medium)) ///
    name(fig3_harm_means, replace)

graph export "fig/Figure_3_harm_unadjusted_means.pdf", replace

*===============================================================================
* PART IV. FIGURE 4. ADJUSTED DSM HARM ASSOCIATIONS
* Complete-case OLS and NB coefficients, aligned with Table 2 Panel B
*===============================================================================

use "${processed}/ypgs_2022_2024_common_analysis.dta", clear

keep if samp_main == 1

assert problem1 == 1
assert !missing(dsm_total)
assert !missing(g1_any, g2_any, g3_any)
assert !missing(Exactage, gender, Ethnicity, imd, famgam_yes, adultcaresx)
assert !missing(Motive1, Motive2, Motive3, Motive4, Motive5)
assert !missing(survey_year, school_cluster, w_main)
assert w_main > 0

quietly reg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_main], vce(cluster school_cluster)

matrix BO = e(b)
matrix VO = e(V)

quietly nbreg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_main], vce(cluster school_cluster)

matrix BN = e(b)
matrix VN = e(V)

clear
set obs 6

generate byte id = _n
generate str24 covar = ""
generate str10 model = ""
generate b  = .
generate lb = .
generate ub = .

replace covar = "Arcade gambling"         in 1
replace covar = "Informal gambling"       in 2
replace covar = "Age-restricted gambling" in 3
replace covar = "Arcade gambling"         in 4
replace covar = "Informal gambling"       in 5
replace covar = "Age-restricted gambling" in 6

replace model = "OLS" in 1/3
replace model = "NB"  in 4/6

replace b = BO[1,1] in 1
replace b = BO[1,2] in 2
replace b = BO[1,3] in 3
replace b = BN[1,1] in 4
replace b = BN[1,2] in 5
replace b = BN[1,3] in 6

replace lb = b - 1.96*sqrt(VO[1,1]) in 1
replace lb = b - 1.96*sqrt(VO[2,2]) in 2
replace lb = b - 1.96*sqrt(VO[3,3]) in 3
replace lb = b - 1.96*sqrt(VN[1,1]) in 4
replace lb = b - 1.96*sqrt(VN[2,2]) in 5
replace lb = b - 1.96*sqrt(VN[3,3]) in 6

replace ub = b + 1.96*sqrt(VO[1,1]) in 1
replace ub = b + 1.96*sqrt(VO[2,2]) in 2
replace ub = b + 1.96*sqrt(VO[3,3]) in 3
replace ub = b + 1.96*sqrt(VN[1,1]) in 4
replace ub = b + 1.96*sqrt(VN[2,2]) in 5
replace ub = b + 1.96*sqrt(VN[3,3]) in 6

encode covar, gen(covar_id)

twoway ///
    (rcap lb ub covar_id if model=="OLS", horizontal lwidth(`lw_med') lcolor(black)) ///
    (scatter covar_id b if model=="OLS", msymbol(D) msize(`ms_main') mcolor(black)) ///
    , ///
    yscale(reverse) ///
    ylabel(1(1)3, valuelabel labsize(`f_tick') angle(0)) ///
    xlabel(-0.50(0.25)1.00, labsize(`f_tick') format(%4.2f)) ///
    xline(0, lcolor(gs8) lpattern(solid) lwidth(vthin)) ///
    xtitle("Coefficient", size(`f_axis')) ///
    ytitle("") ///
    title("OLS: DSM harm", size(`f_title')) ///
    subtitle("Complete-case coefficients, 95% confidence intervals", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(g_harm_ols, replace)

twoway ///
    (rcap lb ub covar_id if model=="NB", horizontal lwidth(`lw_med') lcolor(black)) ///
    (scatter covar_id b if model=="NB", msymbol(D) msize(`ms_main') mcolor(black)) ///
    , ///
    yscale(reverse) ///
    ylabel(1(1)3, valuelabel labsize(`f_tick') angle(0)) ///
    xlabel(-0.50(0.25)1.00, labsize(`f_tick') format(%4.2f)) ///
    xline(0, lcolor(gs8) lpattern(solid) lwidth(vthin)) ///
    xtitle("Coefficient", size(`f_axis')) ///
    ytitle("") ///
    title("Negative binomial: DSM harm", size(`f_title')) ///
    subtitle("Complete-case coefficients, 95% confidence intervals", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(g_harm_nb, replace)

graph combine g_harm_ols g_harm_nb, cols(2) ///
    imargin(vsmall) ///
    graphregion(color(white) margin(medium)) ///
    name(fig4_harm_adjusted, replace)

graph export "fig/Figure_4_harm_adjusted_effects.pdf", replace

*===============================================================================
* PART V. FIGURE A1. MI PARTICIPATION ROBUSTNESS
* MI probit coefficients, aligned with Table A2
*===============================================================================

use "${processed}/ypgs_2022_2024_pooled.dta", clear

keep if inlist(survey_year, 2022, 2023, 2024)
keep if samp_common == 1

keep survey_year samp_common problem1 schoolid ///
     g1_any g2_any g3_any ///
     Exactage gender Ethnicity imd famgam adultcaresx ///
     Motive1 Motive2 Motive3 Motive4 Motive5 ///
     survey_weight_pool

capture label list LB_YN
if _rc != 0 {
    label define LB_YN 0 "No" 1 "Yes"
}

recode adultcaresx (6=.) (7=.) (8=.)
recode gender (3=.) (4=.) (5=.)
recode Ethnicity (6=.)

capture drop female
generate byte female = .
replace female = 1 if gender == 2
replace female = 0 if gender == 1

capture drop famgam_yes
generate byte famgam_yes = .
replace famgam_yes = 1 if famgam == 1
replace famgam_yes = 0 if famgam == 2

capture drop school_cluster __school_cluster
generate long school_cluster = .
egen long __school_cluster = group(survey_year schoolid)
replace school_cluster = __school_cluster if !missing(schoolid)
drop __school_cluster

capture drop mi_rq1
generate byte mi_rq1 = (problem1 == 1) ///
    & !missing(g1_any, g2_any, g3_any) ///
    & !missing(Motive1, Motive2, Motive3, Motive4, Motive5) ///
    & !missing(Exactage, survey_year, survey_weight_pool, school_cluster)

bysort survey_year: egen double sum_wp_mi_rq1 = total(survey_weight_pool) if mi_rq1 == 1

capture drop w_mi_rq1
generate double w_mi_rq1 = .
replace w_mi_rq1 = survey_weight_pool / sum_wp_mi_rq1 * (1/3) if mi_rq1 == 1
drop sum_wp_mi_rq1

keep if mi_rq1 == 1

mi set mlong
mi register imputed female Ethnicity famgam_yes adultcaresx
mi register regular survey_year schoolid school_cluster ///
    problem1 g1_any g2_any g3_any ///
    Exactage imd ///
    Motive1 Motive2 Motive3 Motive4 Motive5 ///
    survey_weight_pool w_mi_rq1 mi_rq1

mi impute chained ///
    (logit,  augment) female ///
    (mlogit, augment) Ethnicity ///
    (logit,  augment) famgam_yes ///
    (mlogit, augment) adultcaresx ///
    = Exactage i.imd i.survey_year ///
      i.g1_any i.g2_any i.g3_any ///
      i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5, ///
      add(20) rseed(20260319) burnin(10) dots

quietly mi estimate, dots vceok post: ///
    probit g1_any c.Exactage i.female i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_mi_rq1], vce(cluster school_cluster)
matrix MB1 = e(b)
matrix MV1 = e(V)

quietly mi estimate, dots vceok post: ///
    probit g2_any c.Exactage i.female i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_mi_rq1], vce(cluster school_cluster)
matrix MB2 = e(b)
matrix MV2 = e(V)

quietly mi estimate, dots vceok post: ///
    probit g3_any c.Exactage i.female i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_mi_rq1], vce(cluster school_cluster)
matrix MB3 = e(b)
matrix MV3 = e(V)

clear
set obs 9

generate byte id = _n
generate str24 covar = ""
generate str18 outcome = ""
generate b  = .
generate lb = .
generate ub = .

replace covar = "Monetary motive"          in 1
replace covar = "Family gambling exposure" in 2
replace covar = "Girl/female"              in 3
replace covar = "Monetary motive"          in 4
replace covar = "Family gambling exposure" in 5
replace covar = "Girl/female"              in 6
replace covar = "Monetary motive"          in 7
replace covar = "Family gambling exposure" in 8
replace covar = "Girl/female"              in 9

replace outcome = "Arcade"         in 1/3
replace outcome = "Informal"       in 4/6
replace outcome = "Age-restricted" in 7/9

replace b = MB1[1,10] in 1
replace b = MB1[1,6]  in 2
replace b = MB1[1,2]  in 3

replace b = MB2[1,10] in 4
replace b = MB2[1,6]  in 5
replace b = MB2[1,2]  in 6

replace b = MB3[1,10] in 7
replace b = MB3[1,6]  in 8
replace b = MB3[1,2]  in 9

replace lb = b - 1.96*sqrt(MV1[10,10]) in 1
replace lb = b - 1.96*sqrt(MV1[6,6])   in 2
replace lb = b - 1.96*sqrt(MV1[2,2])   in 3

replace lb = b - 1.96*sqrt(MV2[10,10]) in 4
replace lb = b - 1.96*sqrt(MV2[6,6])   in 5
replace lb = b - 1.96*sqrt(MV2[2,2])   in 6

replace lb = b - 1.96*sqrt(MV3[10,10]) in 7
replace lb = b - 1.96*sqrt(MV3[6,6])   in 8
replace lb = b - 1.96*sqrt(MV3[2,2])   in 9

replace ub = b + 1.96*sqrt(MV1[10,10]) in 1
replace ub = b + 1.96*sqrt(MV1[6,6])   in 2
replace ub = b + 1.96*sqrt(MV1[2,2])   in 3

replace ub = b + 1.96*sqrt(MV2[10,10]) in 4
replace ub = b + 1.96*sqrt(MV2[6,6])   in 5
replace ub = b + 1.96*sqrt(MV2[2,2])   in 6

replace ub = b + 1.96*sqrt(MV3[10,10]) in 7
replace ub = b + 1.96*sqrt(MV3[6,6])   in 8
replace ub = b + 1.96*sqrt(MV3[2,2])   in 9

encode covar, gen(covar_id)

twoway ///
    (rcap lb ub covar_id if outcome=="Arcade", horizontal lwidth(`lw_med') lcolor(black)) ///
    (scatter covar_id b if outcome=="Arcade", msymbol(D) msize(`ms_alt') mcolor(black)) ///
    , ///
    yscale(reverse) ///
    ylabel(1(1)3, valuelabel labsize(`f_tick') angle(0)) ///
    xlabel(-0.50(0.25)0.75, labsize(`f_tick') format(%4.2f)) ///
    xline(0, lcolor(gs8) lpattern(solid) lwidth(vthin)) ///
    xtitle("Coefficient", size(`f_axis')) ///
    ytitle("") ///
    title("Arcade", size(`f_title')) ///
    subtitle("MI probit robustness", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(mi_g1, replace)

twoway ///
    (rcap lb ub covar_id if outcome=="Informal", horizontal lwidth(`lw_med') lcolor(black)) ///
    (scatter covar_id b if outcome=="Informal", msymbol(D) msize(`ms_alt') mcolor(black)) ///
    , ///
    yscale(reverse) ///
    ylabel(1(1)3, valuelabel labsize(`f_tick') angle(0)) ///
    xlabel(-0.50(0.25)0.75, labsize(`f_tick') format(%4.2f)) ///
    xline(0, lcolor(gs8) lpattern(solid) lwidth(vthin)) ///
    xtitle("Coefficient", size(`f_axis')) ///
    ytitle("") ///
    title("Informal", size(`f_title')) ///
    subtitle("MI probit robustness", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(mi_g2, replace)

twoway ///
    (rcap lb ub covar_id if outcome=="Age-restricted", horizontal lwidth(`lw_med') lcolor(black)) ///
    (scatter covar_id b if outcome=="Age-restricted", msymbol(D) msize(`ms_alt') mcolor(black)) ///
    , ///
    yscale(reverse) ///
    ylabel(1(1)3, valuelabel labsize(`f_tick') angle(0)) ///
    xlabel(-0.50(0.25)0.75, labsize(`f_tick') format(%4.2f)) ///
    xline(0, lcolor(gs8) lpattern(solid) lwidth(vthin)) ///
    xtitle("Coefficient", size(`f_axis')) ///
    ytitle("") ///
    title("Age-restricted", size(`f_title')) ///
    subtitle("MI probit robustness", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(mi_g3, replace)

graph combine mi_g1 mi_g2 mi_g3, cols(3) ///
    imargin(vsmall) ///
    graphregion(color(white) margin(medium)) ///
    name(figA1, replace)

graph export "fig/Figure_A1_mi_participation.pdf", replace

*===============================================================================
* PART VI. FIGURE A2. MI HARM ROBUSTNESS
* MI OLS and MI NB coefficients, aligned with Table A3
*===============================================================================

use "${processed}/ypgs_2022_2024_pooled.dta", clear

keep if inlist(survey_year, 2022, 2023, 2024)
keep if samp_common == 1

keep survey_year samp_common problem1 schoolid ///
     g1_any g2_any g3_any ///
     dsm_total dsm_cat ///
     Exactage gender Ethnicity imd famgam adultcaresx ///
     Motive1 Motive2 Motive3 Motive4 Motive5 ///
     survey_weight_pool

capture label list LB_YN
if _rc != 0 {
    label define LB_YN 0 "No" 1 "Yes"
}

recode adultcaresx (6=.) (7=.) (8=.)
recode gender (3=.) (4=.) (5=.)
recode Ethnicity (6=.)

capture drop female
generate byte female = .
replace female = 1 if gender == 2
replace female = 0 if gender == 1

capture drop famgam_yes
generate byte famgam_yes = .
replace famgam_yes = 1 if famgam == 1
replace famgam_yes = 0 if famgam == 2

capture drop school_cluster __school_cluster
generate long school_cluster = .
egen long __school_cluster = group(survey_year schoolid)
replace school_cluster = __school_cluster if !missing(schoolid)
drop __school_cluster

capture drop mi_main
generate byte mi_main = (problem1 == 1) ///
    & !missing(dsm_total, dsm_cat) ///
    & !missing(g1_any, g2_any, g3_any) ///
    & !missing(Motive1, Motive2, Motive3, Motive4, Motive5) ///
    & !missing(Exactage, survey_year, survey_weight_pool, school_cluster)

bysort survey_year: egen double sum_wp_mi_main = total(survey_weight_pool) if mi_main == 1

capture drop w_mi_main
generate double w_mi_main = .
replace w_mi_main = survey_weight_pool / sum_wp_mi_main * (1/3) if mi_main == 1
drop sum_wp_mi_main

keep if mi_main == 1

mi set mlong
mi register imputed female Ethnicity famgam_yes adultcaresx
mi register regular survey_year schoolid school_cluster ///
    problem1 g1_any g2_any g3_any dsm_total dsm_cat ///
    Exactage imd ///
    Motive1 Motive2 Motive3 Motive4 Motive5 ///
    survey_weight_pool w_mi_main mi_main

mi impute chained ///
    (logit,  augment) female ///
    (mlogit, augment) Ethnicity ///
    (logit,  augment) famgam_yes ///
    (mlogit, augment) adultcaresx ///
    = Exactage i.imd i.survey_year ///
      i.g1_any i.g2_any i.g3_any ///
      c.dsm_total i.dsm_cat ///
      i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5, ///
      add(20) rseed(20260319) burnin(10) dots

quietly mi estimate, dots vceok post: ///
    reg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.female i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_mi_main], vce(cluster school_cluster)
matrix HB1 = e(b)
matrix HV1 = e(V)

quietly mi estimate, dots vceok post: ///
    nbreg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.female i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_mi_main], vce(cluster school_cluster)
matrix HB2 = e(b)
matrix HV2 = e(V)

clear
set obs 6

generate byte id = _n
generate str24 covar = ""
generate str10 model = ""
generate b  = .
generate lb = .
generate ub = .

replace covar = "Arcade gambling"         in 1
replace covar = "Informal gambling"       in 2
replace covar = "Age-restricted gambling" in 3
replace covar = "Arcade gambling"         in 4
replace covar = "Informal gambling"       in 5
replace covar = "Age-restricted gambling" in 6

replace model = "OLS" in 1/3
replace model = "NB"  in 4/6

replace b = HB1[1,1] in 1
replace b = HB1[1,2] in 2
replace b = HB1[1,3] in 3
replace b = HB2[1,1] in 4
replace b = HB2[1,2] in 5
replace b = HB2[1,3] in 6

replace lb = b - 1.96*sqrt(HV1[1,1]) in 1
replace lb = b - 1.96*sqrt(HV1[2,2]) in 2
replace lb = b - 1.96*sqrt(HV1[3,3]) in 3
replace lb = b - 1.96*sqrt(HV2[1,1]) in 4
replace lb = b - 1.96*sqrt(HV2[2,2]) in 5
replace lb = b - 1.96*sqrt(HV2[3,3]) in 6

replace ub = b + 1.96*sqrt(HV1[1,1]) in 1
replace ub = b + 1.96*sqrt(HV1[2,2]) in 2
replace ub = b + 1.96*sqrt(HV1[3,3]) in 3
replace ub = b + 1.96*sqrt(HV2[1,1]) in 4
replace ub = b + 1.96*sqrt(HV2[2,2]) in 5
replace ub = b + 1.96*sqrt(HV2[3,3]) in 6

encode covar, gen(covar_id)

twoway ///
    (rcap lb ub covar_id if model=="OLS", horizontal lwidth(`lw_med') lcolor(black)) ///
    (scatter covar_id b if model=="OLS", msymbol(D) msize(`ms_alt') mcolor(black)) ///
    , ///
    yscale(reverse) ///
    ylabel(1(1)3, valuelabel labsize(`f_tick') angle(0)) ///
    xlabel(-0.50(0.25)1.00, labsize(`f_tick') format(%4.2f)) ///
    xline(0, lcolor(gs8) lpattern(solid) lwidth(vthin)) ///
    xtitle("Coefficient", size(`f_axis')) ///
    ytitle("") ///
    title("OLS", size(`f_title')) ///
    subtitle("MI harm robustness", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(mi_harm_ols_g, replace)

twoway ///
    (rcap lb ub covar_id if model=="NB", horizontal lwidth(`lw_med') lcolor(black)) ///
    (scatter covar_id b if model=="NB", msymbol(D) msize(`ms_alt') mcolor(black)) ///
    , ///
    yscale(reverse) ///
    ylabel(1(1)3, valuelabel labsize(`f_tick') angle(0)) ///
    xlabel(-0.50(0.25)1.00, labsize(`f_tick') format(%4.2f)) ///
    xline(0, lcolor(gs8) lpattern(solid) lwidth(vthin)) ///
    xtitle("Coefficient", size(`f_axis')) ///
    ytitle("") ///
    title("Negative binomial", size(`f_title')) ///
    subtitle("MI harm robustness", size(`f_subtitle')) ///
    legend(off) ///
    graphregion(color(white) margin(medium)) ///
    plotregion(color(white) margin(medium)) ///
    name(mi_harm_nb_g, replace)

graph combine mi_harm_ols_g mi_harm_nb_g, cols(2) ///
    imargin(vsmall) ///
    graphregion(color(white) margin(medium)) ///
    name(figA2, replace)

graph export "fig/Figure_A2_mi_harm.pdf", replace

*log close
exit
