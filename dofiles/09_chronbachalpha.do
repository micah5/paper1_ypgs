/*******************************************************************************
Project: Family, Motivation and Harm
Do file: 09_chronbachalpha.do
Date: 23 Mar 2026
Author: Kevin Kim

Purpose:
1. Compute Cronbach's alpha for the nine DSM-IV-MR-J criteria
2. Report pooled alpha and wave-specific alphas for 2022, 2023, and 2024
3. Restrict estimation to last-12-month gamblers with complete DSM information
4. Export a standalone LaTeX table fragment

Input:
- ${processed}/ypgs_2022_2024_pooled.dta

Output:
- out/Table_A6_cronbach_alpha.tex

Required LaTeX packages:
\usepackage{booktabs,threeparttable,adjustbox}

Notes:
- This do-file assumes the DSM construction file has already been run.
- The estimation sample is restricted to respondents with:
    (i) problem1 == 1
   (ii) dsm_complete9 == 1
- Alpha is computed on the nine binary DSM criteria.
- N is reported as the unweighted number of observations used in each calculation.
*******************************************************************************/

version 18.0
clear all
set more off
set linesize 120

*===============================================================================
* 0. Paths
*===============================================================================

global project   "/Users/kk/Desktop/GitHub/paper1_ypgs"
global data      "${project}/data"
global processed "${data}/processed"
global dofiles   "${project}/dofiles"

cd "${dofiles}"

cap mkdir "log"
cap mkdir "out"

log using "log/09_chronbachalpha.log", replace text

*===============================================================================
* 1. Helper programs
*===============================================================================

capture program drop _tex_escape
program define _tex_escape, rclass
    syntax , TEXT(string)

    local x `"`text'"'
    local x = subinstr(`"`x'"', "\", "\\textbackslash{}", .)
    local x = subinstr(`"`x'"', "_", "\_", .)
    local x = subinstr(`"`x'"', "%", "\%", .)
    local x = subinstr(`"`x'"', "&", "\&", .)
    local x = subinstr(`"`x'"', "#", "\#", .)

    return local text `"`x'"'
end

capture program drop _write_table_open3
program define _write_table_open3
    syntax , HANDLE(name) CAPTION(string) LABEL(string)

    file write `handle' "\begin{table}[!htbp]" _n
    file write `handle' "\centering" _n
    file write `handle' "\begin{threeparttable}" _n
    file write `handle' "\caption{`caption'}" _n
    file write `handle' "\label{`label'}" _n
    file write `handle' "\begin{adjustbox}{width=0.90\textwidth,keepaspectratio}" _n
    file write `handle' "\begin{tabular}{lccc}" _n
    file write `handle' "\toprule" _n
end

capture program drop _write_table_close
program define _write_table_close
    syntax , HANDLE(name) NOTE(string)

    file write `handle' "\bottomrule" _n
    file write `handle' "\end{tabular}" _n
    file write `handle' "\end{adjustbox}" _n
    file write `handle' "\begin{tablenotes}[flushleft]" _n
    file write `handle' "\footnotesize" _n
    file write `handle' "\item Notes: `note'" _n
    file write `handle' "\end{tablenotes}" _n
    file write `handle' "\end{threeparttable}" _n
    file write `handle' "\end{table}" _n
end

capture program drop _alpha_row
program define _alpha_row
    syntax , HANDLE(name) LABEL(string) ALPHA(string) K(string) N(string)

    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'

    file write `handle' "`lab' & `alpha' & `k' & `n' \\\\" _n
end

*===============================================================================
* 2. Confirm input file exists and load data
*===============================================================================

capture confirm file "${processed}/ypgs_2022_2024_pooled.dta"
if _rc != 0 {
    di as error "File not found: ${processed}/ypgs_2022_2024_pooled.dta"
    log close
    exit 601
}

use "${processed}/ypgs_2022_2024_pooled.dta", clear

*===============================================================================
* 3. Confirm required variables exist
*===============================================================================

capture confirm variable survey_year
if _rc != 0 {
    di as error "Variable survey_year not found."
    log close
    exit 111
}

capture confirm variable problem1
if _rc != 0 {
    di as error "Variable problem1 not found."
    log close
    exit 111
}

capture confirm variable dsm_complete9
if _rc != 0 {
    di as error "Variable dsm_complete9 not found."
    log close
    exit 111
}

capture confirm variable dsm_preocc
if _rc != 0 {
    di as error "Variable dsm_preocc not found."
    log close
    exit 111
}

capture confirm variable dsm_escape
if _rc != 0 {
    di as error "Variable dsm_escape not found."
    log close
    exit 111
}

capture confirm variable dsm_withd
if _rc != 0 {
    di as error "Variable dsm_withd not found."
    log close
    exit 111
}

capture confirm variable dsm_toler
if _rc != 0 {
    di as error "Variable dsm_toler not found."
    log close
    exit 111
}

capture confirm variable dsm_losscon
if _rc != 0 {
    di as error "Variable dsm_losscon not found."
    log close
    exit 111
}

