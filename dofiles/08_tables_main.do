/*******************************************************************************
Project: Family, Motivation and Harm
Do file: 08_tables_main.do
Date: 23 Mar 2026
Author: Kevin Kim

Purpose:
1. Produce NBER-style working-paper tables
2. Separate main-text and appendix roles clearly
3. Main participation table: full AME specification
4. Main harm table: progressive specifications with compact design
5. Main mvprobit table: progressive grouped design
6. Appendix tables: full coefficients
7. Export standalone LaTeX fragments without user-written table packages
8. Keep code transparent and easy to debug

Required LaTeX packages:
\usepackage{booktabs,threeparttable,tabularx,multirow,dcolumn,adjustbox}
\usepackage{pdflscape}

Outputs:
- out/Table_1_descriptive_main.tex
- out/Table_2_participation_main.tex
- out/Table_3_harm_main.tex
- out/Table_4_mvprobit_main.tex
- out/Table_A1_progressive_participation_full.tex
- out/Table_A2_progressive_harm_full.tex
- out/Table_A3_mi_participation_full.tex
- out/Table_A4_mi_harm_full.tex
- out/Table_A5_mvprobit_full.tex
*******************************************************************************/

version 18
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
cap mkdir "fig"

log using "log/08_tables_main.log", replace text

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

capture program drop _stars_from_p
program define _stars_from_p, rclass
    syntax , P(real)

    local stars ""
    if `p' < . {
        if `p' < 0.10 local stars "*"
        if `p' < 0.05 local stars "**"
        if `p' < 0.01 local stars "***"
    }

    return local stars "`stars'"
end

capture program drop _coef_parts
program define _coef_parts, rclass
    syntax , MODEL(name) COEF(string)

    if `"`coef'"' == "__blank__" {
        return local b ""
        return local se ""
        exit
    }

    quietly estimates restore `model'

    capture scalar __b = _b[`coef']
    if _rc != 0 {
        return local b ""
        return local se ""
        exit
    }

    capture scalar __se = _se[`coef']
    if _rc != 0 {
        local btxt : display %9.3f __b
        return local b "`btxt'"
        return local se ""
        scalar drop __b
        exit
    }

    scalar __p = .
    if __se > 0 {
        scalar __p = 2*normal(-abs(__b/__se))
    }

    quietly _stars_from_p, p(`=__p')
    local stars "`r(stars)'"

    local btxt  : display %9.3f __b
    local setxt : display %9.3f __se

    return local b "`btxt'`stars'"
    return local se "(`setxt')"

    scalar drop __b __se __p
end

capture program drop _stat_string
program define _stat_string, rclass
    syntax , MODEL(name) STAT(string)

    if `"`stat'"' == "__blank__" {
        return local out ""
        exit
    }

    quietly estimates restore `model'

    local s "`stat'"
    local out ""

    if "`s'" == "N" {
        local out : display %9.0fc e(N)
    }
    else if "`s'" == "r2" {
        capture scalar __tmp = e(r2)
        if _rc == 0 {
            local out : display %9.3f e(r2)
            scalar drop __tmp
        }
    }
    else if "`s'" == "r2_p" {
        capture scalar __tmp = e(r2_p)
        if _rc == 0 {
            local out : display %9.3f e(r2_p)
            scalar drop __tmp
        }
    }
    else if "`s'" == "ll" {
        capture scalar __tmp = e(ll)
        if _rc == 0 {
            local out : display %9.3f e(ll)
            scalar drop __tmp
        }
    }

    return local out "`out'"
end

capture program drop _write_table_open2
program define _write_table_open2
    syntax , HANDLE(name) CAPTION(string) LABEL(string)

    file write `handle' "\begin{table}[!htbp]" _n
    file write `handle' "\centering" _n
    file write `handle' "\begin{threeparttable}" _n
    file write `handle' "\caption{`caption'}" _n
    file write `handle' "\label{`label'}" _n
    file write `handle' "\begin{adjustbox}{width=0.95\textwidth, totalheight=\textheight-2\baselineskip, keepaspectratio}" _n
    file write `handle' "\small" _n
    file write `handle' "\begin{tabular}{l*{2}{c}}" _n
    file write `handle' "\toprule" _n
end

capture program drop _write_table_open3
program define _write_table_open3
    syntax , HANDLE(name) CAPTION(string) LABEL(string)

    file write `handle' "\begin{table}[!htbp]" _n
    file write `handle' "\centering" _n
    file write `handle' "\begin{threeparttable}" _n
    file write `handle' "\caption{`caption'}" _n
    file write `handle' "\label{`label'}" _n
    file write `handle' "\begin{adjustbox}{width=0.95\textwidth, totalheight=\textheight-2\baselineskip, keepaspectratio}" _n
    file write `handle' "\small" _n
    file write `handle' "\begin{tabular}{l*{3}{c}}" _n
    file write `handle' "\toprule" _n
end

capture program drop _write_table_open4
program define _write_table_open4
    syntax , HANDLE(name) CAPTION(string) LABEL(string)

    file write `handle' "\begin{table}[!htbp]" _n
    file write `handle' "\centering" _n
    file write `handle' "\begin{threeparttable}" _n
    file write `handle' "\caption{`caption'}" _n
    file write `handle' "\label{`label'}" _n
    file write `handle' "\begin{adjustbox}{width=0.98\textwidth, totalheight=\textheight-2\baselineskip, keepaspectratio}" _n
    file write `handle' "\small" _n
    file write `handle' "\begin{tabular}{l*{4}{c}}" _n
    file write `handle' "\toprule" _n
end

capture program drop _write_table_open5
program define _write_table_open5
    syntax , HANDLE(name) CAPTION(string) LABEL(string)

    file write `handle' "\begin{table}[!htbp]" _n
    file write `handle' "\centering" _n
    file write `handle' "\begin{threeparttable}" _n
    file write `handle' "\caption{`caption'}" _n
    file write `handle' "\label{`label'}" _n
    file write `handle' "\begin{adjustbox}{width=0.98\textwidth, totalheight=\textheight-2\baselineskip, keepaspectratio}" _n
    file write `handle' "\small" _n
    file write `handle' "\begin{tabular}{l*{5}{c}}" _n
    file write `handle' "\toprule" _n
end

capture program drop _write_table_open9
program define _write_table_open9
    syntax , HANDLE(name) CAPTION(string) LABEL(string)

    file write `handle' "\begin{table}[!htbp]" _n
    file write `handle' "\centering" _n
    file write `handle' "\begin{threeparttable}" _n
    file write `handle' "\caption{`caption'}" _n
    file write `handle' "\label{`label'}" _n
    file write `handle' "\begin{adjustbox}{width=0.99\textwidth, totalheight=\textheight-2\baselineskip, keepaspectratio}" _n
    file write `handle' "\scriptsize" _n
    file write `handle' "\begin{tabular}{l*{9}{c}}" _n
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

capture program drop _panel_title2
program define _panel_title2
    syntax , HANDLE(name) TEXT(string)
    quietly _tex_escape, text(`"`text'"')
    local tt `"`r(text)'"'
    file write `handle' "\midrule" _n
    file write `handle' "\multicolumn{3}{l}{\textbf{`tt'}} \\\\" _n
    file write `handle' "\midrule" _n
end

capture program drop _panel_title3
program define _panel_title3
    syntax , HANDLE(name) TEXT(string)
    quietly _tex_escape, text(`"`text'"')
    local tt `"`r(text)'"'
    file write `handle' "\midrule" _n
    file write `handle' "\multicolumn{4}{l}{\textbf{`tt'}} \\\\" _n
    file write `handle' "\midrule" _n
end

capture program drop _panel_title4
program define _panel_title4
    syntax , HANDLE(name) TEXT(string)
    quietly _tex_escape, text(`"`text'"')
    local tt `"`r(text)'"'
    file write `handle' "\midrule" _n
    file write `handle' "\multicolumn{5}{l}{\textbf{`tt'}} \\\\" _n
    file write `handle' "\midrule" _n
end

capture program drop _panel_title5
program define _panel_title5
    syntax , HANDLE(name) TEXT(string)
    quietly _tex_escape, text(`"`text'"')
    local tt `"`r(text)'"'
    file write `handle' "\midrule" _n
    file write `handle' "\multicolumn{6}{l}{\textbf{`tt'}} \\\\" _n
    file write `handle' "\midrule" _n
end

capture program drop _panel_title10
program define _panel_title10
    syntax , HANDLE(name) TEXT(string)
    quietly _tex_escape, text(`"`text'"')
    local tt `"`r(text)'"'
    file write `handle' "\midrule" _n
    file write `handle' "\multicolumn{10}{l}{\textbf{`tt'}} \\\\" _n
    file write `handle' "\midrule" _n
end

capture program drop _italic_row4
program define _italic_row4
    syntax , HANDLE(name) TEXT(string)
    quietly _tex_escape, text(`"`text'"')
    local tt `"`r(text)'"'
    file write `handle' "\addlinespace" _n
    file write `handle' "\multicolumn{5}{l}{\textit{`tt'}} \\\\" _n
end

capture program drop _italic_row5
program define _italic_row5
    syntax , HANDLE(name) TEXT(string)
    quietly _tex_escape, text(`"`text'"')
    local tt `"`r(text)'"'
    file write `handle' "\addlinespace" _n
    file write `handle' "\multicolumn{6}{l}{\textit{`tt'}} \\\\" _n
end

capture program drop _yesno_row5
program define _yesno_row5
    syntax , HANDLE(name) LABEL(string) C1(string) C2(string) C3(string) C4(string) C5(string)
    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'
    file write `handle' "`lab' & `c1' & `c2' & `c3' & `c4' & `c5' \\\\" _n
end

capture program drop _yesno_row9
program define _yesno_row9
    syntax , HANDLE(name) LABEL(string) ///
        C1(string) C2(string) C3(string) C4(string) C5(string) C6(string) C7(string) C8(string) C9(string)
    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'
    file write `handle' "`lab' & `c1' & `c2' & `c3' & `c4' & `c5' & `c6' & `c7' & `c8' & `c9' \\\\" _n
end

