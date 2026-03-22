/*******************************************************************************
Project: Family, Motivation and Harm
Data: YPGS 2022–2024 pooled common comparable sample
Do file name: 06_analysis_mvprobit.do
Authors: Kim, Stowasser, Newall
Date created: 18 Mar 2026
Date edited: 19 Mar 2026
Version: revised after final pooled analysis file update

Purpose:
- Estimate trivariate participation model for overlapping gambling domains
- Compare separate probits with a trivariate mvprobit specification
- Test whether latent cross-equation correlations are statistically important
- Save mvprobit estimation sample for reproducibility

Notes:
- This file uses the analysis-ready dataset created in 05_analysis_main.do
- The pooled comparable sample already harmonizes gender to male/female only
- IMD is coded in 3 categories only:
    1 Most deprived
    2 Medium
    3 Least deprived
*******************************************************************************/

*-------------------------------------------------------------------------------
* 0. Set up
*-------------------------------------------------------------------------------
version 18
clear all
set more off
set linesize 120

cap mkdir "log"
cap mkdir "out"
cap mkdir "fig"

*log using "log/06_analysis_mvprobit.log", replace text

*-------------------------------------------------------------------------------
* 1. Confirm mvprobit is available
*-------------------------------------------------------------------------------
capture which mvprobit
if _rc != 0 {
    di as error "The command mvprobit is not installed."
    di as error "Install it before running this do-file, or switch to a fallback strategy."
    exit 199
}

*-------------------------------------------------------------------------------
* 2. Load analysis-ready file
*-------------------------------------------------------------------------------
capture confirm file "${processed}/ypgs_2022_2024_common_analysis.dta"
if _rc != 0 {
    di as error "File not found: ${processed}/ypgs_2022_2024_common_analysis.dta"
    exit 601
}

use "${processed}/ypgs_2022_2024_common_analysis.dta", clear

*-------------------------------------------------------------------------------
* 3. Confirm required variables exist
*-------------------------------------------------------------------------------
describe g1_any g2_any g3_any ///
         Exactage gender Ethnicity imd famgam_yes adultcaresx ///
         Motive1 Motive2 Motive3 Motive4 Motive5 ///
         survey_year school_cluster w_rq1 samp_rq1

*-------------------------------------------------------------------------------
* 4. Keep participation sample only
*-------------------------------------------------------------------------------
keep if samp_rq1 == 1

assert problem1 == 1
assert !missing(g1_any, g2_any, g3_any)
assert !missing(Exactage, gender, Ethnicity, imd, famgam_yes, adultcaresx)
assert !missing(Motive1, Motive2, Motive3, Motive4, Motive5)
assert !missing(school_cluster)
assert !missing(w_rq1)
assert w_rq1 > 0

tab survey_year, missing

*-------------------------------------------------------------------------------
* 5. Descriptive overlap diagnostics
*-------------------------------------------------------------------------------
mean g1_any g2_any g3_any [pw=w_rq1], over(survey_year)

capture drop overlap_count
egen byte overlap_count = rowtotal(g1_any g2_any g3_any)
label var overlap_count "Number of gambling domains participated in"
tab overlap_count, missing

corr g1_any g2_any g3_any

*-------------------------------------------------------------------------------
* 6. Benchmark separate probits for comparison
*-------------------------------------------------------------------------------
probit g1_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_rq1], vce(cluster school_cluster)

probit g2_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_rq1], vce(cluster school_cluster)

probit g3_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_rq1], vce(cluster school_cluster)

*-------------------------------------------------------------------------------
* 7. Trivariate multivariate probit
*-------------------------------------------------------------------------------
mvprobit ///
    (g1_any = c.Exactage i.gender i.Ethnicity i.imd ///
              i.famgam_yes i.adultcaresx ///
              i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
              i.survey_year) ///
    (g2_any = c.Exactage i.gender i.Ethnicity i.imd ///
              i.famgam_yes i.adultcaresx ///
              i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
              i.survey_year) ///
    (g3_any = c.Exactage i.gender i.Ethnicity i.imd ///
              i.famgam_yes i.adultcaresx ///
              i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
              i.survey_year) ///
    [pw=w_rq1], vce(cluster school_cluster) draws(200)

*-------------------------------------------------------------------------------
* 8. Key postestimation interpretation
*-------------------------------------------------------------------------------

* Individual tests of latent cross-equation error correlations
test [atrho21]_cons = 0
test [atrho31]_cons = 0
test [atrho32]_cons = 0

* Joint test
test ([atrho21]_cons = 0) ([atrho31]_cons = 0) ([atrho32]_cons = 0)

* Display estimated latent-error correlations on rho scale
di as text "Estimated cross-equation correlations:"
di as result "rho21 = " %6.4f tanh(_b[/atrho21])
di as result "rho31 = " %6.4f tanh(_b[/atrho31])
di as result "rho32 = " %6.4f tanh(_b[/atrho32])

*-------------------------------------------------------------------------------
* 9. Store coefficient vector for inspection
*-------------------------------------------------------------------------------
matrix list e(b)

*-------------------------------------------------------------------------------
* 10. Save estimation sample
*-------------------------------------------------------------------------------
save "${processed}/ypgs_2022_2024_mvprobit_sample.dta", replace

*log close