capture confirm variable dsm_taken
if _rc != 0 {
    di as error "Variable dsm_taken not found."
    log close
    exit 111
}

capture confirm variable dsm_riskrel
if _rc != 0 {
    di as error "Variable dsm_riskrel not found."
    log close
    exit 111
}

capture confirm variable dsm_lying
if _rc != 0 {
    di as error "Variable dsm_lying not found."
    log close
    exit 111
}

capture confirm variable dsm_chasing
if _rc != 0 {
    di as error "Variable dsm_chasing not found."
    log close
    exit 111
}

*===============================================================================
* 4. Define DSM item list and analytic sample
*===============================================================================

local dsm_items dsm_preocc dsm_escape dsm_withd dsm_toler dsm_losscon ///
                dsm_taken dsm_riskrel dsm_lying dsm_chasing

keep if problem1 == 1
keep if dsm_complete9 == 1

assert !missing(dsm_preocc, dsm_escape, dsm_withd, dsm_toler, dsm_losscon, ///
                dsm_taken, dsm_riskrel, dsm_lying, dsm_chasing)

*===============================================================================
* 5. Compute Cronbach's alpha
*===============================================================================

*----------------------------------
* Pooled sample
*----------------------------------
quietly alpha `dsm_items'
local alpha_pool_txt : display %9.3f r(alpha)
local k_pool_txt     : display %9.0fc r(k)

quietly count
local n_pool_txt     : display %9.0fc r(N)

*----------------------------------
* Survey year 2022
*----------------------------------
quietly alpha `dsm_items' if survey_year == 2022
local alpha_2022_txt : display %9.3f r(alpha)
local k_2022_txt     : display %9.0fc r(k)

quietly count if survey_year == 2022
local n_2022_txt     : display %9.0fc r(N)

*----------------------------------
* Survey year 2023
*----------------------------------
quietly alpha `dsm_items' if survey_year == 2023
local alpha_2023_txt : display %9.3f r(alpha)
local k_2023_txt     : display %9.0fc r(k)

quietly count if survey_year == 2023
local n_2023_txt     : display %9.0fc r(N)

*----------------------------------
* Survey year 2024
*----------------------------------
quietly alpha `dsm_items' if survey_year == 2024
local alpha_2024_txt : display %9.3f r(alpha)
local k_2024_txt     : display %9.0fc r(k)

quietly count if survey_year == 2024
local n_2024_txt     : display %9.0fc r(N)

*===============================================================================
* 6. Export LaTeX table
*===============================================================================

file open cron using "out/Table_A6_cronbach_alpha.tex", write replace text

_write_table_open3, handle(cron) ///
    caption("Internal consistency of DSM-IV-MR-J scale") ///
    label("tab:cronbach_alpha")

file write cron "Sample & Cronbach's alpha & Number of items & N \\\\" _n
file write cron "\midrule" _n

_alpha_row, handle(cron) ///
    label("Pooled sample") ///
    alpha("`alpha_pool_txt'") ///
    k("`k_pool_txt'") ///
    n("`n_pool_txt'")

_alpha_row, handle(cron) ///
    label("Survey year 2022") ///
    alpha("`alpha_2022_txt'") ///
    k("`k_2022_txt'") ///
    n("`n_2022_txt'")

_alpha_row, handle(cron) ///
    label("Survey year 2023") ///
    alpha("`alpha_2023_txt'") ///
    k("`k_2023_txt'") ///
    n("`n_2023_txt'")

_alpha_row, handle(cron) ///
    label("Survey year 2024") ///
    alpha("`alpha_2024_txt'") ///
    k("`k_2024_txt'") ///
    n("`n_2024_txt'")

_write_table_close, handle(cron) ///
    note("Cronbach's alpha is calculated using the nine binary DSM-IV-MR-J criteria: pre-occupation, escape, withdrawal, tolerance, loss of control, taken money, risked relationships or schoolwork, lying, and chasing losses. The estimation sample is restricted to respondents who gambled in the last 12 months with their own money and who have complete information on all nine DSM criteria. N reports the unweighted number of observations used in each alpha calculation.")

file close cron

*===============================================================================
* 7. Display results in log
*===============================================================================

di as text "------------------------------------------------------------"
di as text "Cronbach's alpha results"
di as text "------------------------------------------------------------"
di as result "Pooled sample      : alpha = `alpha_pool_txt', k = `k_pool_txt', N = `n_pool_txt'"
di as result "Survey year 2022   : alpha = `alpha_2022_txt', k = `k_2022_txt', N = `n_2022_txt'"
di as result "Survey year 2023   : alpha = `alpha_2023_txt', k = `k_2023_txt', N = `n_2023_txt'"
di as result "Survey year 2024   : alpha = `alpha_2024_txt', k = `k_2024_txt', N = `n_2024_txt'"

log close

/*******************************************************************************
End of 09_chronbachalpha.do
*******************************************************************************/