capture program drop _coef_row2
program define _coef_row2
    syntax , HANDLE(name) LABEL(string) ///
        MODEL1(name) COEF1(string) ///
        MODEL2(name) COEF2(string)

    quietly _coef_parts, model(`model1') coef(`"`coef1'"')
    local b1 `"`r(b)'"'
    local s1 `"`r(se)'"'

    quietly _coef_parts, model(`model2') coef(`"`coef2'"')
    local b2 `"`r(b)'"'
    local s2 `"`r(se)'"'

    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'

    file write `handle' "`lab' & `b1' & `b2' \\\\" _n
    file write `handle' " & `s1' & `s2' \\\\" _n
end

capture program drop _coef_row3
program define _coef_row3
    syntax , HANDLE(name) LABEL(string) ///
        MODEL1(name) COEF1(string) ///
        MODEL2(name) COEF2(string) ///
        MODEL3(name) COEF3(string)

    quietly _coef_parts, model(`model1') coef(`"`coef1'"')
    local b1 `"`r(b)'"'
    local s1 `"`r(se)'"'

    quietly _coef_parts, model(`model2') coef(`"`coef2'"')
    local b2 `"`r(b)'"'
    local s2 `"`r(se)'"'

    quietly _coef_parts, model(`model3') coef(`"`coef3'"')
    local b3 `"`r(b)'"'
    local s3 `"`r(se)'"'

    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'

    file write `handle' "`lab' & `b1' & `b2' & `b3' \\\\" _n
    file write `handle' " & `s1' & `s2' & `s3' \\\\" _n
end

capture program drop _coef_row5
program define _coef_row5
    syntax , HANDLE(name) LABEL(string) ///
        MODEL1(name) COEF1(string) ///
        MODEL2(name) COEF2(string) ///
        MODEL3(name) COEF3(string) ///
        MODEL4(name) COEF4(string) ///
        MODEL5(name) COEF5(string)

    quietly _coef_parts, model(`model1') coef(`"`coef1'"')
    local b1 `"`r(b)'"'
    local s1 `"`r(se)'"'

    quietly _coef_parts, model(`model2') coef(`"`coef2'"')
    local b2 `"`r(b)'"'
    local s2 `"`r(se)'"'

    quietly _coef_parts, model(`model3') coef(`"`coef3'"')
    local b3 `"`r(b)'"'
    local s3 `"`r(se)'"'

    quietly _coef_parts, model(`model4') coef(`"`coef4'"')
    local b4 `"`r(b)'"'
    local s4 `"`r(se)'"'

    quietly _coef_parts, model(`model5') coef(`"`coef5'"')
    local b5 `"`r(b)'"'
    local s5 `"`r(se)'"'

    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'

    file write `handle' "`lab' & `b1' & `b2' & `b3' & `b4' & `b5' \\\\" _n
    file write `handle' " & `s1' & `s2' & `s3' & `s4' & `s5' \\\\" _n
end

capture program drop _coef_row9
program define _coef_row9
    syntax , HANDLE(name) LABEL(string) ///
        MODEL1(name) COEF1(string) ///
        MODEL2(name) COEF2(string) ///
        MODEL3(name) COEF3(string) ///
        MODEL4(name) COEF4(string) ///
        MODEL5(name) COEF5(string) ///
        MODEL6(name) COEF6(string) ///
        MODEL7(name) COEF7(string) ///
        MODEL8(name) COEF8(string) ///
        MODEL9(name) COEF9(string)

    quietly _coef_parts, model(`model1') coef(`"`coef1'"')
    local b1 `"`r(b)'"'
    local s1 `"`r(se)'"'

    quietly _coef_parts, model(`model2') coef(`"`coef2'"')
    local b2 `"`r(b)'"'
    local s2 `"`r(se)'"'

    quietly _coef_parts, model(`model3') coef(`"`coef3'"')
    local b3 `"`r(b)'"'
    local s3 `"`r(se)'"'

    quietly _coef_parts, model(`model4') coef(`"`coef4'"')
    local b4 `"`r(b)'"'
    local s4 `"`r(se)'"'

    quietly _coef_parts, model(`model5') coef(`"`coef5'"')
    local b5 `"`r(b)'"'
    local s5 `"`r(se)'"'

    quietly _coef_parts, model(`model6') coef(`"`coef6'"')
    local b6 `"`r(b)'"'
    local s6 `"`r(se)'"'

    quietly _coef_parts, model(`model7') coef(`"`coef7'"')
    local b7 `"`r(b)'"'
    local s7 `"`r(se)'"'

    quietly _coef_parts, model(`model8') coef(`"`coef8'"')
    local b8 `"`r(b)'"'
    local s8 `"`r(se)'"'

    quietly _coef_parts, model(`model9') coef(`"`coef9'"')
    local b9 `"`r(b)'"'
    local s9 `"`r(se)'"'

    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'

    file write `handle' "`lab' & `b1' & `b2' & `b3' & `b4' & `b5' & `b6' & `b7' & `b8' & `b9' \\\\" _n
    file write `handle' " & `s1' & `s2' & `s3' & `s4' & `s5' & `s6' & `s7' & `s8' & `s9' \\\\" _n
end

capture program drop _stat_row2
program define _stat_row2
    syntax , HANDLE(name) LABEL(string) ///
        MODEL1(name) STAT1(string) ///
        MODEL2(name) STAT2(string)

    quietly _stat_string, model(`model1') stat(`"`stat1'"')
    local c1 `"`r(out)'"'

    quietly _stat_string, model(`model2') stat(`"`stat2'"')
    local c2 `"`r(out)'"'

    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'

    file write `handle' "`lab' & `c1' & `c2' \\\\" _n
end

capture program drop _stat_row3
program define _stat_row3
    syntax , HANDLE(name) LABEL(string) ///
        MODEL1(name) STAT1(string) ///
        MODEL2(name) STAT2(string) ///
        MODEL3(name) STAT3(string)

    quietly _stat_string, model(`model1') stat(`"`stat1'"')
    local c1 `"`r(out)'"'

    quietly _stat_string, model(`model2') stat(`"`stat2'"')
    local c2 `"`r(out)'"'

    quietly _stat_string, model(`model3') stat(`"`stat3'"')
    local c3 `"`r(out)'"'

    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'

    file write `handle' "`lab' & `c1' & `c2' & `c3' \\\\" _n
end

capture program drop _stat_row5
program define _stat_row5
    syntax , HANDLE(name) LABEL(string) ///
        MODEL1(name) STAT1(string) ///
        MODEL2(name) STAT2(string) ///
        MODEL3(name) STAT3(string) ///
        MODEL4(name) STAT4(string) ///
        MODEL5(name) STAT5(string)

    quietly _stat_string, model(`model1') stat(`"`stat1'"')
    local c1 `"`r(out)'"'
    quietly _stat_string, model(`model2') stat(`"`stat2'"')
    local c2 `"`r(out)'"'
    quietly _stat_string, model(`model3') stat(`"`stat3'"')
    local c3 `"`r(out)'"'
    quietly _stat_string, model(`model4') stat(`"`stat4'"')
    local c4 `"`r(out)'"'
    quietly _stat_string, model(`model5') stat(`"`stat5'"')
    local c5 `"`r(out)'"'

    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'

    file write `handle' "`lab' & `c1' & `c2' & `c3' & `c4' & `c5' \\\\" _n
end

capture program drop _stat_row9
program define _stat_row9
    syntax , HANDLE(name) LABEL(string) ///
        MODEL1(name) STAT1(string) MODEL2(name) STAT2(string) MODEL3(name) STAT3(string) ///
        MODEL4(name) STAT4(string) MODEL5(name) STAT5(string) MODEL6(name) STAT6(string) ///
        MODEL7(name) STAT7(string) MODEL8(name) STAT8(string) MODEL9(name) STAT9(string)

    quietly _stat_string, model(`model1') stat(`"`stat1'"')
    local c1 `"`r(out)'"'
    quietly _stat_string, model(`model2') stat(`"`stat2'"')
    local c2 `"`r(out)'"'
    quietly _stat_string, model(`model3') stat(`"`stat3'"')
    local c3 `"`r(out)'"'
    quietly _stat_string, model(`model4') stat(`"`stat4'"')
    local c4 `"`r(out)'"'
    quietly _stat_string, model(`model5') stat(`"`stat5'"')
    local c5 `"`r(out)'"'
    quietly _stat_string, model(`model6') stat(`"`stat6'"')
    local c6 `"`r(out)'"'
    quietly _stat_string, model(`model7') stat(`"`stat7'"')
    local c7 `"`r(out)'"'
    quietly _stat_string, model(`model8') stat(`"`stat8'"')
    local c8 `"`r(out)'"'
    quietly _stat_string, model(`model9') stat(`"`stat9'"')
    local c9 `"`r(out)'"'

    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'

    file write `handle' "`lab' & `c1' & `c2' & `c3' & `c4' & `c5' & `c6' & `c7' & `c8' & `c9' \\\\" _n
end

capture program drop _desc_row4
program define _desc_row4
    syntax , HANDLE(name) LABEL(string) C1(string) C2(string) C3(string) C4(string)

    quietly _tex_escape, text(`"`label'"')
    local lab `"`r(text)'"'

    file write `handle' "`lab' & `c1' & `c2' & `c3' & `c4' \\\\" _n
end

capture program drop _mean_to_local_w
program define _mean_to_local_w, rclass
    syntax varname [if] [aw fw pw iw]

    quietly mean `varlist' `if' [`weight'`exp']
    matrix __b = e(b)

    local mean : display %9.3f __b[1,1]

    quietly count `if'
    local n : display %9.0fc r(N)

    return local mean "`mean'"
    return local n    "`n'"

    matrix drop __b
end

capture program drop _prop_to_local_w
program define _prop_to_local_w, rclass
    syntax varname [if] [aw fw pw iw]

    quietly mean `varlist' `if' [`weight'`exp']
    matrix __b = e(b)

    local prop : display %9.3f __b[1,1]

    quietly count `if'
    local n : display %9.0fc r(N)

    return local mean "`prop'"
    return local n    "`n'"

    matrix drop __b
end

*===============================================================================
* 2. Verify files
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
* 3. Table 1. Descriptive statistics
*===============================================================================

use "${processed}/ypgs_2022_2024_common_analysis.dta", clear

capture drop female
generate byte female = .
replace female = 1 if gender == 2
replace female = 0 if gender == 1

capture drop eth_white eth_black eth_asian eth_mixed eth_other
generate byte eth_white = Ethnicity == 1 if !missing(Ethnicity)
generate byte eth_black = Ethnicity == 2 if !missing(Ethnicity)
generate byte eth_asian = Ethnicity == 3 if !missing(Ethnicity)
generate byte eth_mixed = Ethnicity == 4 if !missing(Ethnicity)
generate byte eth_other = Ethnicity == 5 if !missing(Ethnicity)

capture drop imd_medium imd_least
generate byte imd_medium = imd == 2 if !missing(imd)
generate byte imd_least  = imd == 3 if !missing(imd)

capture drop care_agree care_neither care_disagree care_sdisagree
generate byte care_agree     = adultcaresx == 2 if !missing(adultcaresx)
generate byte care_neither   = adultcaresx == 3 if !missing(adultcaresx)
generate byte care_disagree  = adultcaresx == 4 if !missing(adultcaresx)
generate byte care_sdisagree = adultcaresx == 5 if !missing(adultcaresx)

file open desc using "out/Table_1_descriptive_main.tex", write replace text

_write_table_open4, handle(desc) ///
    caption("Descriptive statistics by gambling-group indicator") ///
    label("tab:descriptive_main")

file write desc " & Full sample & Arcade gambling & Informal gambling & Age-restricted gambling \\\\" _n
file write desc "\midrule" _n

_panel_title4, handle(desc) text("Panel A. Participation sample")

_italic_row4, handle(desc) text("Continuous variables")
quietly _mean_to_local_w Exactage if samp_rq1 == 1 [pw=w_rq1]
local p_full_exactage `"`r(mean)'"'
quietly _mean_to_local_w Exactage if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_exactage `"`r(mean)'"'
quietly _mean_to_local_w Exactage if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_exactage `"`r(mean)'"'
quietly _mean_to_local_w Exactage if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_exactage `"`r(mean)'"'
_desc_row4, handle(desc) label("Exact age") ///
    c1("`p_full_exactage'") c2("`p_g1_exactage'") c3("`p_g2_exactage'") c4("`p_g3_exactage'")

_italic_row4, handle(desc) text("Demographic variables")
quietly _prop_to_local_w female if samp_rq1 == 1 [pw=w_rq1]
local p_full_female `"`r(mean)'"'
quietly _prop_to_local_w female if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_female `"`r(mean)'"'
quietly _prop_to_local_w female if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_female `"`r(mean)'"'
quietly _prop_to_local_w female if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_female `"`r(mean)'"'
_desc_row4, handle(desc) label("Girl/female") ///
    c1("`p_full_female'") c2("`p_g1_female'") c3("`p_g2_female'") c4("`p_g3_female'")

quietly _prop_to_local_w eth_white if samp_rq1 == 1 [pw=w_rq1]
local p_full_white `"`r(mean)'"'
quietly _prop_to_local_w eth_white if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_white `"`r(mean)'"'
quietly _prop_to_local_w eth_white if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_white `"`r(mean)'"'
quietly _prop_to_local_w eth_white if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_white `"`r(mean)'"'
_desc_row4, handle(desc) label("White") ///
    c1("`p_full_white'") c2("`p_g1_white'") c3("`p_g2_white'") c4("`p_g3_white'")

quietly _prop_to_local_w eth_black if samp_rq1 == 1 [pw=w_rq1]
local p_full_black `"`r(mean)'"'
quietly _prop_to_local_w eth_black if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_black `"`r(mean)'"'
quietly _prop_to_local_w eth_black if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_black `"`r(mean)'"'
quietly _prop_to_local_w eth_black if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_black `"`r(mean)'"'
_desc_row4, handle(desc) label("Black") ///
    c1("`p_full_black'") c2("`p_g1_black'") c3("`p_g2_black'") c4("`p_g3_black'")

quietly _prop_to_local_w eth_asian if samp_rq1 == 1 [pw=w_rq1]
local p_full_asian `"`r(mean)'"'
quietly _prop_to_local_w eth_asian if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_asian `"`r(mean)'"'
quietly _prop_to_local_w eth_asian if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_asian `"`r(mean)'"'
quietly _prop_to_local_w eth_asian if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_asian `"`r(mean)'"'
_desc_row4, handle(desc) label("Asian") ///
    c1("`p_full_asian'") c2("`p_g1_asian'") c3("`p_g2_asian'") c4("`p_g3_asian'")

quietly _prop_to_local_w eth_mixed if samp_rq1 == 1 [pw=w_rq1]
local p_full_mixed `"`r(mean)'"'
quietly _prop_to_local_w eth_mixed if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_mixed `"`r(mean)'"'
quietly _prop_to_local_w eth_mixed if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_mixed `"`r(mean)'"'
quietly _prop_to_local_w eth_mixed if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_mixed `"`r(mean)'"'
_desc_row4, handle(desc) label("Mixed") ///
    c1("`p_full_mixed'") c2("`p_g1_mixed'") c3("`p_g2_mixed'") c4("`p_g3_mixed'")

quietly _prop_to_local_w eth_other if samp_rq1 == 1 [pw=w_rq1]
local p_full_othereth `"`r(mean)'"'
quietly _prop_to_local_w eth_other if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_othereth `"`r(mean)'"'
quietly _prop_to_local_w eth_other if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_othereth `"`r(mean)'"'
quietly _prop_to_local_w eth_other if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_othereth `"`r(mean)'"'
_desc_row4, handle(desc) label("Other ethnicity") ///
    c1("`p_full_othereth'") c2("`p_g1_othereth'") c3("`p_g2_othereth'") c4("`p_g3_othereth'")

quietly _prop_to_local_w imd_medium if samp_rq1 == 1 [pw=w_rq1]
local p_full_imdmed `"`r(mean)'"'
quietly _prop_to_local_w imd_medium if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_imdmed `"`r(mean)'"'
quietly _prop_to_local_w imd_medium if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_imdmed `"`r(mean)'"'
quietly _prop_to_local_w imd_medium if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_imdmed `"`r(mean)'"'
_desc_row4, handle(desc) label("Medium deprivation") ///
    c1("`p_full_imdmed'") c2("`p_g1_imdmed'") c3("`p_g2_imdmed'") c4("`p_g3_imdmed'")

quietly _prop_to_local_w imd_least if samp_rq1 == 1 [pw=w_rq1]
local p_full_imdleast `"`r(mean)'"'
quietly _prop_to_local_w imd_least if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_imdleast `"`r(mean)'"'
quietly _prop_to_local_w imd_least if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_imdleast `"`r(mean)'"'
quietly _prop_to_local_w imd_least if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_imdleast `"`r(mean)'"'
_desc_row4, handle(desc) label("Least deprived") ///
    c1("`p_full_imdleast'") c2("`p_g1_imdleast'") c3("`p_g2_imdleast'") c4("`p_g3_imdleast'")

_italic_row4, handle(desc) text("Family environment variables")
quietly _prop_to_local_w famgam_yes if samp_rq1 == 1 [pw=w_rq1]
local p_full_famgam `"`r(mean)'"'
quietly _prop_to_local_w famgam_yes if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_famgam `"`r(mean)'"'
quietly _prop_to_local_w famgam_yes if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_famgam `"`r(mean)'"'
quietly _prop_to_local_w famgam_yes if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_famgam `"`r(mean)'"'
_desc_row4, handle(desc) label("Family gambling exposure") ///
    c1("`p_full_famgam'") c2("`p_g1_famgam'") c3("`p_g2_famgam'") c4("`p_g3_famgam'")

quietly _prop_to_local_w care_agree if samp_rq1 == 1 [pw=w_rq1]
local p_full_careagree `"`r(mean)'"'
quietly _prop_to_local_w care_agree if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_careagree `"`r(mean)'"'
quietly _prop_to_local_w care_agree if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_careagree `"`r(mean)'"'
quietly _prop_to_local_w care_agree if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_careagree `"`r(mean)'"'
_desc_row4, handle(desc) label("Adult care at home: Agree") ///
    c1("`p_full_careagree'") c2("`p_g1_careagree'") c3("`p_g2_careagree'") c4("`p_g3_careagree'")

quietly _prop_to_local_w care_neither if samp_rq1 == 1 [pw=w_rq1]
local p_full_careneither `"`r(mean)'"'
quietly _prop_to_local_w care_neither if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_careneither `"`r(mean)'"'
quietly _prop_to_local_w care_neither if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_careneither `"`r(mean)'"'
quietly _prop_to_local_w care_neither if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_careneither `"`r(mean)'"'
_desc_row4, handle(desc) label("Adult care at home: Neither agree nor disagree") ///
    c1("`p_full_careneither'") c2("`p_g1_careneither'") c3("`p_g2_careneither'") c4("`p_g3_careneither'")

quietly _prop_to_local_w care_disagree if samp_rq1 == 1 [pw=w_rq1]
local p_full_caredisagree `"`r(mean)'"'
quietly _prop_to_local_w care_disagree if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_caredisagree `"`r(mean)'"'
quietly _prop_to_local_w care_disagree if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_caredisagree `"`r(mean)'"'
quietly _prop_to_local_w care_disagree if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_caredisagree `"`r(mean)'"'
_desc_row4, handle(desc) label("Adult care at home: Disagree") ///
    c1("`p_full_caredisagree'") c2("`p_g1_caredisagree'") c3("`p_g2_caredisagree'") c4("`p_g3_caredisagree'")

quietly _prop_to_local_w care_sdisagree if samp_rq1 == 1 [pw=w_rq1]
local p_full_caresdisagree `"`r(mean)'"'
quietly _prop_to_local_w care_sdisagree if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_caresdisagree `"`r(mean)'"'
quietly _prop_to_local_w care_sdisagree if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_caresdisagree `"`r(mean)'"'
quietly _prop_to_local_w care_sdisagree if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_caresdisagree `"`r(mean)'"'
_desc_row4, handle(desc) label("Adult care at home: Strongly disagree") ///
    c1("`p_full_caresdisagree'") c2("`p_g1_caresdisagree'") c3("`p_g2_caresdisagree'") c4("`p_g3_caresdisagree'")

_italic_row4, handle(desc) text("Gambling motives")
quietly _prop_to_local_w Motive1 if samp_rq1 == 1 [pw=w_rq1]
local p_full_m1 `"`r(mean)'"'
quietly _prop_to_local_w Motive1 if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_m1 `"`r(mean)'"'
quietly _prop_to_local_w Motive1 if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_m1 `"`r(mean)'"'
quietly _prop_to_local_w Motive1 if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_m1 `"`r(mean)'"'
_desc_row4, handle(desc) label("Monetary motive") ///
    c1("`p_full_m1'") c2("`p_g1_m1'") c3("`p_g2_m1'") c4("`p_g3_m1'")

quietly _prop_to_local_w Motive2 if samp_rq1 == 1 [pw=w_rq1]
local p_full_m2 `"`r(mean)'"'
quietly _prop_to_local_w Motive2 if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_m2 `"`r(mean)'"'
quietly _prop_to_local_w Motive2 if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_m2 `"`r(mean)'"'
quietly _prop_to_local_w Motive2 if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_m2 `"`r(mean)'"'
_desc_row4, handle(desc) label("Entertainment motive") ///
    c1("`p_full_m2'") c2("`p_g1_m2'") c3("`p_g2_m2'") c4("`p_g3_m2'")

quietly _prop_to_local_w Motive3 if samp_rq1 == 1 [pw=w_rq1]
local p_full_m3 `"`r(mean)'"'
quietly _prop_to_local_w Motive3 if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_m3 `"`r(mean)'"'
quietly _prop_to_local_w Motive3 if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_m3 `"`r(mean)'"'
quietly _prop_to_local_w Motive3 if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_m3 `"`r(mean)'"'
_desc_row4, handle(desc) label("Loneliness motive") ///
    c1("`p_full_m3'") c2("`p_g1_m3'") c3("`p_g2_m3'") c4("`p_g3_m3'")

quietly _prop_to_local_w Motive4 if samp_rq1 == 1 [pw=w_rq1]
local p_full_m4 `"`r(mean)'"'
quietly _prop_to_local_w Motive4 if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_m4 `"`r(mean)'"'
quietly _prop_to_local_w Motive4 if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_m4 `"`r(mean)'"'
quietly _prop_to_local_w Motive4 if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_m4 `"`r(mean)'"'
_desc_row4, handle(desc) label("Cognitive motive") ///
    c1("`p_full_m4'") c2("`p_g1_m4'") c3("`p_g2_m4'") c4("`p_g3_m4'")

quietly _prop_to_local_w Motive5 if samp_rq1 == 1 [pw=w_rq1]
local p_full_m5 `"`r(mean)'"'
quietly _prop_to_local_w Motive5 if samp_rq1 == 1 & g1_any == 1 [pw=w_rq1]
local p_g1_m5 `"`r(mean)'"'
quietly _prop_to_local_w Motive5 if samp_rq1 == 1 & g2_any == 1 [pw=w_rq1]
local p_g2_m5 `"`r(mean)'"'
quietly _prop_to_local_w Motive5 if samp_rq1 == 1 & g3_any == 1 [pw=w_rq1]
local p_g3_m5 `"`r(mean)'"'
_desc_row4, handle(desc) label("Boredom motive") ///
    c1("`p_full_m5'") c2("`p_g1_m5'") c3("`p_g2_m5'") c4("`p_g3_m5'")

file write desc "\midrule" _n
quietly count if samp_rq1 == 1
local n_p_full : display %9.0fc r(N)
quietly count if samp_rq1 == 1 & g1_any == 1
local n_p_g1 : display %9.0fc r(N)
quietly count if samp_rq1 == 1 & g2_any == 1
local n_p_g2 : display %9.0fc r(N)
quietly count if samp_rq1 == 1 & g3_any == 1
local n_p_g3 : display %9.0fc r(N)
_desc_row4, handle(desc) label("Observations") ///
    c1("`n_p_full'") c2("`n_p_g1'") c3("`n_p_g2'") c4("`n_p_g3'")

_panel_title4, handle(desc) text("Panel B. Harm sample")

_italic_row4, handle(desc) text("Outcome and key regressors")
quietly _mean_to_local_w dsm_total if samp_main == 1 [pw=w_main]
local h_full_dsm `"`r(mean)'"'
quietly _mean_to_local_w dsm_total if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_dsm `"`r(mean)'"'
quietly _mean_to_local_w dsm_total if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_dsm `"`r(mean)'"'
quietly _mean_to_local_w dsm_total if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_dsm `"`r(mean)'"'
_desc_row4, handle(desc) label("DSM-IV-MR-J total score") ///
    c1("`h_full_dsm'") c2("`h_g1_dsm'") c3("`h_g2_dsm'") c4("`h_g3_dsm'")

quietly _mean_to_local_w Exactage if samp_main == 1 [pw=w_main]
local h_full_exactage `"`r(mean)'"'
quietly _mean_to_local_w Exactage if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_exactage `"`r(mean)'"'
quietly _mean_to_local_w Exactage if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_exactage `"`r(mean)'"'
quietly _mean_to_local_w Exactage if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_exactage `"`r(mean)'"'
_desc_row4, handle(desc) label("Exact age") ///
    c1("`h_full_exactage'") c2("`h_g1_exactage'") c3("`h_g2_exactage'") c4("`h_g3_exactage'")

_italic_row4, handle(desc) text("Participation variables")
quietly _prop_to_local_w g1_any if samp_main == 1 [pw=w_main]
local h_full_g1 `"`r(mean)'"'
quietly _prop_to_local_w g1_any if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_g1 `"`r(mean)'"'
quietly _prop_to_local_w g1_any if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_g1 `"`r(mean)'"'
quietly _prop_to_local_w g1_any if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_g1 `"`r(mean)'"'
_desc_row4, handle(desc) label("Arcade gambling (any)") ///
    c1("`h_full_g1'") c2("`h_g1_g1'") c3("`h_g2_g1'") c4("`h_g3_g1'")

quietly _prop_to_local_w g2_any if samp_main == 1 [pw=w_main]
local h_full_g2 `"`r(mean)'"'
quietly _prop_to_local_w g2_any if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_g2 `"`r(mean)'"'
quietly _prop_to_local_w g2_any if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_g2 `"`r(mean)'"'
quietly _prop_to_local_w g2_any if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_g2 `"`r(mean)'"'
_desc_row4, handle(desc) label("Informal gambling (any)") ///
    c1("`h_full_g2'") c2("`h_g1_g2'") c3("`h_g2_g2'") c4("`h_g3_g2'")

quietly _prop_to_local_w g3_any if samp_main == 1 [pw=w_main]
local h_full_g3 `"`r(mean)'"'
quietly _prop_to_local_w g3_any if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_g3 `"`r(mean)'"'
quietly _prop_to_local_w g3_any if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_g3 `"`r(mean)'"'
quietly _prop_to_local_w g3_any if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_g3 `"`r(mean)'"'
_desc_row4, handle(desc) label("Age-restricted gambling (any)") ///
    c1("`h_full_g3'") c2("`h_g1_g3'") c3("`h_g2_g3'") c4("`h_g3_g3'")

_italic_row4, handle(desc) text("Demographic variables")
quietly _prop_to_local_w female if samp_main == 1 [pw=w_main]
local h_full_female `"`r(mean)'"'
quietly _prop_to_local_w female if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_female `"`r(mean)'"'
quietly _prop_to_local_w female if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_female `"`r(mean)'"'
quietly _prop_to_local_w female if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_female `"`r(mean)'"'
_desc_row4, handle(desc) label("Girl/female") ///
    c1("`h_full_female'") c2("`h_g1_female'") c3("`h_g2_female'") c4("`h_g3_female'")

quietly _prop_to_local_w eth_white if samp_main == 1 [pw=w_main]
local h_full_white `"`r(mean)'"'
quietly _prop_to_local_w eth_white if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_white `"`r(mean)'"'
quietly _prop_to_local_w eth_white if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_white `"`r(mean)'"'
quietly _prop_to_local_w eth_white if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_white `"`r(mean)'"'
_desc_row4, handle(desc) label("White") ///
    c1("`h_full_white'") c2("`h_g1_white'") c3("`h_g2_white'") c4("`h_g3_white'")

quietly _prop_to_local_w eth_black if samp_main == 1 [pw=w_main]
local h_full_black `"`r(mean)'"'
quietly _prop_to_local_w eth_black if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_black `"`r(mean)'"'
quietly _prop_to_local_w eth_black if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_black `"`r(mean)'"'
quietly _prop_to_local_w eth_black if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_black `"`r(mean)'"'
_desc_row4, handle(desc) label("Black") ///
    c1("`h_full_black'") c2("`h_g1_black'") c3("`h_g2_black'") c4("`h_g3_black'")

quietly _prop_to_local_w eth_asian if samp_main == 1 [pw=w_main]
local h_full_asian `"`r(mean)'"'
quietly _prop_to_local_w eth_asian if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_asian `"`r(mean)'"'
quietly _prop_to_local_w eth_asian if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_asian `"`r(mean)'"'
quietly _prop_to_local_w eth_asian if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_asian `"`r(mean)'"'
_desc_row4, handle(desc) label("Asian") ///
    c1("`h_full_asian'") c2("`h_g1_asian'") c3("`h_g2_asian'") c4("`h_g3_asian'")

quietly _prop_to_local_w eth_mixed if samp_main == 1 [pw=w_main]
local h_full_mixed `"`r(mean)'"'
quietly _prop_to_local_w eth_mixed if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_mixed `"`r(mean)'"'
quietly _prop_to_local_w eth_mixed if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_mixed `"`r(mean)'"'
quietly _prop_to_local_w eth_mixed if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_mixed `"`r(mean)'"'
_desc_row4, handle(desc) label("Mixed") ///
    c1("`h_full_mixed'") c2("`h_g1_mixed'") c3("`h_g2_mixed'") c4("`h_g3_mixed'")

quietly _prop_to_local_w eth_other if samp_main == 1 [pw=w_main]
local h_full_othereth `"`r(mean)'"'
quietly _prop_to_local_w eth_other if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_othereth `"`r(mean)'"'
quietly _prop_to_local_w eth_other if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_othereth `"`r(mean)'"'
quietly _prop_to_local_w eth_other if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_othereth `"`r(mean)'"'
_desc_row4, handle(desc) label("Other ethnicity") ///
    c1("`h_full_othereth'") c2("`h_g1_othereth'") c3("`h_g2_othereth'") c4("`h_g3_othereth'")

quietly _prop_to_local_w imd_medium if samp_main == 1 [pw=w_main]
local h_full_imdmed `"`r(mean)'"'
quietly _prop_to_local_w imd_medium if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_imdmed `"`r(mean)'"'
quietly _prop_to_local_w imd_medium if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_imdmed `"`r(mean)'"'
quietly _prop_to_local_w imd_medium if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_imdmed `"`r(mean)'"'
_desc_row4, handle(desc) label("Medium deprivation") ///
    c1("`h_full_imdmed'") c2("`h_g1_imdmed'") c3("`h_g2_imdmed'") c4("`h_g3_imdmed'")

quietly _prop_to_local_w imd_least if samp_main == 1 [pw=w_main]
local h_full_imdleast `"`r(mean)'"'
quietly _prop_to_local_w imd_least if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_imdleast `"`r(mean)'"'
quietly _prop_to_local_w imd_least if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_imdleast `"`r(mean)'"'
quietly _prop_to_local_w imd_least if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_imdleast `"`r(mean)'"'
_desc_row4, handle(desc) label("Least deprived") ///
    c1("`h_full_imdleast'") c2("`h_g1_imdleast'") c3("`h_g2_imdleast'") c4("`h_g3_imdleast'")

_italic_row4, handle(desc) text("Family environment variables")
quietly _prop_to_local_w famgam_yes if samp_main == 1 [pw=w_main]
local h_full_famgam `"`r(mean)'"'
quietly _prop_to_local_w famgam_yes if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_famgam `"`r(mean)'"'
quietly _prop_to_local_w famgam_yes if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_famgam `"`r(mean)'"'
quietly _prop_to_local_w famgam_yes if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_famgam `"`r(mean)'"'
_desc_row4, handle(desc) label("Family gambling exposure") ///
    c1("`h_full_famgam'") c2("`h_g1_famgam'") c3("`h_g2_famgam'") c4("`h_g3_famgam'")

quietly _prop_to_local_w care_agree if samp_main == 1 [pw=w_main]
local h_full_careagree `"`r(mean)'"'
quietly _prop_to_local_w care_agree if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_careagree `"`r(mean)'"'
quietly _prop_to_local_w care_agree if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_careagree `"`r(mean)'"'
quietly _prop_to_local_w care_agree if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_careagree `"`r(mean)'"'
_desc_row4, handle(desc) label("Adult care at home: Agree") ///
    c1("`h_full_careagree'") c2("`h_g1_careagree'") c3("`h_g2_careagree'") c4("`h_g3_careagree'")

quietly _prop_to_local_w care_neither if samp_main == 1 [pw=w_main]
local h_full_careneither `"`r(mean)'"'
quietly _prop_to_local_w care_neither if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_careneither `"`r(mean)'"'
quietly _prop_to_local_w care_neither if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_careneither `"`r(mean)'"'
quietly _prop_to_local_w care_neither if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_careneither `"`r(mean)'"'
_desc_row4, handle(desc) label("Adult care at home: Neither agree nor disagree") ///
    c1("`h_full_careneither'") c2("`h_g1_careneither'") c3("`h_g2_careneither'") c4("`h_g3_careneither'")

quietly _prop_to_local_w care_disagree if samp_main == 1 [pw=w_main]
local h_full_caredisagree `"`r(mean)'"'
quietly _prop_to_local_w care_disagree if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_caredisagree `"`r(mean)'"'
quietly _prop_to_local_w care_disagree if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_caredisagree `"`r(mean)'"'
quietly _prop_to_local_w care_disagree if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_caredisagree `"`r(mean)'"'
_desc_row4, handle(desc) label("Adult care at home: Disagree") ///
    c1("`h_full_caredisagree'") c2("`h_g1_caredisagree'") c3("`h_g2_caredisagree'") c4("`h_g3_caredisagree'")

quietly _prop_to_local_w care_sdisagree if samp_main == 1 [pw=w_main]
local h_full_caresdisagree `"`r(mean)'"'
quietly _prop_to_local_w care_sdisagree if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_caresdisagree `"`r(mean)'"'
quietly _prop_to_local_w care_sdisagree if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_caresdisagree `"`r(mean)'"'
quietly _prop_to_local_w care_sdisagree if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_caresdisagree `"`r(mean)'"'
_desc_row4, handle(desc) label("Adult care at home: Strongly disagree") ///
    c1("`h_full_caresdisagree'") c2("`h_g1_caresdisagree'") c3("`h_g2_caresdisagree'") c4("`h_g3_caresdisagree'")

_italic_row4, handle(desc) text("Gambling motives")
quietly _prop_to_local_w Motive1 if samp_main == 1 [pw=w_main]
local h_full_m1 `"`r(mean)'"'
quietly _prop_to_local_w Motive1 if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_m1 `"`r(mean)'"'
quietly _prop_to_local_w Motive1 if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_m1 `"`r(mean)'"'
quietly _prop_to_local_w Motive1 if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_m1 `"`r(mean)'"'
_desc_row4, handle(desc) label("Monetary motive") ///
    c1("`h_full_m1'") c2("`h_g1_m1'") c3("`h_g2_m1'") c4("`h_g3_m1'")

quietly _prop_to_local_w Motive2 if samp_main == 1 [pw=w_main]
local h_full_m2 `"`r(mean)'"'
quietly _prop_to_local_w Motive2 if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_m2 `"`r(mean)'"'
quietly _prop_to_local_w Motive2 if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_m2 `"`r(mean)'"'
quietly _prop_to_local_w Motive2 if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_m2 `"`r(mean)'"'
_desc_row4, handle(desc) label("Entertainment motive") ///
    c1("`h_full_m2'") c2("`h_g1_m2'") c3("`h_g2_m2'") c4("`h_g3_m2'")

quietly _prop_to_local_w Motive3 if samp_main == 1 [pw=w_main]
local h_full_m3 `"`r(mean)'"'
quietly _prop_to_local_w Motive3 if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_m3 `"`r(mean)'"'
quietly _prop_to_local_w Motive3 if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_m3 `"`r(mean)'"'
quietly _prop_to_local_w Motive3 if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_m3 `"`r(mean)'"'
_desc_row4, handle(desc) label("Loneliness motive") ///
    c1("`h_full_m3'") c2("`h_g1_m3'") c3("`h_g2_m3'") c4("`h_g3_m3'")

quietly _prop_to_local_w Motive4 if samp_main == 1 [pw=w_main]
local h_full_m4 `"`r(mean)'"'
quietly _prop_to_local_w Motive4 if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_m4 `"`r(mean)'"'
quietly _prop_to_local_w Motive4 if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_m4 `"`r(mean)'"'
quietly _prop_to_local_w Motive4 if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_m4 `"`r(mean)'"'
_desc_row4, handle(desc) label("Cognitive motive") ///
    c1("`h_full_m4'") c2("`h_g1_m4'") c3("`h_g2_m4'") c4("`h_g3_m4'")

quietly _prop_to_local_w Motive5 if samp_main == 1 [pw=w_main]
local h_full_m5 `"`r(mean)'"'
quietly _prop_to_local_w Motive5 if samp_main == 1 & g1_any == 1 [pw=w_main]
local h_g1_m5 `"`r(mean)'"'
quietly _prop_to_local_w Motive5 if samp_main == 1 & g2_any == 1 [pw=w_main]
local h_g2_m5 `"`r(mean)'"'
quietly _prop_to_local_w Motive5 if samp_main == 1 & g3_any == 1 [pw=w_main]
local h_g3_m5 `"`r(mean)'"'
_desc_row4, handle(desc) label("Boredom motive") ///
    c1("`h_full_m5'") c2("`h_g1_m5'") c3("`h_g2_m5'") c4("`h_g3_m5'")

file write desc "\midrule" _n
quietly count if samp_main == 1
local n_h_full : display %9.0fc r(N)
quietly count if samp_main == 1 & g1_any == 1
local n_h_g1 : display %9.0fc r(N)
quietly count if samp_main == 1 & g2_any == 1
local n_h_g2 : display %9.0fc r(N)
quietly count if samp_main == 1 & g3_any == 1
local n_h_g3 : display %9.0fc r(N)
_desc_row4, handle(desc) label("Observations") ///
    c1("`n_h_full'") c2("`n_h_g1'") c3("`n_h_g2'") c4("`n_h_g3'")

_write_table_close, handle(desc) ///
    note("Panel A is computed within the participation analysis sample and Panel B is computed within the harm analysis sample. Entries are survey-weighted means for continuous variables and survey-weighted proportions for indicator variables. Arcade gambling, informal gambling, and age-restricted gambling are overlapping indicators rather than mutually exclusive categories, so respondents may appear in more than one gambling-group column. Unweighted sample counts are reported in the last row of each panel.")

file close desc

*===============================================================================
* 4. Estimate main participation models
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
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd ///
    1.famgam_yes 2.adultcaresx 3.adultcaresx 4.adultcaresx 5.adultcaresx ///
    1.Motive1 1.Motive2 1.Motive3 1.Motive4 1.Motive5 2023.survey_year 2024.survey_year) post
estimates store part_arcade_full

quietly probit g2_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd ///
    1.famgam_yes 2.adultcaresx 3.adultcaresx 4.adultcaresx 5.adultcaresx ///
    1.Motive1 1.Motive2 1.Motive3 1.Motive4 1.Motive5 2023.survey_year 2024.survey_year) post
estimates store part_informal_full

quietly probit g3_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd ///
    1.famgam_yes 2.adultcaresx 3.adultcaresx 4.adultcaresx 5.adultcaresx ///
    1.Motive1 1.Motive2 1.Motive3 1.Motive4 1.Motive5 2023.survey_year 2024.survey_year) post
estimates store part_reg_full

quietly probit g1_any c.Exactage i.gender i.Ethnicity i.imd [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd) post
estimates store g1_s1

quietly probit g1_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd ///
    1.famgam_yes 2.adultcaresx 3.adultcaresx 4.adultcaresx 5.adultcaresx) post
estimates store g1_s2

quietly probit g1_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd ///
    1.famgam_yes 2.adultcaresx 3.adultcaresx 4.adultcaresx 5.adultcaresx ///
    1.Motive1 1.Motive2 1.Motive3 1.Motive4 1.Motive5) post
estimates store g1_s3

quietly probit g2_any c.Exactage i.gender i.Ethnicity i.imd [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd) post
estimates store g2_s1

quietly probit g2_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd ///
    1.famgam_yes 2.adultcaresx 3.adultcaresx 4.adultcaresx 5.adultcaresx) post
estimates store g2_s2

quietly probit g2_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd ///
    1.famgam_yes 2.adultcaresx 3.adultcaresx 4.adultcaresx 5.adultcaresx ///
    1.Motive1 1.Motive2 1.Motive3 1.Motive4 1.Motive5) post
estimates store g2_s3

quietly probit g3_any c.Exactage i.gender i.Ethnicity i.imd [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd) post
estimates store g3_s1

quietly probit g3_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd ///
    1.famgam_yes 2.adultcaresx 3.adultcaresx 4.adultcaresx 5.adultcaresx) post
estimates store g3_s2

quietly probit g3_any c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    [pw=w_rq1], vce(cluster school_cluster)
quietly margins, dydx(Exactage 2.gender 2.Ethnicity 3.Ethnicity 4.Ethnicity 5.Ethnicity 2.imd 3.imd ///
    1.famgam_yes 2.adultcaresx 3.adultcaresx 4.adultcaresx 5.adultcaresx ///
    1.Motive1 1.Motive2 1.Motive3 1.Motive4 1.Motive5) post
estimates store g3_s3

*===============================================================================
* 5. Estimate harm models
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
estimates store harm_ols_full

quietly nbreg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_main], vce(cluster school_cluster)
estimates store harm_nb_full_coef
quietly margins, dydx(1.g1_any 1.g2_any 1.g3_any) post
estimates store harm_nb_full_ame

quietly reg dsm_total i.g1_any i.g2_any i.g3_any [pw=w_main], vce(cluster school_cluster)
estimates store ho0
quietly nbreg dsm_total i.g1_any i.g2_any i.g3_any [pw=w_main], vce(cluster school_cluster)
estimates store hn0_coef
quietly margins, dydx(1.g1_any 1.g2_any 1.g3_any) post
estimates store hn0_ame

quietly reg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd [pw=w_main], vce(cluster school_cluster)
estimates store ho1
quietly nbreg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd [pw=w_main], vce(cluster school_cluster)
estimates store hn1_coef
quietly margins, dydx(1.g1_any 1.g2_any 1.g3_any) post
estimates store hn1_ame

quietly reg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx [pw=w_main], vce(cluster school_cluster)
estimates store ho2
quietly nbreg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx [pw=w_main], vce(cluster school_cluster)
estimates store hn2_coef
quietly margins, dydx(1.g1_any 1.g2_any 1.g3_any) post
estimates store hn2_ame

quietly reg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    [pw=w_main], vce(cluster school_cluster)
estimates store ho3
quietly nbreg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    [pw=w_main], vce(cluster school_cluster)
estimates store hn3_coef
quietly margins, dydx(1.g1_any 1.g2_any 1.g3_any) post
estimates store hn3_ame

quietly reg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_main], vce(cluster school_cluster)
estimates store ho4
quietly nbreg dsm_total i.g1_any i.g2_any i.g3_any ///
    c.Exactage i.gender i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 ///
    i.survey_year [pw=w_main], vce(cluster school_cluster)
estimates store hn4_coef
quietly margins, dydx(1.g1_any 1.g2_any 1.g3_any) post
estimates store hn4_ame

*===============================================================================
* 6. Estimate multivariate probit models
*===============================================================================

use "${processed}/ypgs_2022_2024_common_analysis.dta", clear
capture which mvprobit
if _rc != 0 {
    di as error "mvprobit is not installed. Table_4_mvprobit_main.tex and Table_A5_mvprobit_full.tex will not be produced."
}
else {
    keep if samp_rq1 == 1

    assert problem1 == 1
    assert !missing(g1_any, g2_any, g3_any)
    assert !missing(Exactage, gender, Ethnicity, imd, famgam_yes, adultcaresx)
    assert !missing(Motive1, Motive2, Motive3, Motive4, Motive5)
    assert !missing(survey_year, school_cluster, w_rq1)
    assert w_rq1 > 0

    quietly mvprobit ///
        (g1_any = c.Exactage i.gender i.Ethnicity i.imd) ///
        (g2_any = c.Exactage i.gender i.Ethnicity i.imd) ///
        (g3_any = c.Exactage i.gender i.Ethnicity i.imd) ///
        [pw=w_rq1], vce(cluster school_cluster) draws(500)
    estimates store mvp_s1

    quietly mvprobit ///
        (g1_any = c.Exactage i.gender i.Ethnicity i.imd i.famgam_yes i.adultcaresx) ///
        (g2_any = c.Exactage i.gender i.Ethnicity i.imd i.famgam_yes i.adultcaresx) ///
        (g3_any = c.Exactage i.gender i.Ethnicity i.imd i.famgam_yes i.adultcaresx) ///
        [pw=w_rq1], vce(cluster school_cluster) draws(500)
    estimates store mvp_s2

    quietly mvprobit ///
        (g1_any = c.Exactage i.gender i.Ethnicity i.imd i.famgam_yes i.adultcaresx i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 i.survey_year) ///
        (g2_any = c.Exactage i.gender i.Ethnicity i.imd i.famgam_yes i.adultcaresx i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 i.survey_year) ///
        (g3_any = c.Exactage i.gender i.Ethnicity i.imd i.famgam_yes i.adultcaresx i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 i.survey_year) ///
        [pw=w_rq1], vce(cluster school_cluster) draws(500)
    estimates store mvp_s3
    estimates store mvp_full

    quietly estimates restore mvp_full

    test [atrho21]_cons = 0
    scalar p_rho21   = r(p)
    scalar chi_rho21 = r(chi2)

    test [atrho31]_cons = 0
    scalar p_rho31   = r(p)
    scalar chi_rho31 = r(chi2)

    test [atrho32]_cons = 0
    scalar p_rho32   = r(p)
    scalar chi_rho32 = r(chi2)

    test ([atrho21]_cons = 0) ([atrho31]_cons = 0) ([atrho32]_cons = 0)
    scalar p_rho_joint   = r(p)
    scalar chi_rho_joint = r(chi2)

    scalar rho21 = tanh(_b[/atrho21])
    scalar rho31 = tanh(_b[/atrho31])
    scalar rho32 = tanh(_b[/atrho32])

    local rho21_txt     : display %9.3f scalar(rho21)
    local rho31_txt     : display %9.3f scalar(rho31)
    local rho32_txt     : display %9.3f scalar(rho32)
    local chi_rho21_txt : display %9.2f scalar(chi_rho21)
    local chi_rho31_txt : display %9.2f scalar(chi_rho31)
    local chi_rho32_txt : display %9.2f scalar(chi_rho32)
    local chi_joint_txt : display %9.2f scalar(chi_rho_joint)
    local p_rho21_txt   : display %9.3f scalar(p_rho21)
    local p_rho31_txt   : display %9.3f scalar(p_rho31)
    local p_rho32_txt   : display %9.3f scalar(p_rho32)
    local p_joint_txt   : display %9.3f scalar(p_rho_joint)
}

*===============================================================================
* 7. Table 2. Participation main table
*===============================================================================

file open partmain using "out/Table_2_participation_main.tex", write replace text

_write_table_open3, handle(partmain) ///
    caption("Participation models: average marginal effects") ///
    label("tab:participation_main")

file write partmain " & Arcade gambling & Informal gambling & Age-restricted gambling \\\\" _n

_coef_row3, handle(partmain) label("Exact age") ///
    model1(part_arcade_full) coef1("Exactage") ///
    model2(part_informal_full) coef2("Exactage") ///
    model3(part_reg_full) coef3("Exactage")

_coef_row3, handle(partmain) label("Girl/female") ///
    model1(part_arcade_full) coef1("2.gender") ///
    model2(part_informal_full) coef2("2.gender") ///
    model3(part_reg_full) coef3("2.gender")

_coef_row3, handle(partmain) label("Black") ///
    model1(part_arcade_full) coef1("2.Ethnicity") ///
    model2(part_informal_full) coef2("2.Ethnicity") ///
    model3(part_reg_full) coef3("2.Ethnicity")

_coef_row3, handle(partmain) label("Asian") ///
    model1(part_arcade_full) coef1("3.Ethnicity") ///
    model2(part_informal_full) coef2("3.Ethnicity") ///
    model3(part_reg_full) coef3("3.Ethnicity")

_coef_row3, handle(partmain) label("Mixed") ///
    model1(part_arcade_full) coef1("4.Ethnicity") ///
    model2(part_informal_full) coef2("4.Ethnicity") ///
    model3(part_reg_full) coef3("4.Ethnicity")

_coef_row3, handle(partmain) label("Other ethnicity") ///
    model1(part_arcade_full) coef1("5.Ethnicity") ///
    model2(part_informal_full) coef2("5.Ethnicity") ///
    model3(part_reg_full) coef3("5.Ethnicity")

_coef_row3, handle(partmain) label("Medium deprivation") ///
    model1(part_arcade_full) coef1("2.imd") ///
    model2(part_informal_full) coef2("2.imd") ///
    model3(part_reg_full) coef3("2.imd")

_coef_row3, handle(partmain) label("Least deprived") ///
    model1(part_arcade_full) coef1("3.imd") ///
    model2(part_informal_full) coef2("3.imd") ///
    model3(part_reg_full) coef3("3.imd")

_coef_row3, handle(partmain) label("Family gambling exposure") ///
    model1(part_arcade_full) coef1("1.famgam_yes") ///
    model2(part_informal_full) coef2("1.famgam_yes") ///
    model3(part_reg_full) coef3("1.famgam_yes")

_coef_row3, handle(partmain) label("Adult care at home: Agree") ///
    model1(part_arcade_full) coef1("2.adultcaresx") ///
    model2(part_informal_full) coef2("2.adultcaresx") ///
    model3(part_reg_full) coef3("2.adultcaresx")

_coef_row3, handle(partmain) label("Adult care at home: Neither agree nor disagree") ///
    model1(part_arcade_full) coef1("3.adultcaresx") ///
    model2(part_informal_full) coef2("3.adultcaresx") ///
    model3(part_reg_full) coef3("3.adultcaresx")

_coef_row3, handle(partmain) label("Adult care at home: Disagree") ///
    model1(part_arcade_full) coef1("4.adultcaresx") ///
    model2(part_informal_full) coef2("4.adultcaresx") ///
    model3(part_reg_full) coef3("4.adultcaresx")

_coef_row3, handle(partmain) label("Adult care at home: Strongly disagree") ///
    model1(part_arcade_full) coef1("5.adultcaresx") ///
    model2(part_informal_full) coef2("5.adultcaresx") ///
    model3(part_reg_full) coef3("5.adultcaresx")

_coef_row3, handle(partmain) label("Monetary motive") ///
    model1(part_arcade_full) coef1("1.Motive1") ///
    model2(part_informal_full) coef2("1.Motive1") ///
    model3(part_reg_full) coef3("1.Motive1")

_coef_row3, handle(partmain) label("Entertainment motive") ///
    model1(part_arcade_full) coef1("1.Motive2") ///
    model2(part_informal_full) coef2("1.Motive2") ///
    model3(part_reg_full) coef3("1.Motive2")

_coef_row3, handle(partmain) label("Loneliness motive") ///
    model1(part_arcade_full) coef1("1.Motive3") ///
    model2(part_informal_full) coef2("1.Motive3") ///
    model3(part_reg_full) coef3("1.Motive3")

_coef_row3, handle(partmain) label("Cognitive motive") ///
    model1(part_arcade_full) coef1("1.Motive4") ///
    model2(part_informal_full) coef2("1.Motive4") ///
    model3(part_reg_full) coef3("1.Motive4")

_coef_row3, handle(partmain) label("Boredom motive") ///
    model1(part_arcade_full) coef1("1.Motive5") ///
    model2(part_informal_full) coef2("1.Motive5") ///
    model3(part_reg_full) coef3("1.Motive5")

_coef_row3, handle(partmain) label("Survey year 2023") ///
    model1(part_arcade_full) coef1("2023.survey_year") ///
    model2(part_informal_full) coef2("2023.survey_year") ///
    model3(part_reg_full) coef3("2023.survey_year")

_coef_row3, handle(partmain) label("Survey year 2024") ///
    model1(part_arcade_full) coef1("2024.survey_year") ///
    model2(part_informal_full) coef2("2024.survey_year") ///
    model3(part_reg_full) coef3("2024.survey_year")

file write partmain "\midrule" _n
_stat_row3, handle(partmain) label("Observations") ///
    model1(part_arcade_full) stat1("N") ///
    model2(part_informal_full) stat2("N") ///
    model3(part_reg_full) stat3("N")

_write_table_close, handle(partmain) ///
    note("Entries are average marginal effects from complete-case probit models. Standard errors are clustered at the wave-specific school level. Omitted categories are boy/male, white ethnicity, the most deprived group, strongly agree for adult care at home, and survey year 2022. The three outcomes are overlapping rather than mutually exclusive.")

file close partmain

*===============================================================================
* 8. Table 3. Harm main table
*===============================================================================

file open harmmain using "out/Table_3_harm_main.tex", write replace text

_write_table_open5, handle(harmmain) ///
    caption("Progressive harm specifications") ///
    label("tab:harm_main")

file write harmmain " & (1) No controls & (2) + Demographics & (3) + Family & (4) + Motives & (5) Full \\\\" _n

_panel_title5, handle(harmmain) text("Panel A. OLS")

_coef_row5, handle(harmmain) label("Arcade gambling (any)") ///
    model1(ho0) coef1("1.g1_any") model2(ho1) coef2("1.g1_any") model3(ho2) coef3("1.g1_any") model4(ho3) coef4("1.g1_any") model5(ho4) coef5("1.g1_any")
_coef_row5, handle(harmmain) label("Informal gambling (any)") ///
    model1(ho0) coef1("1.g2_any") model2(ho1) coef2("1.g2_any") model3(ho2) coef3("1.g2_any") model4(ho3) coef4("1.g2_any") model5(ho4) coef5("1.g2_any")
_coef_row5, handle(harmmain) label("Age-restricted gambling (any)") ///
    model1(ho0) coef1("1.g3_any") model2(ho1) coef2("1.g3_any") model3(ho2) coef3("1.g3_any") model4(ho3) coef4("1.g3_any") model5(ho4) coef5("1.g3_any")

file write harmmain "\midrule" _n
_yesno_row5, handle(harmmain) label("Demographic controls") ///
    c1("No") c2("Yes") c3("Yes") c4("Yes") c5("Yes")
_yesno_row5, handle(harmmain) label("Family environment controls") ///
    c1("No") c2("No") c3("Yes") c4("Yes") c5("Yes")
_yesno_row5, handle(harmmain) label("Gambling motives controls") ///
    c1("No") c2("No") c3("No") c4("Yes") c5("Yes")
_yesno_row5, handle(harmmain) label("Survey year fixed effects") ///
    c1("No") c2("No") c3("No") c4("No") c5("Yes")

_stat_row5, handle(harmmain) label("Observations") ///
    model1(ho0) stat1("N") model2(ho1) stat2("N") model3(ho2) stat3("N") model4(ho3) stat4("N") model5(ho4) stat5("N")
_stat_row5, handle(harmmain) label("R-squared") ///
    model1(ho0) stat1("r2") model2(ho1) stat2("r2") model3(ho2) stat3("r2") model4(ho3) stat4("r2") model5(ho4) stat5("r2")

_panel_title5, handle(harmmain) text("Panel B. Negative binomial average marginal effects")

_coef_row5, handle(harmmain) label("Arcade gambling (any)") ///
    model1(hn0_ame) coef1("1.g1_any") model2(hn1_ame) coef2("1.g1_any") model3(hn2_ame) coef3("1.g1_any") model4(hn3_ame) coef4("1.g1_any") model5(hn4_ame) coef5("1.g1_any")
_coef_row5, handle(harmmain) label("Informal gambling (any)") ///
    model1(hn0_ame) coef1("1.g2_any") model2(hn1_ame) coef2("1.g2_any") model3(hn2_ame) coef3("1.g2_any") model4(hn3_ame) coef4("1.g2_any") model5(hn4_ame) coef5("1.g2_any")
_coef_row5, handle(harmmain) label("Age-restricted gambling (any)") ///
    model1(hn0_ame) coef1("1.g3_any") model2(hn1_ame) coef2("1.g3_any") model3(hn2_ame) coef3("1.g3_any") model4(hn3_ame) coef4("1.g3_any") model5(hn4_ame) coef5("1.g3_any")

file write harmmain "\midrule" _n
_yesno_row5, handle(harmmain) label("Demographic controls") ///
    c1("No") c2("Yes") c3("Yes") c4("Yes") c5("Yes")
_yesno_row5, handle(harmmain) label("Family environment controls") ///
    c1("No") c2("No") c3("Yes") c4("Yes") c5("Yes")
_yesno_row5, handle(harmmain) label("Gambling motives controls") ///
    c1("No") c2("No") c3("No") c4("Yes") c5("Yes")
_yesno_row5, handle(harmmain) label("Survey year fixed effects") ///
    c1("No") c2("No") c3("No") c4("No") c5("Yes")

_stat_row5, handle(harmmain) label("Observations") ///
    model1(hn0_coef) stat1("N") model2(hn1_coef) stat2("N") model3(hn2_coef) stat3("N") model4(hn3_coef) stat4("N") model5(hn4_coef) stat5("N")
_stat_row5, handle(harmmain) label("Pseudo R-squared") ///
    model1(hn0_coef) stat1("r2_p") model2(hn1_coef) stat2("r2_p") model3(hn2_coef) stat3("r2_p") model4(hn3_coef) stat4("r2_p") model5(hn4_coef) stat5("r2_p")

_write_table_close, handle(harmmain) ///
    note("Panel A reports OLS coefficients and Panel B reports average marginal effects from negative binomial models for DSM-IV-MR-J total score. Standard errors are clustered at the wave-specific school level. The main independent variables are indicators for any arcade gambling, any informal gambling, and any age-restricted gambling. Omitted categories are no participation in the respective gambling group, boy/male, white ethnicity, the most deprived group, strongly agree for adult care at home, and survey year 2022.")

file close harmmain

*===============================================================================
* 9. Table 4. MVProbit main table
*===============================================================================

capture estimates restore mvp_full
if _rc == 0 {

    file open mvpmain using "out/Table_4_mvprobit_main.tex", write replace text

    _write_table_open9, handle(mvpmain) ///
        caption("Trivariate multivariate probit: progressive specifications") ///
        label("tab:mvprobit_main")

    file write mvpmain " & \multicolumn{3}{c}{Arcade gambling} & \multicolumn{3}{c}{Informal gambling} & \multicolumn{3}{c}{Age-restricted gambling} \\\\" _n
    file write mvpmain "\cmidrule(lr){2-4} \cmidrule(lr){5-7} \cmidrule(lr){8-10}" _n
    file write mvpmain "Variable & I & II & III & I & II & III & I & II & III \\\\" _n
    file write mvpmain "\midrule" _n

    _coef_row9, handle(mvpmain) label("Exact age") ///
        model1(mvp_s1) coef1("g1_any:Exactage") model2(mvp_s2) coef2("g1_any:Exactage") model3(mvp_s3) coef3("g1_any:Exactage") ///
        model4(mvp_s1) coef4("g2_any:Exactage") model5(mvp_s2) coef5("g2_any:Exactage") model6(mvp_s3) coef6("g2_any:Exactage") ///
        model7(mvp_s1) coef7("g3_any:Exactage") model8(mvp_s2) coef8("g3_any:Exactage") model9(mvp_s3) coef9("g3_any:Exactage")

    _coef_row9, handle(mvpmain) label("Girl/female") ///
        model1(mvp_s1) coef1("g1_any:2.gender") model2(mvp_s2) coef2("g1_any:2.gender") model3(mvp_s3) coef3("g1_any:2.gender") ///
        model4(mvp_s1) coef4("g2_any:2.gender") model5(mvp_s2) coef5("g2_any:2.gender") model6(mvp_s3) coef6("g2_any:2.gender") ///
        model7(mvp_s1) coef7("g3_any:2.gender") model8(mvp_s2) coef8("g3_any:2.gender") model9(mvp_s3) coef9("g3_any:2.gender")

    _coef_row9, handle(mvpmain) label("Family gambling exposure") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("g1_any:1.famgam_yes") model3(mvp_s3) coef3("g1_any:1.famgam_yes") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("g2_any:1.famgam_yes") model6(mvp_s3) coef6("g2_any:1.famgam_yes") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("g3_any:1.famgam_yes") model9(mvp_s3) coef9("g3_any:1.famgam_yes")

    _coef_row9, handle(mvpmain) label("Adult care at home: Agree") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("g1_any:2.adultcaresx") model3(mvp_s3) coef3("g1_any:2.adultcaresx") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("g2_any:2.adultcaresx") model6(mvp_s3) coef6("g2_any:2.adultcaresx") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("g3_any:2.adultcaresx") model9(mvp_s3) coef9("g3_any:2.adultcaresx")

    _coef_row9, handle(mvpmain) label("Monetary motive") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("__blank__") model3(mvp_s3) coef3("g1_any:1.Motive1") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("__blank__") model6(mvp_s3) coef6("g2_any:1.Motive1") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("__blank__") model9(mvp_s3) coef9("g3_any:1.Motive1")

    _coef_row9, handle(mvpmain) label("Entertainment motive") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("__blank__") model3(mvp_s3) coef3("g1_any:1.Motive2") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("__blank__") model6(mvp_s3) coef6("g2_any:1.Motive2") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("__blank__") model9(mvp_s3) coef9("g3_any:1.Motive2")

    file write mvpmain "\midrule" _n

    _yesno_row9, handle(mvpmain) label("Demographic controls") ///
        c1("Yes") c2("Yes") c3("Yes") c4("Yes") c5("Yes") c6("Yes") c7("Yes") c8("Yes") c9("Yes")
    _yesno_row9, handle(mvpmain) label("Family environment controls") ///
        c1("No") c2("Yes") c3("Yes") c4("No") c5("Yes") c6("Yes") c7("No") c8("Yes") c9("Yes")
    _yesno_row9, handle(mvpmain) label("Gambling motives controls") ///
        c1("No") c2("No") c3("Yes") c4("No") c5("No") c6("Yes") c7("No") c8("No") c9("Yes")
    _yesno_row9, handle(mvpmain) label("Survey year fixed effects") ///
        c1("No") c2("No") c3("Yes") c4("No") c5("No") c6("Yes") c7("No") c8("No") c9("Yes")

    _stat_row9, handle(mvpmain) label("Observations") ///
        model1(mvp_s1) stat1("N") model2(mvp_s2) stat2("N") model3(mvp_s3) stat3("N") ///
        model4(mvp_s1) stat4("N") model5(mvp_s2) stat5("N") model6(mvp_s3) stat6("N") ///
        model7(mvp_s1) stat7("N") model8(mvp_s2) stat8("N") model9(mvp_s3) stat9("N")

    file write mvpmain "\midrule" _n
    file write mvpmain "\multicolumn{10}{l}{\textbf{Latent-error correlations from full specification (III)}} \\\\" _n
    file write mvpmain "rho(arcade, informal) & \multicolumn{9}{c}{`rho21_txt' [p=`p_rho21_txt'; chi2=`chi_rho21_txt']} \\\\" _n
    file write mvpmain "rho(arcade, age-restricted) & \multicolumn{9}{c}{`rho31_txt' [p=`p_rho31_txt'; chi2=`chi_rho31_txt']} \\\\" _n
    file write mvpmain "rho(informal, age-restricted) & \multicolumn{9}{c}{`rho32_txt' [p=`p_rho32_txt'; chi2=`chi_rho32_txt']} \\\\" _n
    file write mvpmain "Joint test all correlations = 0 & \multicolumn{9}{c}{chi2=`chi_joint_txt'; p=`p_joint_txt'} \\\\" _n

    _write_table_close, handle(mvpmain) ///
        note("Entries are coefficients from trivariate multivariate probit models estimated separately for progressive specifications I to III. I includes demographic controls only. II adds family environment controls. III adds gambling motives and survey year fixed effects. Standard errors are clustered at the wave-specific school level. The lower panel reports latent-error correlations and corresponding chi-square tests from the full specification only. The three gambling outcomes are overlapping rather than mutually exclusive.")

    file close mvpmain
}

*===============================================================================
* 10. Appendix Table A1. Progressive participation full
*===============================================================================

file open a1p using "out/Table_A1_progressive_participation_full.tex", write replace text

_write_table_open9, handle(a1p) ///
    caption("Progressive participation specifications: full coefficients") ///
    label("tab:app_progressive_participation_full")

file write a1p " & \multicolumn{3}{c}{Arcade gambling} & \multicolumn{3}{c}{Informal gambling} & \multicolumn{3}{c}{Age-restricted gambling} \\\\" _n
file write a1p "\cmidrule(lr){2-4} \cmidrule(lr){5-7} \cmidrule(lr){8-10}" _n
file write a1p "Variable & I & II & III & I & II & III & I & II & III \\\\" _n
file write a1p "\midrule" _n

_coef_row9, handle(a1p) label("Exact age") ///
    model1(g1_s1) coef1("Exactage") model2(g1_s2) coef2("Exactage") model3(g1_s3) coef3("Exactage") ///
    model4(g2_s1) coef4("Exactage") model5(g2_s2) coef5("Exactage") model6(g2_s3) coef6("Exactage") ///
    model7(g3_s1) coef7("Exactage") model8(g3_s2) coef8("Exactage") model9(g3_s3) coef9("Exactage")

_coef_row9, handle(a1p) label("Girl/female") ///
    model1(g1_s1) coef1("2.gender") model2(g1_s2) coef2("2.gender") model3(g1_s3) coef3("2.gender") ///
    model4(g2_s1) coef4("2.gender") model5(g2_s2) coef5("2.gender") model6(g2_s3) coef6("2.gender") ///
    model7(g3_s1) coef7("2.gender") model8(g3_s2) coef8("2.gender") model9(g3_s3) coef9("2.gender")

_coef_row9, handle(a1p) label("Black") ///
    model1(g1_s1) coef1("2.Ethnicity") model2(g1_s2) coef2("2.Ethnicity") model3(g1_s3) coef3("2.Ethnicity") ///
    model4(g2_s1) coef4("2.Ethnicity") model5(g2_s2) coef5("2.Ethnicity") model6(g2_s3) coef6("2.Ethnicity") ///
    model7(g3_s1) coef7("2.Ethnicity") model8(g3_s2) coef8("2.Ethnicity") model9(g3_s3) coef9("2.Ethnicity")

_coef_row9, handle(a1p) label("Asian") ///
    model1(g1_s1) coef1("3.Ethnicity") model2(g1_s2) coef2("3.Ethnicity") model3(g1_s3) coef3("3.Ethnicity") ///
    model4(g2_s1) coef4("3.Ethnicity") model5(g2_s2) coef5("3.Ethnicity") model6(g2_s3) coef6("3.Ethnicity") ///
    model7(g3_s1) coef7("3.Ethnicity") model8(g3_s2) coef8("3.Ethnicity") model9(g3_s3) coef9("3.Ethnicity")

_coef_row9, handle(a1p) label("Mixed") ///
    model1(g1_s1) coef1("4.Ethnicity") model2(g1_s2) coef2("4.Ethnicity") model3(g1_s3) coef3("4.Ethnicity") ///
    model4(g2_s1) coef4("4.Ethnicity") model5(g2_s2) coef5("4.Ethnicity") model6(g2_s3) coef6("4.Ethnicity") ///
    model7(g3_s1) coef7("4.Ethnicity") model8(g3_s2) coef8("4.Ethnicity") model9(g3_s3) coef9("4.Ethnicity")

_coef_row9, handle(a1p) label("Other ethnicity") ///
    model1(g1_s1) coef1("5.Ethnicity") model2(g1_s2) coef2("5.Ethnicity") model3(g1_s3) coef3("5.Ethnicity") ///
    model4(g2_s1) coef4("5.Ethnicity") model5(g2_s2) coef5("5.Ethnicity") model6(g2_s3) coef6("5.Ethnicity") ///
    model7(g3_s1) coef7("5.Ethnicity") model8(g3_s2) coef8("5.Ethnicity") model9(g3_s3) coef9("5.Ethnicity")

_coef_row9, handle(a1p) label("Medium deprivation") ///
    model1(g1_s1) coef1("2.imd") model2(g1_s2) coef2("2.imd") model3(g1_s3) coef3("2.imd") ///
    model4(g2_s1) coef4("2.imd") model5(g2_s2) coef5("2.imd") model6(g2_s3) coef6("2.imd") ///
    model7(g3_s1) coef7("2.imd") model8(g3_s2) coef8("2.imd") model9(g3_s3) coef9("2.imd")

_coef_row9, handle(a1p) label("Least deprived") ///
    model1(g1_s1) coef1("3.imd") model2(g1_s2) coef2("3.imd") model3(g1_s3) coef3("3.imd") ///
    model4(g2_s1) coef4("3.imd") model5(g2_s2) coef5("3.imd") model6(g2_s3) coef6("3.imd") ///
    model7(g3_s1) coef7("3.imd") model8(g3_s2) coef8("3.imd") model9(g3_s3) coef9("3.imd")

_coef_row9, handle(a1p) label("Family gambling exposure") ///
    model1(g1_s1) coef1("__blank__") model2(g1_s2) coef2("1.famgam_yes") model3(g1_s3) coef3("1.famgam_yes") ///
    model4(g2_s1) coef4("__blank__") model5(g2_s2) coef5("1.famgam_yes") model6(g2_s3) coef6("1.famgam_yes") ///
    model7(g3_s1) coef7("__blank__") model8(g3_s2) coef8("1.famgam_yes") model9(g3_s3) coef9("1.famgam_yes")

_coef_row9, handle(a1p) label("Adult care at home: Agree") ///
    model1(g1_s1) coef1("__blank__") model2(g1_s2) coef2("2.adultcaresx") model3(g1_s3) coef3("2.adultcaresx") ///
    model4(g2_s1) coef4("__blank__") model5(g2_s2) coef5("2.adultcaresx") model6(g2_s3) coef6("2.adultcaresx") ///
    model7(g3_s1) coef7("__blank__") model8(g3_s2) coef8("2.adultcaresx") model9(g3_s3) coef9("2.adultcaresx")

_coef_row9, handle(a1p) label("Adult care at home: Neither agree nor disagree") ///
    model1(g1_s1) coef1("__blank__") model2(g1_s2) coef2("3.adultcaresx") model3(g1_s3) coef3("3.adultcaresx") ///
    model4(g2_s1) coef4("__blank__") model5(g2_s2) coef5("3.adultcaresx") model6(g2_s3) coef6("3.adultcaresx") ///
    model7(g3_s1) coef7("__blank__") model8(g3_s2) coef8("3.adultcaresx") model9(g3_s3) coef9("3.adultcaresx")

_coef_row9, handle(a1p) label("Adult care at home: Disagree") ///
    model1(g1_s1) coef1("__blank__") model2(g1_s2) coef2("4.adultcaresx") model3(g1_s3) coef3("4.adultcaresx") ///
    model4(g2_s1) coef4("__blank__") model5(g2_s2) coef5("4.adultcaresx") model6(g2_s3) coef6("4.adultcaresx") ///
    model7(g3_s1) coef7("__blank__") model8(g3_s2) coef8("4.adultcaresx") model9(g3_s3) coef9("4.adultcaresx")

_coef_row9, handle(a1p) label("Adult care at home: Strongly disagree") ///
    model1(g1_s1) coef1("__blank__") model2(g1_s2) coef2("5.adultcaresx") model3(g1_s3) coef3("5.adultcaresx") ///
    model4(g2_s1) coef4("__blank__") model5(g2_s2) coef5("5.adultcaresx") model6(g2_s3) coef6("5.adultcaresx") ///
    model7(g3_s1) coef7("__blank__") model8(g3_s2) coef8("5.adultcaresx") model9(g3_s3) coef9("5.adultcaresx")

_coef_row9, handle(a1p) label("Monetary motive") ///
    model1(g1_s1) coef1("__blank__") model2(g1_s2) coef2("__blank__") model3(g1_s3) coef3("1.Motive1") ///
    model4(g2_s1) coef4("__blank__") model5(g2_s2) coef5("__blank__") model6(g2_s3) coef6("1.Motive1") ///
    model7(g3_s1) coef7("__blank__") model8(g3_s2) coef8("__blank__") model9(g3_s3) coef9("1.Motive1")

_coef_row9, handle(a1p) label("Entertainment motive") ///
    model1(g1_s1) coef1("__blank__") model2(g1_s2) coef2("__blank__") model3(g1_s3) coef3("1.Motive2") ///
    model4(g2_s1) coef4("__blank__") model5(g2_s2) coef5("__blank__") model6(g2_s3) coef6("1.Motive2") ///
    model7(g3_s1) coef7("__blank__") model8(g3_s2) coef8("__blank__") model9(g3_s3) coef9("1.Motive2")

_coef_row9, handle(a1p) label("Loneliness motive") ///
    model1(g1_s1) coef1("__blank__") model2(g1_s2) coef2("__blank__") model3(g1_s3) coef3("1.Motive3") ///
    model4(g2_s1) coef4("__blank__") model5(g2_s2) coef5("__blank__") model6(g2_s3) coef6("1.Motive3") ///
    model7(g3_s1) coef7("__blank__") model8(g3_s2) coef8("__blank__") model9(g3_s3) coef9("1.Motive3")

_coef_row9, handle(a1p) label("Cognitive motive") ///
    model1(g1_s1) coef1("__blank__") model2(g1_s2) coef2("__blank__") model3(g1_s3) coef3("1.Motive4") ///
    model4(g2_s1) coef4("__blank__") model5(g2_s2) coef5("__blank__") model6(g2_s3) coef6("1.Motive4") ///
    model7(g3_s1) coef7("__blank__") model8(g3_s2) coef8("__blank__") model9(g3_s3) coef9("1.Motive4")

_coef_row9, handle(a1p) label("Boredom motive") ///
    model1(g1_s1) coef1("__blank__") model2(g1_s2) coef2("__blank__") model3(g1_s3) coef3("1.Motive5") ///
    model4(g2_s1) coef4("__blank__") model5(g2_s2) coef5("__blank__") model6(g2_s3) coef6("1.Motive5") ///
    model7(g3_s1) coef7("__blank__") model8(g3_s2) coef8("__blank__") model9(g3_s3) coef9("1.Motive5")

_stat_row9, handle(a1p) label("Observations") ///
    model1(g1_s1) stat1("N") model2(g1_s2) stat2("N") model3(g1_s3) stat3("N") ///
    model4(g2_s1) stat4("N") model5(g2_s2) stat5("N") model6(g2_s3) stat6("N") ///
    model7(g3_s1) stat7("N") model8(g3_s2) stat8("N") model9(g3_s3) stat9("N")

_write_table_close, handle(a1p) ///
    note("Entries are average marginal effects from complete-case probit models. I includes demographic controls only. II adds family environment controls. III adds gambling motives. Standard errors are clustered at the wave-specific school level. Omitted categories are boy/male, white ethnicity, the most deprived group, and strongly agree for adult care at home.")

file close a1p

*===============================================================================
* 11. Appendix Table A2. Progressive harm full
*===============================================================================

file open a2h using "out/Table_A2_progressive_harm_full.tex", write replace text

_write_table_open5, handle(a2h) ///
    caption("Progressive harm specifications: full coefficients") ///
    label("tab:app_progressive_harm_full")

file write a2h " & (1) No controls & (2) + Demographics & (3) + Family & (4) + Motives & (5) Full \\\\" _n

_panel_title5, handle(a2h) text("Panel A. OLS coefficients")

_coef_row5, handle(a2h) label("Arcade gambling (any)") ///
    model1(ho0) coef1("1.g1_any") model2(ho1) coef2("1.g1_any") model3(ho2) coef3("1.g1_any") model4(ho3) coef4("1.g1_any") model5(ho4) coef5("1.g1_any")
_coef_row5, handle(a2h) label("Informal gambling (any)") ///
    model1(ho0) coef1("1.g2_any") model2(ho1) coef2("1.g2_any") model3(ho2) coef3("1.g2_any") model4(ho3) coef4("1.g2_any") model5(ho4) coef5("1.g2_any")
_coef_row5, handle(a2h) label("Age-restricted gambling (any)") ///
    model1(ho0) coef1("1.g3_any") model2(ho1) coef2("1.g3_any") model3(ho2) coef3("1.g3_any") model4(ho3) coef4("1.g3_any") model5(ho4) coef5("1.g3_any")
_coef_row5, handle(a2h) label("Exact age") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("Exactage") model3(ho2) coef3("Exactage") model4(ho3) coef4("Exactage") model5(ho4) coef5("Exactage")
_coef_row5, handle(a2h) label("Girl/female") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("2.gender") model3(ho2) coef3("2.gender") model4(ho3) coef4("2.gender") model5(ho4) coef5("2.gender")
_coef_row5, handle(a2h) label("Black") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("2.Ethnicity") model3(ho2) coef3("2.Ethnicity") model4(ho3) coef4("2.Ethnicity") model5(ho4) coef5("2.Ethnicity")
_coef_row5, handle(a2h) label("Asian") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("3.Ethnicity") model3(ho2) coef3("3.Ethnicity") model4(ho3) coef4("3.Ethnicity") model5(ho4) coef5("3.Ethnicity")
_coef_row5, handle(a2h) label("Mixed") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("4.Ethnicity") model3(ho2) coef3("4.Ethnicity") model4(ho3) coef4("4.Ethnicity") model5(ho4) coef5("4.Ethnicity")
_coef_row5, handle(a2h) label("Other ethnicity") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("5.Ethnicity") model3(ho2) coef3("5.Ethnicity") model4(ho3) coef4("5.Ethnicity") model5(ho4) coef5("5.Ethnicity")
_coef_row5, handle(a2h) label("Medium deprivation") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("2.imd") model3(ho2) coef3("2.imd") model4(ho3) coef4("2.imd") model5(ho4) coef5("2.imd")
_coef_row5, handle(a2h) label("Least deprived") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("3.imd") model3(ho2) coef3("3.imd") model4(ho3) coef4("3.imd") model5(ho4) coef5("3.imd")
_coef_row5, handle(a2h) label("Family gambling exposure") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("1.famgam_yes") model4(ho3) coef4("1.famgam_yes") model5(ho4) coef5("1.famgam_yes")
_coef_row5, handle(a2h) label("Adult care at home: Agree") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("2.adultcaresx") model4(ho3) coef4("2.adultcaresx") model5(ho4) coef5("2.adultcaresx")
_coef_row5, handle(a2h) label("Adult care at home: Neither agree nor disagree") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("3.adultcaresx") model4(ho3) coef4("3.adultcaresx") model5(ho4) coef5("3.adultcaresx")
_coef_row5, handle(a2h) label("Adult care at home: Disagree") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("4.adultcaresx") model4(ho3) coef4("4.adultcaresx") model5(ho4) coef5("4.adultcaresx")
_coef_row5, handle(a2h) label("Adult care at home: Strongly disagree") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("5.adultcaresx") model4(ho3) coef4("5.adultcaresx") model5(ho4) coef5("5.adultcaresx")
_coef_row5, handle(a2h) label("Monetary motive") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("__blank__") model4(ho3) coef4("1.Motive1") model5(ho4) coef5("1.Motive1")
_coef_row5, handle(a2h) label("Entertainment motive") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("__blank__") model4(ho3) coef4("1.Motive2") model5(ho4) coef5("1.Motive2")
_coef_row5, handle(a2h) label("Loneliness motive") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("__blank__") model4(ho3) coef4("1.Motive3") model5(ho4) coef5("1.Motive3")
_coef_row5, handle(a2h) label("Cognitive motive") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("__blank__") model4(ho3) coef4("1.Motive4") model5(ho4) coef5("1.Motive4")
_coef_row5, handle(a2h) label("Boredom motive") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("__blank__") model4(ho3) coef4("1.Motive5") model5(ho4) coef5("1.Motive5")
_coef_row5, handle(a2h) label("Survey year 2023") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("__blank__") model4(ho3) coef4("__blank__") model5(ho4) coef5("2023.survey_year")
_coef_row5, handle(a2h) label("Survey year 2024") ///
    model1(ho0) coef1("__blank__") model2(ho1) coef2("__blank__") model3(ho2) coef3("__blank__") model4(ho3) coef4("__blank__") model5(ho4) coef5("2024.survey_year")

_stat_row5, handle(a2h) label("Observations") ///
    model1(ho0) stat1("N") model2(ho1) stat2("N") model3(ho2) stat3("N") model4(ho3) stat4("N") model5(ho4) stat5("N")
_stat_row5, handle(a2h) label("R-squared") ///
    model1(ho0) stat1("r2") model2(ho1) stat2("r2") model3(ho2) stat3("r2") model4(ho3) stat4("r2") model5(ho4) stat5("r2")

_panel_title5, handle(a2h) text("Panel B. Negative binomial coefficients")

_coef_row5, handle(a2h) label("Arcade gambling (any)") ///
    model1(hn0_coef) coef1("1.g1_any") model2(hn1_coef) coef2("1.g1_any") model3(hn2_coef) coef3("1.g1_any") model4(hn3_coef) coef4("1.g1_any") model5(hn4_coef) coef5("1.g1_any")
_coef_row5, handle(a2h) label("Informal gambling (any)") ///
    model1(hn0_coef) coef1("1.g2_any") model2(hn1_coef) coef2("1.g2_any") model3(hn2_coef) coef3("1.g2_any") model4(hn3_coef) coef4("1.g2_any") model5(hn4_coef) coef5("1.g2_any")
_coef_row5, handle(a2h) label("Age-restricted gambling (any)") ///
    model1(hn0_coef) coef1("1.g3_any") model2(hn1_coef) coef2("1.g3_any") model3(hn2_coef) coef3("1.g3_any") model4(hn3_coef) coef4("1.g3_any") model5(hn4_coef) coef5("1.g3_any")
_coef_row5, handle(a2h) label("Exact age") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("Exactage") model3(hn2_coef) coef3("Exactage") model4(hn3_coef) coef4("Exactage") model5(hn4_coef) coef5("Exactage")
_coef_row5, handle(a2h) label("Girl/female") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("2.gender") model3(hn2_coef) coef3("2.gender") model4(hn3_coef) coef4("2.gender") model5(hn4_coef) coef5("2.gender")
_coef_row5, handle(a2h) label("Black") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("2.Ethnicity") model3(hn2_coef) coef3("2.Ethnicity") model4(hn3_coef) coef4("2.Ethnicity") model5(hn4_coef) coef5("2.Ethnicity")
_coef_row5, handle(a2h) label("Asian") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("3.Ethnicity") model3(hn2_coef) coef3("3.Ethnicity") model4(hn3_coef) coef4("3.Ethnicity") model5(hn4_coef) coef5("3.Ethnicity")
_coef_row5, handle(a2h) label("Mixed") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("4.Ethnicity") model3(hn2_coef) coef3("4.Ethnicity") model4(hn3_coef) coef4("4.Ethnicity") model5(hn4_coef) coef5("4.Ethnicity")
_coef_row5, handle(a2h) label("Other ethnicity") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("5.Ethnicity") model3(hn2_coef) coef3("5.Ethnicity") model4(hn3_coef) coef4("5.Ethnicity") model5(hn4_coef) coef5("5.Ethnicity")
_coef_row5, handle(a2h) label("Medium deprivation") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("2.imd") model3(hn2_coef) coef3("2.imd") model4(hn3_coef) coef4("2.imd") model5(hn4_coef) coef5("2.imd")
_coef_row5, handle(a2h) label("Least deprived") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("3.imd") model3(hn2_coef) coef3("3.imd") model4(hn3_coef) coef4("3.imd") model5(hn4_coef) coef5("3.imd")
_coef_row5, handle(a2h) label("Family gambling exposure") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("1.famgam_yes") model4(hn3_coef) coef4("1.famgam_yes") model5(hn4_coef) coef5("1.famgam_yes")
_coef_row5, handle(a2h) label("Adult care at home: Agree") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("2.adultcaresx") model4(hn3_coef) coef4("2.adultcaresx") model5(hn4_coef) coef5("2.adultcaresx")
_coef_row5, handle(a2h) label("Adult care at home: Neither agree nor disagree") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("3.adultcaresx") model4(hn3_coef) coef4("3.adultcaresx") model5(hn4_coef) coef5("3.adultcaresx")
_coef_row5, handle(a2h) label("Adult care at home: Disagree") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("4.adultcaresx") model4(hn3_coef) coef4("4.adultcaresx") model5(hn4_coef) coef5("4.adultcaresx")
_coef_row5, handle(a2h) label("Adult care at home: Strongly disagree") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("5.adultcaresx") model4(hn3_coef) coef4("5.adultcaresx") model5(hn4_coef) coef5("5.adultcaresx")
_coef_row5, handle(a2h) label("Monetary motive") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("__blank__") model4(hn3_coef) coef4("1.Motive1") model5(hn4_coef) coef5("1.Motive1")
_coef_row5, handle(a2h) label("Entertainment motive") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("__blank__") model4(hn3_coef) coef4("1.Motive2") model5(hn4_coef) coef5("1.Motive2")
_coef_row5, handle(a2h) label("Loneliness motive") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("__blank__") model4(hn3_coef) coef4("1.Motive3") model5(hn4_coef) coef5("1.Motive3")
_coef_row5, handle(a2h) label("Cognitive motive") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("__blank__") model4(hn3_coef) coef4("1.Motive4") model5(hn4_coef) coef5("1.Motive4")
_coef_row5, handle(a2h) label("Boredom motive") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("__blank__") model4(hn3_coef) coef4("1.Motive5") model5(hn4_coef) coef5("1.Motive5")
_coef_row5, handle(a2h) label("Survey year 2023") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("__blank__") model4(hn3_coef) coef4("__blank__") model5(hn4_coef) coef5("2023.survey_year")
_coef_row5, handle(a2h) label("Survey year 2024") ///
    model1(hn0_coef) coef1("__blank__") model2(hn1_coef) coef2("__blank__") model3(hn2_coef) coef3("__blank__") model4(hn3_coef) coef4("__blank__") model5(hn4_coef) coef5("2024.survey_year")

_stat_row5, handle(a2h) label("Observations") ///
    model1(hn0_coef) stat1("N") model2(hn1_coef) stat2("N") model3(hn2_coef) stat3("N") model4(hn3_coef) stat4("N") model5(hn4_coef) stat5("N")
_stat_row5, handle(a2h) label("Pseudo R-squared") ///
    model1(hn0_coef) stat1("r2_p") model2(hn1_coef) stat2("r2_p") model3(hn2_coef) stat3("r2_p") model4(hn3_coef) stat4("r2_p") model5(hn4_coef) stat5("r2_p")

_write_table_close, handle(a2h) ///
    note("Panel A reports OLS coefficients and Panel B reports negative binomial coefficients. Standard errors are clustered at the wave-specific school level. Specifications progress from no controls to the full model including demographic controls, family environment controls, gambling motives, and survey year fixed effects.")

file close a2h

*===============================================================================
* 12. Appendix Table A3. MI participation full
*===============================================================================

use "${processed}/ypgs_2022_2024_pooled.dta", clear
keep if inlist(survey_year, 2022, 2023, 2024)
keep if samp_common == 1

keep survey_year samp_common problem1 schoolid ///
     g1_any g2_any g3_any ///
     Exactage gender Ethnicity imd famgam adultcaresx ///
     Motive1 Motive2 Motive3 Motive4 Motive5 ///
     survey_weight_pool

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
    problem1 g1_any g2_any g3_any Exactage imd ///
    Motive1 Motive2 Motive3 Motive4 Motive5 ///
    survey_weight_pool w_mi_rq1 mi_rq1

mi impute chained ///
    (logit, augment) female ///
    (mlogit, augment) Ethnicity ///
    (logit, augment) famgam_yes ///
    (mlogit, augment) adultcaresx ///
    = Exactage i.imd i.survey_year i.g1_any i.g2_any i.g3_any ///
      i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5, ///
      add(20) rseed(20260319) burnin(10) dots

quietly mi estimate, dots vceok post: ///
    probit g1_any c.Exactage i.female i.Ethnicity i.imd i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 i.survey_year ///
    [pw=w_mi_rq1], vce(cluster school_cluster)
estimates store mi_part_g1

quietly mi estimate, dots vceok post: ///
    probit g2_any c.Exactage i.female i.Ethnicity i.imd i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 i.survey_year ///
    [pw=w_mi_rq1], vce(cluster school_cluster)
estimates store mi_part_g2

quietly mi estimate, dots vceok post: ///
    probit g3_any c.Exactage i.female i.Ethnicity i.imd i.famgam_yes i.adultcaresx ///
    i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 i.survey_year ///
    [pw=w_mi_rq1], vce(cluster school_cluster)
estimates store mi_part_g3

file open a3p using "out/Table_A3_mi_participation_full.tex", write replace text

_write_table_open3, handle(a3p) ///
    caption("Multiple-imputation robustness: participation models, full coefficients") ///
    label("tab:mi_participation_full")

file write a3p " & Arcade & Informal & Age-restricted \\\\" _n

_coef_row3, handle(a3p) label("Exact age") model1(mi_part_g1) coef1("Exactage") model2(mi_part_g2) coef2("Exactage") model3(mi_part_g3) coef3("Exactage")
_coef_row3, handle(a3p) label("Girl/female") model1(mi_part_g1) coef1("1.female") model2(mi_part_g2) coef2("1.female") model3(mi_part_g3) coef3("1.female")
_coef_row3, handle(a3p) label("Black") model1(mi_part_g1) coef1("2.Ethnicity") model2(mi_part_g2) coef2("2.Ethnicity") model3(mi_part_g3) coef3("2.Ethnicity")
_coef_row3, handle(a3p) label("Asian") model1(mi_part_g1) coef1("3.Ethnicity") model2(mi_part_g2) coef2("3.Ethnicity") model3(mi_part_g3) coef3("3.Ethnicity")
_coef_row3, handle(a3p) label("Mixed") model1(mi_part_g1) coef1("4.Ethnicity") model2(mi_part_g2) coef2("4.Ethnicity") model3(mi_part_g3) coef3("4.Ethnicity")
_coef_row3, handle(a3p) label("Other ethnicity") model1(mi_part_g1) coef1("5.Ethnicity") model2(mi_part_g2) coef2("5.Ethnicity") model3(mi_part_g3) coef3("5.Ethnicity")
_coef_row3, handle(a3p) label("Medium deprivation") model1(mi_part_g1) coef1("2.imd") model2(mi_part_g2) coef2("2.imd") model3(mi_part_g3) coef3("2.imd")
_coef_row3, handle(a3p) label("Least deprived") model1(mi_part_g1) coef1("3.imd") model2(mi_part_g2) coef2("3.imd") model3(mi_part_g3) coef3("3.imd")
_coef_row3, handle(a3p) label("Family gambling exposure") model1(mi_part_g1) coef1("1.famgam_yes") model2(mi_part_g2) coef2("1.famgam_yes") model3(mi_part_g3) coef3("1.famgam_yes")
_coef_row3, handle(a3p) label("Adult care at home: Agree") model1(mi_part_g1) coef1("2.adultcaresx") model2(mi_part_g2) coef2("2.adultcaresx") model3(mi_part_g3) coef3("2.adultcaresx")
_coef_row3, handle(a3p) label("Adult care at home: Neither agree nor disagree") model1(mi_part_g1) coef1("3.adultcaresx") model2(mi_part_g2) coef2("3.adultcaresx") model3(mi_part_g3) coef3("3.adultcaresx")
_coef_row3, handle(a3p) label("Adult care at home: Disagree") model1(mi_part_g1) coef1("4.adultcaresx") model2(mi_part_g2) coef2("4.adultcaresx") model3(mi_part_g3) coef3("4.adultcaresx")
_coef_row3, handle(a3p) label("Adult care at home: Strongly disagree") model1(mi_part_g1) coef1("5.adultcaresx") model2(mi_part_g2) coef2("5.adultcaresx") model3(mi_part_g3) coef3("5.adultcaresx")
_coef_row3, handle(a3p) label("Monetary motive") model1(mi_part_g1) coef1("1.Motive1") model2(mi_part_g2) coef2("1.Motive1") model3(mi_part_g3) coef3("1.Motive1")
_coef_row3, handle(a3p) label("Entertainment motive") model1(mi_part_g1) coef1("1.Motive2") model2(mi_part_g2) coef2("1.Motive2") model3(mi_part_g3) coef3("1.Motive2")
_coef_row3, handle(a3p) label("Loneliness motive") model1(mi_part_g1) coef1("1.Motive3") model2(mi_part_g2) coef2("1.Motive3") model3(mi_part_g3) coef3("1.Motive3")
_coef_row3, handle(a3p) label("Cognitive motive") model1(mi_part_g1) coef1("1.Motive4") model2(mi_part_g2) coef2("1.Motive4") model3(mi_part_g3) coef3("1.Motive4")
_coef_row3, handle(a3p) label("Boredom motive") model1(mi_part_g1) coef1("1.Motive5") model2(mi_part_g2) coef2("1.Motive5") model3(mi_part_g3) coef3("1.Motive5")
_coef_row3, handle(a3p) label("Survey year 2023") model1(mi_part_g1) coef1("2023.survey_year") model2(mi_part_g2) coef2("2023.survey_year") model3(mi_part_g3) coef3("2023.survey_year")
_coef_row3, handle(a3p) label("Survey year 2024") model1(mi_part_g1) coef1("2024.survey_year") model2(mi_part_g2) coef2("2024.survey_year") model3(mi_part_g3) coef3("2024.survey_year")
_stat_row3, handle(a3p) label("Observations") model1(mi_part_g1) stat1("N") model2(mi_part_g2) stat2("N") model3(mi_part_g3) stat3("N")

_write_table_close, handle(a3p) ///
    note("Entries are coefficients from multiple-imputation probit models with 20 imputations. Standard errors are clustered at the wave-specific school level. Omitted categories are boy/male, white ethnicity, the most deprived group, strongly agree for adult care at home, and survey year 2022.")

file close a3p

*===============================================================================
* 13. Appendix Table A4. MI harm full
*===============================================================================

use "${processed}/ypgs_2022_2024_pooled.dta", clear
keep if inlist(survey_year, 2022, 2023, 2024)
keep if samp_common == 1

keep survey_year samp_common problem1 schoolid ///
     g1_any g2_any g3_any dsm_total dsm_cat ///
     Exactage gender Ethnicity imd famgam adultcaresx ///
     Motive1 Motive2 Motive3 Motive4 Motive5 ///
     survey_weight_pool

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
    Exactage imd Motive1 Motive2 Motive3 Motive4 Motive5 ///
    survey_weight_pool w_mi_main mi_main

mi impute chained ///
    (logit, augment) female ///
    (mlogit, augment) Ethnicity ///
    (logit, augment) famgam_yes ///
    (mlogit, augment) adultcaresx ///
    = Exactage i.imd i.survey_year i.g1_any i.g2_any i.g3_any c.dsm_total i.dsm_cat ///
      i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5, ///
      add(20) rseed(20260319) burnin(10) dots

quietly mi estimate, dots vceok post: ///
    reg dsm_total i.g1_any i.g2_any i.g3_any c.Exactage i.female i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 i.survey_year ///
    [pw=w_mi_main], vce(cluster school_cluster)
estimates store mi_harm_ols

quietly mi estimate, dots vceok post: ///
    nbreg dsm_total i.g1_any i.g2_any i.g3_any c.Exactage i.female i.Ethnicity i.imd ///
    i.famgam_yes i.adultcaresx i.Motive1 i.Motive2 i.Motive3 i.Motive4 i.Motive5 i.survey_year ///
    [pw=w_mi_main], vce(cluster school_cluster)
estimates store mi_harm_nb

file open a4h using "out/Table_A4_mi_harm_full.tex", write replace text

_write_table_open2, handle(a4h) ///
    caption("Multiple-imputation robustness: harm models, full coefficients") ///
    label("tab:mi_harm_full")

file write a4h " & OLS: DSM score & NB: DSM score \\\\" _n

_coef_row2, handle(a4h) label("Arcade gambling (any)") model1(mi_harm_ols) coef1("1.g1_any") model2(mi_harm_nb) coef2("1.g1_any")
_coef_row2, handle(a4h) label("Informal gambling (any)") model1(mi_harm_ols) coef1("1.g2_any") model2(mi_harm_nb) coef2("1.g2_any")
_coef_row2, handle(a4h) label("Age-restricted gambling (any)") model1(mi_harm_ols) coef1("1.g3_any") model2(mi_harm_nb) coef2("1.g3_any")
_coef_row2, handle(a4h) label("Exact age") model1(mi_harm_ols) coef1("Exactage") model2(mi_harm_nb) coef2("Exactage")
_coef_row2, handle(a4h) label("Girl/female") model1(mi_harm_ols) coef1("1.female") model2(mi_harm_nb) coef2("1.female")
_coef_row2, handle(a4h) label("Black") model1(mi_harm_ols) coef1("2.Ethnicity") model2(mi_harm_nb) coef2("2.Ethnicity")
_coef_row2, handle(a4h) label("Asian") model1(mi_harm_ols) coef1("3.Ethnicity") model2(mi_harm_nb) coef2("3.Ethnicity")
_coef_row2, handle(a4h) label("Mixed") model1(mi_harm_ols) coef1("4.Ethnicity") model2(mi_harm_nb) coef2("4.Ethnicity")
_coef_row2, handle(a4h) label("Other ethnicity") model1(mi_harm_ols) coef1("5.Ethnicity") model2(mi_harm_nb) coef2("5.Ethnicity")
_coef_row2, handle(a4h) label("Medium deprivation") model1(mi_harm_ols) coef1("2.imd") model2(mi_harm_nb) coef2("2.imd")
_coef_row2, handle(a4h) label("Least deprived") model1(mi_harm_ols) coef1("3.imd") model2(mi_harm_nb) coef2("3.imd")
_coef_row2, handle(a4h) label("Family gambling exposure") model1(mi_harm_ols) coef1("1.famgam_yes") model2(mi_harm_nb) coef2("1.famgam_yes")
_coef_row2, handle(a4h) label("Adult care at home: Agree") model1(mi_harm_ols) coef1("2.adultcaresx") model2(mi_harm_nb) coef2("2.adultcaresx")
_coef_row2, handle(a4h) label("Adult care at home: Neither agree nor disagree") model1(mi_harm_ols) coef1("3.adultcaresx") model2(mi_harm_nb) coef2("3.adultcaresx")
_coef_row2, handle(a4h) label("Adult care at home: Disagree") model1(mi_harm_ols) coef1("4.adultcaresx") model2(mi_harm_nb) coef2("4.adultcaresx")
_coef_row2, handle(a4h) label("Adult care at home: Strongly disagree") model1(mi_harm_ols) coef1("5.adultcaresx") model2(mi_harm_nb) coef2("5.adultcaresx")
_coef_row2, handle(a4h) label("Monetary motive") model1(mi_harm_ols) coef1("1.Motive1") model2(mi_harm_nb) coef2("1.Motive1")
_coef_row2, handle(a4h) label("Entertainment motive") model1(mi_harm_ols) coef1("1.Motive2") model2(mi_harm_nb) coef2("1.Motive2")
_coef_row2, handle(a4h) label("Loneliness motive") model1(mi_harm_ols) coef1("1.Motive3") model2(mi_harm_nb) coef2("1.Motive3")
_coef_row2, handle(a4h) label("Cognitive motive") model1(mi_harm_ols) coef1("1.Motive4") model2(mi_harm_nb) coef2("1.Motive4")
_coef_row2, handle(a4h) label("Boredom motive") model1(mi_harm_ols) coef1("1.Motive5") model2(mi_harm_nb) coef2("1.Motive5")
_coef_row2, handle(a4h) label("Survey year 2023") model1(mi_harm_ols) coef1("2023.survey_year") model2(mi_harm_nb) coef2("2023.survey_year")
_coef_row2, handle(a4h) label("Survey year 2024") model1(mi_harm_ols) coef1("2024.survey_year") model2(mi_harm_nb) coef2("2024.survey_year")
_stat_row2, handle(a4h) label("Observations") model1(mi_harm_ols) stat1("N") model2(mi_harm_nb) stat2("N")

_write_table_close, handle(a4h) ///
    note("Entries are coefficients from multiple-imputation harm models with 20 imputations. Column 1 is linear regression and Column 2 is negative binomial regression. Standard errors are clustered at the wave-specific school level. Omitted categories are no participation in the respective gambling group, boy/male, white ethnicity, the most deprived group, strongly agree for adult care at home, and survey year 2022.")

file close a4h

*===============================================================================
* 14. Appendix Table A5. MVProbit full
*===============================================================================

capture estimates restore mvp_full
if _rc == 0 {

    file open a5m using "out/Table_A5_mvprobit_full.tex", write replace text

    _write_table_open9, handle(a5m) ///
        caption("Trivariate multivariate probit: progressive specifications") ///
        label("tab:mvprobit_full")

    file write a5m " & \multicolumn{3}{c}{Arcade gambling} & \multicolumn{3}{c}{Informal gambling} & \multicolumn{3}{c}{Age-restricted gambling} \\\\" _n
    file write a5m "\cmidrule(lr){2-4} \cmidrule(lr){5-7} \cmidrule(lr){8-10}" _n
    file write a5m "Variable & I & II & III & I & II & III & I & II & III \\\\" _n
    file write a5m "\midrule" _n

    _coef_row9, handle(a5m) label("Exact age") ///
        model1(mvp_s1) coef1("g1_any:Exactage") model2(mvp_s2) coef2("g1_any:Exactage") model3(mvp_s3) coef3("g1_any:Exactage") ///
        model4(mvp_s1) coef4("g2_any:Exactage") model5(mvp_s2) coef5("g2_any:Exactage") model6(mvp_s3) coef6("g2_any:Exactage") ///
        model7(mvp_s1) coef7("g3_any:Exactage") model8(mvp_s2) coef8("g3_any:Exactage") model9(mvp_s3) coef9("g3_any:Exactage")

    _coef_row9, handle(a5m) label("Girl/female") ///
        model1(mvp_s1) coef1("g1_any:2.gender") model2(mvp_s2) coef2("g1_any:2.gender") model3(mvp_s3) coef3("g1_any:2.gender") ///
        model4(mvp_s1) coef4("g2_any:2.gender") model5(mvp_s2) coef5("g2_any:2.gender") model6(mvp_s3) coef6("g2_any:2.gender") ///
        model7(mvp_s1) coef7("g3_any:2.gender") model8(mvp_s2) coef8("g3_any:2.gender") model9(mvp_s3) coef9("g3_any:2.gender")

    _coef_row9, handle(a5m) label("Black") ///
        model1(mvp_s1) coef1("g1_any:2.Ethnicity") model2(mvp_s2) coef2("g1_any:2.Ethnicity") model3(mvp_s3) coef3("g1_any:2.Ethnicity") ///
        model4(mvp_s1) coef4("g2_any:2.Ethnicity") model5(mvp_s2) coef5("g2_any:2.Ethnicity") model6(mvp_s3) coef6("g2_any:2.Ethnicity") ///
        model7(mvp_s1) coef7("g3_any:2.Ethnicity") model8(mvp_s2) coef8("g3_any:2.Ethnicity") model9(mvp_s3) coef9("g3_any:2.Ethnicity")

    _coef_row9, handle(a5m) label("Asian") ///
        model1(mvp_s1) coef1("g1_any:3.Ethnicity") model2(mvp_s2) coef2("g1_any:3.Ethnicity") model3(mvp_s3) coef3("g1_any:3.Ethnicity") ///
        model4(mvp_s1) coef4("g2_any:3.Ethnicity") model5(mvp_s2) coef5("g2_any:3.Ethnicity") model6(mvp_s3) coef6("g2_any:3.Ethnicity") ///
        model7(mvp_s1) coef7("g3_any:3.Ethnicity") model8(mvp_s2) coef8("g3_any:3.Ethnicity") model9(mvp_s3) coef9("g3_any:3.Ethnicity")

    _coef_row9, handle(a5m) label("Mixed") ///
        model1(mvp_s1) coef1("g1_any:4.Ethnicity") model2(mvp_s2) coef2("g1_any:4.Ethnicity") model3(mvp_s3) coef3("g1_any:4.Ethnicity") ///
        model4(mvp_s1) coef4("g2_any:4.Ethnicity") model5(mvp_s2) coef5("g2_any:4.Ethnicity") model6(mvp_s3) coef6("g2_any:4.Ethnicity") ///
        model7(mvp_s1) coef7("g3_any:4.Ethnicity") model8(mvp_s2) coef8("g3_any:4.Ethnicity") model9(mvp_s3) coef9("g3_any:4.Ethnicity")

    _coef_row9, handle(a5m) label("Other ethnicity") ///
        model1(mvp_s1) coef1("g1_any:5.Ethnicity") model2(mvp_s2) coef2("g1_any:5.Ethnicity") model3(mvp_s3) coef3("g1_any:5.Ethnicity") ///
        model4(mvp_s1) coef4("g2_any:5.Ethnicity") model5(mvp_s2) coef5("g2_any:5.Ethnicity") model6(mvp_s3) coef6("g2_any:5.Ethnicity") ///
        model7(mvp_s1) coef7("g3_any:5.Ethnicity") model8(mvp_s2) coef8("g3_any:5.Ethnicity") model9(mvp_s3) coef9("g3_any:5.Ethnicity")

    _coef_row9, handle(a5m) label("Medium deprivation") ///
        model1(mvp_s1) coef1("g1_any:2.imd") model2(mvp_s2) coef2("g1_any:2.imd") model3(mvp_s3) coef3("g1_any:2.imd") ///
        model4(mvp_s1) coef4("g2_any:2.imd") model5(mvp_s2) coef5("g2_any:2.imd") model6(mvp_s3) coef6("g2_any:2.imd") ///
        model7(mvp_s1) coef7("g3_any:2.imd") model8(mvp_s2) coef8("g3_any:2.imd") model9(mvp_s3) coef9("g3_any:2.imd")

    _coef_row9, handle(a5m) label("Least deprived") ///
        model1(mvp_s1) coef1("g1_any:3.imd") model2(mvp_s2) coef2("g1_any:3.imd") model3(mvp_s3) coef3("g1_any:3.imd") ///
        model4(mvp_s1) coef4("g2_any:3.imd") model5(mvp_s2) coef5("g2_any:3.imd") model6(mvp_s3) coef6("g2_any:3.imd") ///
        model7(mvp_s1) coef7("g3_any:3.imd") model8(mvp_s2) coef8("g3_any:3.imd") model9(mvp_s3) coef9("g3_any:3.imd")

    _coef_row9, handle(a5m) label("Family gambling exposure") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("g1_any:1.famgam_yes") model3(mvp_s3) coef3("g1_any:1.famgam_yes") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("g2_any:1.famgam_yes") model6(mvp_s3) coef6("g2_any:1.famgam_yes") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("g3_any:1.famgam_yes") model9(mvp_s3) coef9("g3_any:1.famgam_yes")

    _coef_row9, handle(a5m) label("Adult care at home: Agree") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("g1_any:2.adultcaresx") model3(mvp_s3) coef3("g1_any:2.adultcaresx") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("g2_any:2.adultcaresx") model6(mvp_s3) coef6("g2_any:2.adultcaresx") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("g3_any:2.adultcaresx") model9(mvp_s3) coef9("g3_any:2.adultcaresx")

    _coef_row9, handle(a5m) label("Adult care at home: Neither agree nor disagree") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("g1_any:3.adultcaresx") model3(mvp_s3) coef3("g1_any:3.adultcaresx") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("g2_any:3.adultcaresx") model6(mvp_s3) coef6("g2_any:3.adultcaresx") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("g3_any:3.adultcaresx") model9(mvp_s3) coef9("g3_any:3.adultcaresx")

    _coef_row9, handle(a5m) label("Adult care at home: Disagree") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("g1_any:4.adultcaresx") model3(mvp_s3) coef3("g1_any:4.adultcaresx") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("g2_any:4.adultcaresx") model6(mvp_s3) coef6("g2_any:4.adultcaresx") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("g3_any:4.adultcaresx") model9(mvp_s3) coef9("g3_any:4.adultcaresx")

    _coef_row9, handle(a5m) label("Adult care at home: Strongly disagree") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("g1_any:5.adultcaresx") model3(mvp_s3) coef3("g1_any:5.adultcaresx") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("g2_any:5.adultcaresx") model6(mvp_s3) coef6("g2_any:5.adultcaresx") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("g3_any:5.adultcaresx") model9(mvp_s3) coef9("g3_any:5.adultcaresx")

    _coef_row9, handle(a5m) label("Monetary motive") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("__blank__") model3(mvp_s3) coef3("g1_any:1.Motive1") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("__blank__") model6(mvp_s3) coef6("g2_any:1.Motive1") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("__blank__") model9(mvp_s3) coef9("g3_any:1.Motive1")

    _coef_row9, handle(a5m) label("Entertainment motive") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("__blank__") model3(mvp_s3) coef3("g1_any:1.Motive2") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("__blank__") model6(mvp_s3) coef6("g2_any:1.Motive2") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("__blank__") model9(mvp_s3) coef9("g3_any:1.Motive2")

    _coef_row9, handle(a5m) label("Loneliness motive") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("__blank__") model3(mvp_s3) coef3("g1_any:1.Motive3") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("__blank__") model6(mvp_s3) coef6("g2_any:1.Motive3") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("__blank__") model9(mvp_s3) coef9("g3_any:1.Motive3")

    _coef_row9, handle(a5m) label("Cognitive motive") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("__blank__") model3(mvp_s3) coef3("g1_any:1.Motive4") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("__blank__") model6(mvp_s3) coef6("g2_any:1.Motive4") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("__blank__") model9(mvp_s3) coef9("g3_any:1.Motive4")

    _coef_row9, handle(a5m) label("Boredom motive") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("__blank__") model3(mvp_s3) coef3("g1_any:1.Motive5") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("__blank__") model6(mvp_s3) coef6("g2_any:1.Motive5") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("__blank__") model9(mvp_s3) coef9("g3_any:1.Motive5")

    _coef_row9, handle(a5m) label("Survey year 2023") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("__blank__") model3(mvp_s3) coef3("g1_any:2023.survey_year") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("__blank__") model6(mvp_s3) coef6("g2_any:2023.survey_year") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("__blank__") model9(mvp_s3) coef9("g3_any:2023.survey_year")

    _coef_row9, handle(a5m) label("Survey year 2024") ///
        model1(mvp_s1) coef1("__blank__") model2(mvp_s2) coef2("__blank__") model3(mvp_s3) coef3("g1_any:2024.survey_year") ///
        model4(mvp_s1) coef4("__blank__") model5(mvp_s2) coef5("__blank__") model6(mvp_s3) coef6("g2_any:2024.survey_year") ///
        model7(mvp_s1) coef7("__blank__") model8(mvp_s2) coef8("__blank__") model9(mvp_s3) coef9("g3_any:2024.survey_year")

    file write a5m "\midrule" _n

    _yesno_row9, handle(a5m) label("Demographic controls") ///
        c1("Yes") c2("Yes") c3("Yes") c4("Yes") c5("Yes") c6("Yes") c7("Yes") c8("Yes") c9("Yes")
    _yesno_row9, handle(a5m) label("Family environment controls") ///
        c1("No") c2("Yes") c3("Yes") c4("No") c5("Yes") c6("Yes") c7("No") c8("Yes") c9("Yes")
    _yesno_row9, handle(a5m) label("Gambling motives controls") ///
        c1("No") c2("No") c3("Yes") c4("No") c5("No") c6("Yes") c7("No") c8("No") c9("Yes")
    _yesno_row9, handle(a5m) label("Survey year fixed effects") ///
        c1("No") c2("No") c3("Yes") c4("No") c5("No") c6("Yes") c7("No") c8("No") c9("Yes")

    _stat_row9, handle(a5m) label("Observations") ///
        model1(mvp_s1) stat1("N") model2(mvp_s2) stat2("N") model3(mvp_s3) stat3("N") ///
        model4(mvp_s1) stat4("N") model5(mvp_s2) stat5("N") model6(mvp_s3) stat6("N") ///
        model7(mvp_s1) stat7("N") model8(mvp_s2) stat8("N") model9(mvp_s3) stat9("N")

    file write a5m "\midrule" _n
    file write a5m "\multicolumn{10}{l}{\textbf{Latent-error correlations from full specification (III)}} \\\\" _n
    file write a5m "rho(arcade, informal) & \multicolumn{9}{c}{`rho21_txt' [p=`p_rho21_txt'; chi2=`chi_rho21_txt']} \\\\" _n
    file write a5m "rho(arcade, age-restricted) & \multicolumn{9}{c}{`rho31_txt' [p=`p_rho31_txt'; chi2=`chi_rho31_txt']} \\\\" _n
    file write a5m "rho(informal, age-restricted) & \multicolumn{9}{c}{`rho32_txt' [p=`p_rho32_txt'; chi2=`chi_rho32_txt']} \\\\" _n
    file write a5m "Joint test all correlations = 0 & \multicolumn{9}{c}{chi2=`chi_joint_txt'; p=`p_joint_txt'} \\\\" _n

    _write_table_close, handle(a5m) ///
        note("Entries are coefficients from trivariate multivariate probit models estimated separately for progressive specifications I to III. I includes demographic controls only. II adds family environment controls. III adds gambling motives and survey year fixed effects. Standard errors are clustered at the wave-specific school level. The lower panel reports latent-error correlations and corresponding chi-square tests from the full specification only. The three gambling outcomes are overlapping rather than mutually exclusive.")

    file close a5m
}

log close
