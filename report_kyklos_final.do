
 //****************************************************************************//
 // Are Universal/Tribal social preferences stable? (Kyklos, R&R)              //
 // Replication file: every figure, test and descriptive statistic in          //
 //   - the paper:  kyklos_rr/Kyklos R&R.6.docx                                //
 //   - the ESM:    ESM-Kyklos-RR.2.docx                                       //
 // in the order in which they appear. Sections use the manuscript headings.  //
 // Built from report_kyklos.do (main experiment) and report_kyklos_rr.do     //
 // (additional experiment): no new analysis, only the reported ones.         //
 //****************************************************************************//

 // Notation
 //   TB (tribal behaviour) = gift to own-group recipient - gift to the
 //   other-group recipient. In the code TB is "cb": cb1, cb2, cb3 for
 //   Phases 1-3, and ch_cb1 = cb2 - cb1 is the change from Phase 1 to 2.
 //   ingroup_fav1 == 1: tribal in Phase 1 (TB > 0)
 //   outgroup_fav1 == 1: non-tribal in Phase 1 (universal TB = 0 or reverse
 //   discriminatory TB < 0)
 //
 // Two datasets, each in its own frame:
 //   frame main  main experiment (Sections 2, 3, 4.3, 5; ESM B, C, F1, F3)
 //               treat: 2 = Control, 3 = Fine-proTB, 4 = Fine-antiTB
 //               (1 = Baseline, not part of the paper: always excluded)
 //   frame add   additional experiment (Sections 4.1, 4.2; ESM E, F2)
 //               treat: 1 = Control, 2 = Prime-proTB, 3 = Fine-proTB-phase1
 //
 // Not produced here: Figures 1 and 4 (experimental design, TikZ sources in
 // kyklos_rr/figure1_design.tex and figure4_design.tex), Figure D1 (power
 // calculations) and the payments in Section 2.6 (earnings_calculations.do).
 //
 // Needs: cleanplots scheme, cibar, catcibar, grc1leg2, iebaltab (v7+).
 //
 // Two ways to run it
 //   - whole file:      do report_kyklos_final.do
 //   - inspection mode: run once the first part, from "Set-up" to the end of
 //     program tbscatter (the line "end", before the PAPER banner). After
 //     that, any section of PAPER or ESM can be selected and run on its own,
 //     in any order and as many times as needed:
 //       * paths are globals ($root, $dmain, $dadd, $out), so they survive
 //         between selections;
 //       * all variables, labels and dummies are built in the data
 //         preparation, so the sections only analyse and never create
 //         variables (no "already defined" errors on a second run);
 //       * every section starts with "frame change", so it works on the
 //         right experiment whatever was run before.
 //     Figure 2: run its block whole, from "qui sum" to "restore" (the
 //     numbers in the panels are globals $fig2_*). If a selection stops
 //     between preserve and restore, type "restore" before running it again.


 //~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Set-up ~~~~~~~~~~~~~

set more off
clear
clear frames
set scheme cleanplots

* project folder, raw data of the main experiment, raw data of the additional
* experiment, output (globals, so that they survive in inspection mode)
global root  "/home/eugenio/Dropbox/crowdout_ineq"
global dmain "$root/data"
global dadd  "$root"
global out   "$root/kyklos_rr/replication"

qui cd "$root"
cap mkdir "$out"


 //~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Preparing the dataset: main experiment ~~~~~

frame create main
frame change main

* sessions 1-2 (Control, Fine-proTB) are in final.csv and
* additional_baseline.csv; session 3 (Fine-antiTB) is in treat_crowdout.csv
tempfile baseline sessions12
qui import delimited "$dmain/additional_baseline.csv", varnames(1) ///
    case(lower) clear
qui save `baseline'

qui import delimited "$dmain/final.csv", varnames(1) case(lower) clear
qui append using `baseline', force

qui drop if sessionis_demo == 1
qui drop if participant_current_page_name != "Completion"

rename gpid_inequalities1playerprolific participant_id
rename participantid_in_session id
rename dictator_gp1player* *
qui drop payoff role
rename final_questionnaire1player* *
encode sessioncode, gen(session)

keep session id participant_id participant_current_page_name ///
    participant_index_in_pages gp_id treatment ret_final_scor ///
    ret_answers av_score endowment d_low1 d_high1 d_yellow_low1 ///
    d_yellow_high1 d_green_low1 d_green_high1 d_low2 d_high2 ///
    d_yellow_low2 d_yellow_high2 d_green_low2 d_green_high2 d_low3 ///
    d_high3 d_yellow_low3 d_yellow_high3 d_green_low3 d_green_high3 age ///
    gender educat employ countr experi politi econom
qui save `sessions12'

qui import delimited "$dmain/treat_crowdout.csv", varnames(1) case(lower) ///
    clear

qui drop if sessionis_demo == 1
qui drop if participant_current_page_name != "Completion"

rename gpid_inequalities1playerprolific participant_id
rename participantid_in_session id
rename dictator_gp1player* *
qui drop payoff
rename final_questionnaire1player* *
encode sessioncode, gen(session)

keep session id participant_id participant_current_page_name ///
    participant_index_in_pages gp_id treatment ret_final_scor ///
    ret_answers av_score endowment d_low1 d_high1 d_yellow_low1 ///
    d_yellow_high1 d_green_low1 d_green_high1 d_low2 d_high2 ///
    d_yellow_low2 d_yellow_high2 d_green_low2 d_green_high2 d_low3 ///
    d_high3 d_yellow_low3 d_yellow_high3 d_green_low3 d_green_high3 age ///
    gender educat employ countr experi politi econom

qui append using `sessions12'

* treatments, with the names used in the paper
qui keep if inlist(treatment, "noid_noineq50", "id_noineq50", ///
    "id_noineq50_crowdout", "id_noineq50_crowdout_alt")
qui encode treatment, gen(treat0)
qui recode treat0 (1 = 2 "Control") (2 = 3 "Fine-proTB") ///
    (4 = 1 "Baseline") (3 = 4 "Fine-antiTB"), gen(treat)
drop treat0
label variable treat "Treatment"

* gifts to the own-group and other-group recipient, Phases 1-3
* (gp_id: 1 = YELLOW, 2 = GREEN, missing = Baseline without groups)
forvalues i = 1/3 {
    qui gen own`i' = .
    qui replace own`i' = d_yellow_low`i' if gp_id == 1
    qui replace own`i' = d_green_low`i' if gp_id == 2
    qui replace own`i' = d_low`i' if gp_id == .
    label variable own`i' "Own"

    qui gen other`i' = .
    qui replace other`i' = d_yellow_low`i' if gp_id == 2
    qui replace other`i' = d_green_low`i' if gp_id == 1
    qui replace other`i' = d_low`i' if gp_id == .
    label variable other`i' "Other"
}

* TB (difference measure) and its change from Phase 1 to Phase 2
qui gen cb1 = own1 - other1
qui gen cb2 = own2 - other2
qui gen cb3 = own3 - other3
label variable cb1 "Tribalism Phase 1"
label variable cb2 "Tribalism Phase 2"
label variable cb3 "Tribalism Phase 3"
qui gen ch_cb1 = cb2 - cb1
label variable ch_cb1 "Change in tribalism"

* ratio measure (ESM Appendix B)
qui gen r_cb1 = own1/other1
qui gen r_cb2 = own2/other2
qui gen r_cb3 = own3/other3
label variable r_cb1 "Ratio Phase 1"
label variable r_cb2 "Ratio Phase 2"
label variable r_cb3 "Ratio Phase 3"
qui gen r_ch_cb1 = r_cb2 - r_cb1

* types: tribal (own > other) and non-tribal (own <= other), Phases 1-3
forvalues i = 1/3 {
    qui gen ingroup_fav`i' = own`i' > other`i'
    qui gen outgroup_fav`i' = own`i' <= other`i'
    qui replace ingroup_fav`i' = 1 if treat == 1
    qui replace outgroup_fav`i' = 1 if treat == 1
}
label define types 0 "TSP" 1 "USP/RDSP"
label values outgroup_fav1 types
label values outgroup_fav2 types

encode countr, gen(d_countr)

* --- Variables for the individual tests ----------------------------------
* Built here rather than in the sections, so that each section can be run
* on its own and more than once (inspection mode)

* 3.1: tribal subjects (TB1 > 0) in Control and Fine-proTB whose TB goes
* down from Phase 1 to Phase 2: by any amount, by more than 5, by 10 or more
gen crowded_out_procb = .
replace crowded_out_procb = 1 if ingroup_fav1 & inlist(treat, 2, 3) & ///
    ch_cb1 < 0
replace crowded_out_procb = 0 if ingroup_fav1 & inlist(treat, 2, 3) & ///
    ch_cb1 >= 0

gen crowded_out_procb2 = .
replace crowded_out_procb2 = 1 if ingroup_fav1 & inlist(treat, 2, 3) & ///
    ch_cb1 < -5
replace crowded_out_procb2 = 0 if ingroup_fav1 & inlist(treat, 2, 3) & ///
    ch_cb1 >= -5

gen crowded_out_procb3 = .
replace crowded_out_procb3 = 1 if ingroup_fav1 & inlist(treat, 2, 3) & ///
    ch_cb1 <= -10
replace crowded_out_procb3 = 0 if ingroup_fav1 & inlist(treat, 2, 3) & ///
    ch_cb1 > -10

* 3.1: TB <= 0 in Phase 2 (i.e. the fine is paid in Fine-proTB)
gen byte tb2_le0 = cb2 <= 0 if !missing(cb2)

* 3.2: non-tribal subjects (TB1 <= 0) in Control and Fine-proTB who show
* non-marginal tribalism in Phase 2: TB2 > 1 (more than the minimum needed
* to avoid the fine), TB2 > 5, TB2 > 10. The thresholds are on the level of
* TB in Phase 2, as in the paper.
gen crowded_in_procb = .
replace crowded_in_procb = 1 if outgroup_fav1 & inlist(treat, 2, 3) & ///
    cb2 > 1
replace crowded_in_procb = 0 if outgroup_fav1 & inlist(treat, 2, 3) & ///
    cb2 <= 1

gen crowded_in_procb2 = .
replace crowded_in_procb2 = 1 if outgroup_fav1 & inlist(treat, 2, 3) & ///
    cb2 > 5
replace crowded_in_procb2 = 0 if outgroup_fav1 & inlist(treat, 2, 3) & ///
    cb2 <= 5

gen crowded_in_procb3 = .
replace crowded_in_procb3 = 1 if outgroup_fav1 & inlist(treat, 2, 3) & ///
    cb2 > 10
replace crowded_in_procb3 = 0 if outgroup_fav1 & inlist(treat, 2, 3) & ///
    cb2 <= 10

* 4.3, Control and Fine-antiTB
* non-tribal subjects who become tribal (TB2 > 0) in Phase 2
gen crowded_out_anticb = .
replace crowded_out_anticb = 1 if outgroup_fav1 & inlist(treat, 2, 4) & ///
    cb2 > 0
replace crowded_out_anticb = 0 if outgroup_fav1 & inlist(treat, 2, 4) & ///
    cb2 <= 0

* non-tribal subjects who are tribal in Phase 2: still tribal in Phase 3?
gen crowded_out_anticb3 = .
replace crowded_out_anticb3 = 1 if outgroup_fav1 & inlist(treat, 2, 4) ///
    & own2 > other2 & own3 > other3
replace crowded_out_anticb3 = 0 if outgroup_fav1 & inlist(treat, 2, 4) ///
    & own2 > other2 & own3 <= other3

* tribal subjects who move to reverse discrimination (TB < 0) in Phase 2
gen crowded_in_anticb = .
replace crowded_in_anticb = 1 if ingroup_fav1 & inlist(treat, 2, 4) & ///
    own2 < other2
replace crowded_in_anticb = 0 if ingroup_fav1 & inlist(treat, 2, 4) & ///
    own2 >= other2

* tribal subjects who are non-tribal in Phase 2: still non-tribal in Phase 3?
gen crowded_in_anticb2 = .
replace crowded_in_anticb2 = 1 if ingroup_fav1 & inlist(treat, 2, 4) & ///
    own2 <= other2 & own3 <= other3
replace crowded_in_anticb2 = 0 if ingroup_fav1 & inlist(treat, 2, 4) & ///
    own2 <= other2 & own3 > other3

* --- Labels, recodes and dummies for ESM Appendix C ------------------------
label variable gender "Gender"
label define l_gender 1 "Male" 2 "Female" 3 "Other"
label values gender l_gender
label variable age "Age"
label variable econom "Economics"
label variable politi "Politics"
label variable experi "Number of prev. experiments"
label variable countr "Country of residence"

label define l_educat 1 "Below H.S." 2 "H.S." 3 "Some uni" 4 "Undergrad" ///
    5 "Master's" 6 "Ph.D." 7 "Not stated"
label values educat l_educat
label define l_employ 1 "Employed" 2 "Unemployed" 3 "Retired" ///
    4 "Student" 5 "Not looking" 6 "Not stated"
label values employ l_employ

* categories of Table C2
recode educat (1 = 1 "Low education") (2 3 = 2 "High school") ///
    (4 5 6 = 3 "University degree") (7 = .), gen(educat2)
recode employ (1 = 1 "Employed") (2 = 2 "Unemployed") ///
    (3 4 5 = 3 "NEET") (6 = .), gen(employ2)

* dummies for the balance tests (Table C2)
qui tab gender, gen(d_gender)
qui tab educat2, gen(d_educat)
qui tab employ2, gen(d_employ)
qui tab d_countr, gen(dd_countr)


 //~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Preparing the dataset: additional experiment ~~~

frame create add
frame change add

qui import delimited "$dadd/all_apps_wide_2026-10-20.csv", varnames(1) ///
    case(lower) clear

qui drop if sessionis_demo == 1
qui drop if participant_current_page_name != "Completion"

rename gpid_inequalities1playerprolific participant_id
rename participantid_in_session id
rename dictator_gp1player* *
qui drop payoff role id_in_group
rename final_questionnaire1player* *
encode sessioncode, gen(session)

keep session id participant_id participant_current_page_name ///
    participant_index_in_pages gp_id treatment ret_final_scor ret_answers ///
    endowment d_yellow_low1 d_green_low1 d_yellow_low2 d_green_low2 ///
    d_yellow_low3 d_green_low3 age gender educat employ countr experi politi ///
    econom

* treatments, with the names used in the paper
gen treat = .
qui replace treat = 1 if treatment == "id_noineq50"
qui replace treat = 2 if treatment == "id_noineq50_prime"
qui replace treat = 3 if treatment == "id_noineq50_crowdout1st"
label define l_treat 1 "Control" 2 "Prime-proTB" 3 "Fine-proTB-phase1"
label values treat l_treat
label variable treat "Treatment"

* gifts to the own-group and other-group recipient, Phases 1-3
forvalues i = 1/3 {
    qui gen own`i' = .
    qui replace own`i' = d_yellow_low`i' if gp_id == 1
    qui replace own`i' = d_green_low`i' if gp_id == 2
    label variable own`i' "Own"

    qui gen other`i' = .
    qui replace other`i' = d_yellow_low`i' if gp_id == 2
    qui replace other`i' = d_green_low`i' if gp_id == 1
    label variable other`i' "Other"
}

* TB and its change from Phase 1 to Phase 2
qui gen cb1 = own1 - other1
qui gen cb2 = own2 - other2
qui gen cb3 = own3 - other3
label variable cb1 "Tribalism Phase 1"
label variable cb2 "Tribalism Phase 2"
label variable cb3 "Tribalism Phase 3"
qui gen ch_cb1 = cb2 - cb1
label variable ch_cb1 "Change in tribalism"

* types: tribal (own > other) and non-tribal (own <= other), Phases 1-3
forvalues i = 1/3 {
    qui gen ingroup_fav`i' = own`i' > other`i'
    qui gen outgroup_fav`i' = own`i' <= other`i'
}
label define types 0 "TSP" 1 "USP/RDSP"
label values outgroup_fav1 types
label values outgroup_fav2 types

encode countr, gen(d_countr)

* --- Variables for the individual tests ----------------------------------
* Built here rather than in the sections, so that each section can be run
* on its own and more than once (inspection mode)

* 4.1 (and E.4): tribal subjects (TB1 > 0) whose TB goes down from Phase 1
* to Phase 2: by any amount, by more than 5, by 10 or more
gen crowded_out_procb = .
replace crowded_out_procb = 1 if ingroup_fav1 & ch_cb1 < 0
replace crowded_out_procb = 0 if ingroup_fav1 & ch_cb1 >= 0

gen crowded_out_procb2 = .
replace crowded_out_procb2 = 1 if ingroup_fav1 & ch_cb1 < -5
replace crowded_out_procb2 = 0 if ingroup_fav1 & ch_cb1 >= -5

gen crowded_out_procb3 = .
replace crowded_out_procb3 = 1 if ingroup_fav1 & ch_cb1 <= -10
replace crowded_out_procb3 = 0 if ingroup_fav1 & ch_cb1 > -10

* 4.1 (and E.4): non-tribal subjects (TB1 <= 0) who show non-marginal
* tribalism in Phase 2: TB2 > 1, TB2 > 5, TB2 > 10 (thresholds on the level
* of TB in Phase 2)
gen crowded_in_procb = .
replace crowded_in_procb = 1 if outgroup_fav1 & cb2 > 1
replace crowded_in_procb = 0 if outgroup_fav1 & cb2 <= 1

gen crowded_in_procb2 = .
replace crowded_in_procb2 = 1 if outgroup_fav1 & cb2 > 5
replace crowded_in_procb2 = 0 if outgroup_fav1 & cb2 <= 5

gen crowded_in_procb3 = .
replace crowded_in_procb3 = 1 if outgroup_fav1 & cb2 > 10
replace crowded_in_procb3 = 0 if outgroup_fav1 & cb2 <= 10

* 4.2: tribal (TB > 0) or non-tribal (TB <= 0) in Phase 1, for Figure 6
gen tribal1 = ingroup_fav1
label define l_tribal 0 "Non-tribal" 1 "Tribal"
label values tribal1 l_tribal

* --- Labels, recodes and dummies for ESM Appendix E ------------------------
label variable gender "Gender"
label define l_gender 1 "Male" 2 "Female" 3 "Other" 4 "Not stated"
label values gender l_gender
label variable age "Age"
label variable econom "Economics"
label variable politi "Politics"
label variable experi "Number of prev. experiments"
label variable countr "Country of residence"

label define l_educat 1 "Below H.S." 2 "H.S." 3 "Some uni" 4 "Undergrad" ///
    5 "Master's" 6 "Ph.D." 7 "Not stated"
label values educat l_educat
label define l_employ 1 "Employed" 2 "Unemployed" 3 "Retired" 4 "Student" ///
    5 "Not looking" 6 "Not stated"
label values employ l_employ

* categories of Table E2
recode educat (1 = 1 "Low education") (2 3 = 2 "High school") ///
    (4 5 6 = 3 "University degree") (7 = .), gen(educat2)
recode employ (1 = 1 "Employed") (2 = 2 "Unemployed") (3 4 5 = 3 "NEET") ///
    (6 = .), gen(employ2)

* dummies for the balance tests (Table E2)
qui tab gender, gen(d_gender)
qui tab educat2, gen(d_educat)
qui tab employ2, gen(d_employ)
qui tab d_countr, gen(dd_countr)

* E.4: the unbalanced groups, dropped one at a time in the robustness check:
* high school education, and Canada, Egypt, Vietnam
gen byte ex_educ = educat2 == 2
gen byte ex_ctry = inlist(d_countr, "Canada":d_countr, "Egypt":d_countr, ///
    "Vietnam":d_countr)
label variable ex_educ "High school"
label variable ex_ctry "Canada, Egypt, Vietnam"


 //~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Program for Figures 3, 5, 7, F1-F3

* tbscatter: TB in Phase 1 (x) against TB in Phase 2 or 3 (y), all subjects,
* one panel per arm (Control, treatment), one marker per (TB1, TBy) cell.
* Marker area is proportional to the number of subjects in the cell. Marker
* colour is the Phase 1 type, as in Figure 2: red tribal (TB1 > 0), grey
* universal (TB1 = 0), blue reverse discriminatory (TB1 < 0). Dashed line:
* 45 degrees (same TB in both phases).
* Needs in memory: treat (labelled), cb1, cb2, cb3.
*   phase():  the Phase on the y axis (default 2; 3 for ESM Appendix F)
*   region(): what the treatment does in Phase 2
*             pro   = fine if TB <= 0 (Fine-proTB): shades TB2 <= 0
*             anti  = fine if TB > 0  (Fine-antiTB): shades TB2 > 0
*             prime = no fine, nudge "about 9 more tokens": line at 9
*             none  = nothing (with phase(3): no incentive in Phase 3)
*   legpos(): clock position of the legend in the Control panel (default 5)
capture program drop tbscatter
program define tbscatter
    syntax , ctrl(integer) trt(integer) region(string) file(string) ///
        [lo(integer -40) hi(integer 80) base(real 1.05) phase(integer 2) ///
        legpos(integer 5)]

    preserve
    local yv cb`phase'
    qui keep if inlist(treat, `ctrl', `trt') & !missing(cb1, `yv')
    qui gen byte type = cond(cb1 > 0, 1, cond(cb1 == 0, 2, 3))
    qui contract treat type cb1 `yv'

    local col1 cranberry
    local col2 gs7
    local col3 navy
    local name1 "Tribal (TB > 0)"
    local name2 "Universal (TB = 0)"
    local name3 "Reverse discr. (TB < 0)"

    foreach arm in ctrl trt {
        local t = ``arm''
        local plots
        local k = 0
        local order

        * shaded region or reference line for what Phase 2 of the treatment does
        local extra
        if "`arm'" == "trt" & "`region'" == "pro" {
            local plots `plots' (scatteri 0.5 `lo' 0.5 `hi', recast(area) ///
                base(`lo') fcolor(gs14) lwidth(none))
            local ++k
            local extra text(`=`lo'+6' `=`hi'-2' "Fined: TB {&le} 0", ///
                place(w) size(small) color(gs6))
        }
        if "`arm'" == "trt" & "`region'" == "anti" {
            local plots `plots' (scatteri `hi' `lo' `hi' `hi', recast(area) ///
                base(0.5) fcolor(gs14) lwidth(none))
            local ++k
            local extra text(`=`hi'-4' `=`lo'+2' "Fined: TB > 0", ///
                place(e) size(small) color(gs6))
        }
        if "`arm'" == "trt" & "`region'" == "prime" {
            local extra yline(9, lpattern(shortdash) lcolor(gs8)) ///
                text(4 `=`hi'-2' "Prime: about 9 more", place(w) ///
                size(small) color(gs6))
        }

        * 45-degree line
        local plots `plots' (function y = x, range(`lo' `hi') ///
            lpattern(dash) lcolor(gs9) lwidth(thin))
        local ++k

        * bubbles: one layer per (count, type), area proportional to count.
        * Largest first, so that small bubbles are drawn on top. The legend
        * key of each type is its smallest bubble
        qui levelsof _freq if treat == `t', local(ns)
        local nn : word count `ns'
        forvalues i = `nn'(-1)1 {
            local n : word `i' of `ns'
            local ms : di %4.2f `base'*sqrt(`n')
            forvalues ty = 1/3 {
                qui count if treat == `t' & type == `ty' & _freq == `n'
                if r(N) == 0 continue
                local plots `plots' (scatter `yv' cb1 if treat == `t' & ///
                    type == `ty' & _freq == `n', msymbol(O) msize(`ms') ///
                    mfcolor(`col`ty''%35) mlcolor(`col`ty'') mlwidth(thin))
                local ++k
                local key`ty' `k'
            }
        }
        forvalues ty = 1/3 {
            if "`key`ty''" != "" local order `order' `key`ty'' "`name`ty''"
            local key`ty'
        }

        if "`arm'" == "ctrl" local leg legend(order(`order') cols(1) ///
            ring(0) pos(`legpos') size(small) region(lcolor(gs12)) ///
            symxsize(*0.4) title("Type in Phase 1", size(small)))
        else local leg legend(off)

        twoway `plots', title("`: label (treat) `t''") ///
            xtitle(TB in Phase 1) ytitle(TB in Phase `phase') ///
            xlabel(`lo'(20)`hi', grid) ylabel(`lo'(20)`hi', grid angle(0)) ///
            xscale(range(`lo' `hi')) yscale(range(`lo' `hi')) ///
            xline(0, lcolor(gs12) lwidth(thin)) aspectratio(1) ///
            `extra' `leg' name(sc_`arm', replace) nodraw
    }

    graph combine sc_ctrl sc_trt, cols(2) xsize(10) ysize(5.2) iscale(*1.2)
    graph export "`file'", replace width(2200)
    restore
end


 //****************************************************************************//
 //                                 PAPER                                      //
 //****************************************************************************//


 // ╭──────────────────────────────────────────────────────────────╮
 // │ 2.6 Procedures (main experiment)                             │
 // ╰──────────────────────────────────────────────────────────────╯

frame change main

* subjects per arm: Control 71, Fine-proTB 78, Fine-antiTB 79
tabulate treat if treat > 1


 // ╭──────────────────────────────────────────────────────────────╮
 // │ 3. The Results                                               │
 // ╰──────────────────────────────────────────────────────────────╯

frame change main

* --- Figure 2: distribution of TB in Phase 1, all subjects -------------------

* tribal (TB > 0), universal (TB = 0) and reverse discriminatory (TB < 0)
* subjects: 32, 35, 4 in the Control; 24, 45, 9 in Fine-proTB
tabulate treat ingroup_fav1 if inlist(treat, 2, 3)
tabulate treat if inlist(treat, 2, 3) & own1 == other1
tabulate treat if inlist(treat, 2, 3) & own1 < other1

* mean TB (SD): 8.92 (17.77) in the Control, 4.68 (15.82) in Fine-proTB;
* signrank test of TB = 0: p < 0.0001 and p = 0.009
tabstat cb1 if inlist(treat, 2, 3), by(treat) stat(mean sd N) nototal
signrank cb1 = 0 if treat == 2
signrank cb1 = 0 if treat == 3

* the figure: bins of width 5 centred on multiples of 5. Every TB in
* Phase 1 is 0 or at least 5 in absolute value, so the bin at 0 holds
* exactly the universal subjects. Mean, SD and p-value in each panel
* (globals, so that the graph commands can be rerun on their own)
qui sum cb1 if treat == 2
global fig2_m2 : di %4.2f r(mean)
global fig2_s2 : di %5.2f r(sd)
qui signrank cb1 = 0 if treat == 2
global fig2_p2 = 2*normprob(-abs(r(z)))
global fig2_p2 : di "p " cond($fig2_p2 < 0.0001, "< 0.0001", ///
    "= " + strofreal($fig2_p2, "%5.3f"))

qui sum cb1 if treat == 3
global fig2_m3 : di %4.2f r(mean)
global fig2_s3 : di %5.2f r(sd)
qui signrank cb1 = 0 if treat == 3
global fig2_p3 = 2*normprob(-abs(r(z)))
global fig2_p3 : di "p " cond($fig2_p3 < 0.0001, "< 0.0001", ///
    "= " + strofreal($fig2_p3, "%5.3f"))

preserve
keep if inlist(treat, 2, 3)
gen bin = round(cb1/5)*5
assert sign(bin) == sign(cb1)
contract treat bin
bysort treat: egen tot = total(_freq)
gen pct = 100*_freq/tot

* left panel: Control (with the legend)
twoway (bar pct bin if bin > 0 & treat == 2, barw(4) ///
        fcolor(cranberry%80) lcolor(cranberry)) ///
    (bar pct bin if bin == 0 & treat == 2, barw(4) ///
        fcolor(gs9%80) lcolor(gs7)) ///
    (bar pct bin if bin < 0 & treat == 2, barw(4) ///
        fcolor(navy%80) lcolor(navy)), ///
    title("Control") xtitle(TB in Phase 1) ///
    ytitle(Percent) xlabel(-30(10)80) ylabel(0(10)70) ///
    text(42 22 "Mean TB = $fig2_m2 (SD $fig2_s2)" "Signrank $fig2_p2", place(e) ///
        size(medsmall) justification(left)) ///
    legend(order(1 "Tribal (TB > 0)" 2 "Universal (TB = 0)" ///
        3 "Reverse discriminatory (TB < 0)") cols(1) ring(0) pos(1) ///
        size(small) region(lcolor(gs12))) ///
    name(tb1_2, replace) nodraw

* right panel: Fine-proTB
twoway (bar pct bin if bin > 0 & treat == 3, barw(4) ///
        fcolor(cranberry%80) lcolor(cranberry)) ///
    (bar pct bin if bin == 0 & treat == 3, barw(4) ///
        fcolor(gs9%80) lcolor(gs7)) ///
    (bar pct bin if bin < 0 & treat == 3, barw(4) ///
        fcolor(navy%80) lcolor(navy)), ///
    title("Fine-proTB") xtitle(TB in Phase 1) ///
    ytitle(Percent) xlabel(-30(10)80) ylabel(0(10)70) ///
    text(42 22 "Mean TB = $fig2_m3 (SD $fig2_s3)" "Signrank $fig2_p3", place(e) ///
        size(medsmall) justification(left)) ///
    legend(off) name(tb1_3, replace) nodraw

graph combine tb1_2 tb1_3, cols(2) ycommon xsize(10) ysize(4.5) iscale(*1.35)
graph export "$out/fig2_distribution_tb_phase1.png", replace width(2200)
restore

* --- Text after Figure 2: TB in the Control, all three Phases ---------------

* mean TB (SD): 8.92 (17.77), 11.55 (18.22), 9.65 (24.16);
* signrank p < 0.0001, p < 0.0001, p = 0.0003
tabstat cb1 cb2 cb3 if treat == 2, stat(mean sd N)
signrank cb1 = 0 if treat == 2
signrank cb2 = 0 if treat == 2
signrank cb3 = 0 if treat == 2


 // ╭──────────────────────────────────────────────────────────────╮
 // │ 3.1 Instability among subjects with tribal preferences       │
 // ╰──────────────────────────────────────────────────────────────╯

frame change main

* --- Figure 3: TB in Phase 1 vs Phase 2, Control vs Fine-proTB --------------

tbscatter, ctrl(2) trt(3) region(pro) ///
    file("$out/fig3_scatter_tb12_fineprotb.png")

* notes to Figure 3: mean TB (SD) in Phases 1 and 2 by Phase 1 type
* tribal: Control 22.28 (18.01) -> 24.53 (18.59), n = 32;
*         Fine-proTB 21.46 (17.48) -> 15.38 (21.79), n = 24
tabstat cb1 cb2 if inlist(treat, 2, 3) & ingroup_fav1, by(treat) ///
    stat(mean sd N) nototal
* non-tribal: Control -2.05 (6.56) -> 0.90 (8.42), n = 39;
*             Fine-proTB -2.78 (6.85) -> 4.09 (17.01), n = 54
tabstat cb1 cb2 if inlist(treat, 2, 3) & outgroup_fav1, by(treat) ///
    stat(mean sd N) nototal

* --- Aggregate test: change in TB of tribal subjects (p = 0.0482) -----------

ranksum ch_cb1 if inlist(treat, 2, 3) & ingroup_fav1, by(treat) exact

* --- Individual test: crowding-out among tribal subjects --------------------

* reduction in TB: 12/24 vs 5/32 (chi2 p = 0.006)
tabulate crowded_out_procb treat if inlist(treat, 2, 3), col chi2

* reduction larger than 5: 11 vs 5 (chi2 p = 0.013)
tabulate crowded_out_procb2 treat if inlist(treat, 2, 3), col chi2

* reduction of 10 or more: 10 vs 5 (chi2 p = 0.029)
tabulate crowded_out_procb3 treat if inlist(treat, 2, 3), col chi2

* tribal subjects who give up TB in Phase 2 (TB <= 0, i.e. pay the fine in
* Fine-proTB): 7/24 (29.2%) vs 3/32 (9.4%)
tabulate treat tb2_le0 if inlist(treat, 2, 3) & ingroup_fav1, row


 // ╭──────────────────────────────────────────────────────────────╮
 // │ 3.2 Instability among subjects with non-tribal preferences   │
 // ╰──────────────────────────────────────────────────────────────╯

frame change main

* --- Aggregate test: change in TB of non-tribal subjects (p = 0.0564) -------

ranksum ch_cb1 if inlist(treat, 2, 3) & outgroup_fav1, by(treat)

* --- Individual test: crowding-in among non-tribal subjects -----------------
* thresholds are on TB in Phase 2 (cb2), see the data preparation

* TB2 > 1: 20/54 (37.0%) vs 6/39 (15.4%) (chi2 p = 0.022)
tabulate crowded_in_procb treat if inlist(treat, 2, 3), col chi2

* TB2 > 5: 15 vs 5 (chi2 p = 0.083)
tabulate crowded_in_procb2 treat if inlist(treat, 2, 3), col chi2

* TB2 > 10: 11 vs 3 (chi2 p = 0.092)
tabulate crowded_in_procb3 treat if inlist(treat, 2, 3), col chi2

* --- Aggregate change in TB, all subjects -----------------------------------
* mean change 2.63 in the Control vs 2.88 in Fine-proTB (ranksum p = 0.678,
* the "Exact prob" line)
tabstat ch_cb1 if inlist(treat, 2, 3), by(treat) stat(mean sd N) nototal
ranksum ch_cb1 if inlist(treat, 2, 3), by(treat)


 // ╭──────────────────────────────────────────────────────────────╮
 // │ 3.3 Does crowding-out/in of Phase 2 persist in Phase 3?      │
 // ╰──────────────────────────────────────────────────────────────╯

frame change main

* crowded-out tribal subjects in Fine-proTB: TB in Phase 3 vs Phase 1
* (signrank p = 0.4701)
signrank cb3 = cb1 if crowded_out_procb == 1 & treat == 3

* crowded-in non-tribal subjects in Fine-proTB (TB2 > 1, N = 20): mean TB
* -1.50 in Phase 1 and 13.40 in Phase 3; signrank of TB3 = 0, p = 0.0092,
* and of TB3 = TB1, p = 0.0083
tabstat cb1 cb3 if crowded_in_procb == 1 & treat == 3, stat(mean sd N)
signrank cb3 = 0 if crowded_in_procb == 1 & treat == 3, exact
signrank cb1 = cb3 if crowded_in_procb == 1 & treat == 3, exact

* Figure F1 (ESM Appendix F) is produced in the ESM part below


 // ╭──────────────────────────────────────────────────────────────╮
 // │ 4. Robustness check experiments                              │
 // ╰──────────────────────────────────────────────────────────────╯

* Figure 4 (design of the robustness checks): kyklos_rr/figure4_design.tex


 // ╭──────────────────────────────────────────────────────────────╮
 // │ 4.1 A social information nudge treatment                     │
 // ╰──────────────────────────────────────────────────────────────╯

frame change add

* --- Figure 5: TB in Phase 1 vs Phase 2, Control vs Prime-proTB -------------

tbscatter, ctrl(1) trt(2) region(prime) ///
    file("$out/fig5_scatter_tb12_primeprotb.png")

* notes to Figure 5: subjects per arm (Control 82, Prime-proTB 80) and mean
* TB (SD) in Phases 1 and 2 by Phase 1 type
tabulate treat
* tribal: Control 19.64 (10.97) -> 18.75 (15.31), n = 28;
*         Prime-proTB 21.90 (15.04) -> 14.67 (11.29), n = 21
tabstat cb1 cb2 if inlist(treat, 1, 2) & ingroup_fav1, by(treat) ///
    stat(mean sd N) nototal
* non-tribal: Control -0.83 (4.32) -> 2.69 (8.05), n = 54;
*             Prime-proTB -2.12 (6.77) -> 4.75 (9.61), n = 59
tabstat cb1 cb2 if inlist(treat, 1, 2) & outgroup_fav1, by(treat) ///
    stat(mean sd N) nototal

* --- Crowding-out among tribal subjects -------------------------------------

* reduction in TB: 57.1% vs 28.6% (chi2 p = 0.044)
tabulate crowded_out_procb treat if inlist(treat, 1, 2), col chi2

* reduction larger than 5 (chi2 p = 0.299)
tabulate crowded_out_procb2 treat if inlist(treat, 1, 2), col chi2

* reduction of 10 or more (chi2 p = 0.299)
tabulate crowded_out_procb3 treat if inlist(treat, 1, 2), col chi2

* --- Crowding-in among non-tribal subjects ----------------------------------

* TB2 > 1: 35.6% vs 16.7% (chi2 p = 0.023)
tabulate crowded_in_procb treat if inlist(treat, 1, 2), col chi2

* TB2 > 5: 30.5% vs 14.8% (chi2 p = 0.048)
tabulate crowded_in_procb2 treat if inlist(treat, 1, 2), col chi2

* TB2 > 10: 11.9% vs 13.0% (chi2 p = 0.859)
tabulate crowded_in_procb3 treat if inlist(treat, 1, 2), col chi2

* --- Aggregate change in TB, all subjects -----------------------------------
* mean change 2.01 in the Control vs 3.16 in Prime-proTB (ranksum p = 0.497,
* the "Exact prob" line)
tabstat ch_cb1 if inlist(treat, 1, 2), by(treat) stat(mean sd N) nototal
ranksum ch_cb1 if inlist(treat, 1, 2), by(treat)


 // ╭──────────────────────────────────────────────────────────────╮
 // │ 4.2 A simple between-subject treatment                       │
 // ╰──────────────────────────────────────────────────────────────╯

frame change add

* --- Figure 6: Phase 1, Control vs Fine-proTB-phase1 -----------------------
* left panel: share of tribal (TB > 0) and non-tribal (TB <= 0) subjects;
* right panel: mean TB. 95% confidence intervals
catcibar tribal1 if inlist(treat, 1, 3), over(treat) proportion ///
    colors(navy maroon) legend(rows(1) pos(6)) ///
    ytitle(Share of subjects) name(g_types, replace)
cibar cb1 if inlist(treat, 1, 3), over(treat) barcolor(navy maroon) ///
    baropts(fintensity(inten80)) ///
    graphopts(ytitle(Mean TB) ylabel(0(2)14) legend(pos(6) rows(1)) ///
    name(g_tb, replace))
grc1leg2 g_types g_tb, legendfrom(g_types) cols(2) xsize(10) ysize(4.5)
graph export "$out/fig6_fine1st_types_tb.png", replace width(2200)

* share of tribal subjects: 34% in the Control vs 61% in Fine-proTB-phase1
* (chi2 p < 0.001)
tabulate tribal1 treat if inlist(treat, 1, 3), col chi2

* mean TB (SD): 6.16 (12.15) vs 6.80 (11.47) (ranksum p = 0.131)
tabstat cb1 if inlist(treat, 1, 3), by(treat) stat(mean sd N) nototal
ranksum cb1 if inlist(treat, 1, 3), by(treat)

* mean TB among subjects with TB > 1: 19.6 vs 15.5 (ranksum p = 0.045)
tabstat cb1 if inlist(treat, 1, 3) & cb1 > 1, by(treat) stat(mean sd N) ///
    nototal
ranksum cb1 if inlist(treat, 1, 3) & cb1 > 1, by(treat)

* footnote 8: tribal vs non-tribal in Phases 2 and 3, no adjustment in
* either arm (p = 0.748 and p = 0.515)
ranksum ingroup_fav2 if inlist(treat, 1, 3), by(treat)
ranksum ingroup_fav3 if inlist(treat, 1, 3), by(treat)


 // ╭──────────────────────────────────────────────────────────────╮
 // │ 4.3 A treatment with a fine against tribalism                │
 // ╰──────────────────────────────────────────────────────────────╯

frame change main

* --- Figure 7: TB in Phase 1 vs Phase 2, Control vs Fine-antiTB -------------

tbscatter, ctrl(2) trt(4) region(anti) ///
    file("$out/fig7_scatter_tb12_fineantitb.png")

* notes to Figure 7: mean TB (SD) in Phases 1 and 2 by Phase 1 type
* tribal: Control 22.28 (18.01) -> 24.53 (18.59), n = 32;
*         Fine-antiTB 16.03 (8.13) -> 7.05 (14.04), n = 39
tabstat cb1 cb2 if inlist(treat, 2, 4) & ingroup_fav1, by(treat) ///
    stat(mean sd N) nototal
* non-tribal: Control -2.05 (6.56) -> 0.90 (8.42), n = 39;
*             Fine-antiTB -1.00 (4.41) -> -0.72 (10.90), n = 40
tabstat cb1 cb2 if inlist(treat, 2, 4) & outgroup_fav1, by(treat) ///
    stat(mean sd N) nototal

* --- Crowding-out of non-tribal preferences ---------------------------------

* non-tribal subjects who become tribal (TB2 > 0) in Phase 2: 8/40 (20%)
* vs 6/39 (15.4%) (chi2 p = 0.591)
tabulate crowded_out_anticb treat if inlist(treat, 2, 4), col chi2

* of those tribal in Phase 2, how many are still tribal in Phase 3:
* 5 in Fine-antiTB and 3 in the Control
tabulate crowded_out_anticb3 treat if inlist(treat, 2, 4)

* --- Crowding-in of non-tribal preferences among tribal subjects ------------

* tribal subjects who move to reverse discrimination (TB < 0) in Phase 2:
* 5/39 (12.8%) vs 0 (chi2 p = 0.036)
tabulate crowded_in_anticb treat if inlist(treat, 2, 4), col chi2

* tribal subjects who become non-tribal in Phase 2 (22 in Fine-antiTB, 3 in
* the Control), and how many stay non-tribal in Phase 3 (15 in Fine-antiTB,
* i.e. 38% of the 39 initially tribal)
tabulate crowded_in_anticb2 treat if inlist(treat, 2, 4)

* Figure F3 (ESM Appendix F) is produced in the ESM part below


 // ╭──────────────────────────────────────────────────────────────╮
 // │ 5. Conclusion                                                │
 // ╰──────────────────────────────────────────────────────────────╯

frame change main

* the number of tribal subjects goes up from Phase 1 to Phase 2 in
* Fine-proTB (crowding-in predominates). Rows: type in Phase 1; columns:
* type in Phase 2, by arm
table (outgroup_fav1) (treat outgroup_fav2) if inlist(treat, 2, 3), ///
    totals(treat#outgroup_fav2 treat#outgroup_fav1 treat)


 //****************************************************************************//
 //                     ELECTRONIC SUPPLEMENTARY MATERIAL                      //
 //****************************************************************************//


 // ╭──────────────────────────────────────────────────────────────╮
 // │ Appendix B. Analysis of the ratio of dictator allocations    │
 // ╰──────────────────────────────────────────────────────────────╯

frame change main

* observations lost (other1 or other2 == 0): 6 Control, 7 Fine-proTB,
* 5 Fine-antiTB
tabulate treat if treat > 1 & missing(r_ch_cb1)

* tribal subjects: mean own/other ratio by Phase (Fine-proTB 2.10 -> 1.92,
* Control 1.72 -> 2.15) and change in Fine-proTB vs Control (p = 0.0399)
table (treat) (var) if treat > 1 & ingroup_fav1, ///
    statistic(mean r_cb1 r_cb2 r_cb3) nformat(%6.2f mean)
ranksum r_ch_cb1 if inlist(treat, 2, 3) & ingroup_fav1, by(treat) exact

* non-tribal subjects in Fine-proTB who become tribal in Phase 2: ratio
* 1.544, against a 10% increase (signrank p = 0.0005)
sum r_cb2 if own2 > other2 & outgroup_fav1 & treat == 3
signrank r_cb2 = 1.1 if own2 > other2 & outgroup_fav1 & treat == 3, exact

* Fine-antiTB: non-tribal subjects, change in ratio vs Control (p = 0.2875);
* tribal subjects who become non-tribal in Phase 2, ratio vs 1 (p = 0.0625)
ranksum r_ch_cb1 if inlist(treat, 2, 4) & outgroup_fav1, by(treat) exact
signrank r_cb2 = 1 if own2 <= other2 & ingroup_fav1 & treat == 4, exact


 // ╭──────────────────────────────────────────────────────────────╮
 // │ Appendix C. Demographic characteristics and balance tests    │
 // │ in the main experiment                                       │
 // ╰──────────────────────────────────────────────────────────────╯

frame change main

* --- Table C1 ---------------------------------------------------------------
* sample of the paper (treat > 1, N = 228)
tabstat age econom politi if treat > 1, stat(mean sd median min max N)
tabulate gender if treat > 1

* --- Figure C1 --------------------------------------------------------------
graph bar (count) if treat > 1, over(employ) blabel(bar) ///
    ytitle(Number of subjects)
graph export "$out/figC1_employment.png", replace width(1000)

graph bar (count) if treat > 1, over(educat) blabel(bar) ///
    ytitle(Number of subjects)
graph export "$out/figC1_education.png", replace width(1000)

graph hbar (count) if treat > 1, over(d_countr) ///
    blabel(bar, format(%5.0f)) ysize(10) graphregion(margin(large))
graph export "$out/figC1_countries.png", replace height(8000) width(6000)

* text: number of countries and most frequent countries
* (30 countries)
qui tabulate d_countr if treat > 1
display as text "Countries: " as result r(r)
tabulate d_countr if treat > 1, sort

* --- Table C2: balance of covariates, Control vs each Fine treatment --------
* NOTE: in the xlsx, column (2) is Fine-proTB (N = 78) and column (3) is
* Fine-antiTB (N = 79). d_gender1 is Male, d_gender2 Female
iebaltab age d_gender* d_educat* d_employ* ret_final_scor experi ///
    dd_countr* if treat > 1, grpvar(treat) control(2) ///
    stats(pair(p)) savexlsx("$out/tableC2_balance.xlsx") replace

* --- Text: Polish and UK subjects in Fine-antiTB ----------------------------
* mean change in TB by Phase 1 type: tribal -10 (Poland), -6.56 (UK);
* non-tribal 0.85 (UK) and 0 (Poland, 3 subjects)
table (d_countr) (outgroup_fav1) if treat == 4 & ///
    inlist(d_countr, "Poland":d_countr, "United Kingdom":d_countr), ///
    statistic(mean ch_cb1) statistic(freq)
* all Fine-antiTB subjects: -8.97 (tribal), 0.28 (non-tribal)
table (outgroup_fav1) if treat == 4, statistic(mean ch_cb1)

* Fine-antiTB vs Control without Polish and UK subjects
table (treat) (outgroup_fav1) if inlist(treat, 2, 4) & ///
    !inlist(d_countr, "Poland":d_countr, "United Kingdom":d_countr), ///
    statistic(mean ch_cb1) statistic(freq)


 // ╭──────────────────────────────────────────────────────────────╮
 // │ Appendix D. Power calculations                               │
 // ╰──────────────────────────────────────────────────────────────╯

* Figure D1 is not produced by this file


 // ╭──────────────────────────────────────────────────────────────╮
 // │ Appendix E. The additional experiment                        │
 // ╰──────────────────────────────────────────────────────────────╯

frame change add

* --- E.3 Procedures ---------------------------------------------------------
* 244 subjects: 82 Control, 80 Prime-proTB, 82 Fine-proTB-phase1
tabulate treat

* --- E.4 Table E1 -----------------------------------------------------------
tabstat age econom politi, stat(mean sd median min max N)
tabulate gender

* --- E.4 Figure E1 ----------------------------------------------------------
graph bar (count), over(employ) blabel(bar) ytitle(Number of subjects)
graph export "$out/figE1_employment.png", replace width(1000)

graph bar (count), over(educat) blabel(bar) ytitle(Number of subjects)
graph export "$out/figE1_education.png", replace width(1000)

graph hbar (count), over(d_countr) blabel(bar, format(%5.0f)) ysize(10) ///
    graphregion(margin(large))
graph export "$out/figE1_countries.png", replace height(8000) width(6000)

* text: 69% employed, 14% students, three quarters with a university
* degree; 39 countries, the most frequent ones
tabulate employ
tabulate educat
qui tabulate d_countr
display as text "Countries: " as result r(r)
tabulate d_countr, sort

* --- E.4 Table E2: balance of covariates, Control vs each new treatment -----
iebaltab age d_gender* d_educat* d_employ* ret_final_scor experi ///
    dd_countr*, grpvar(treat) control(1) stats(pair(p)) ///
    savexlsx("$out/tableE2_balance.xlsx") replace

* --- E.4 Text: main tests without the unbalanced groups ---------------------
* one group at a time: subjects with high school education (57), then
* subjects from Canada, Egypt and Vietnam (32)
tabulate treat ex_educ
tabulate treat ex_ctry

* (a) without subjects with high school education
* tribal subjects left (16 of 21 in Prime-proTB)
tabulate treat ingroup_fav1 if !ex_educ
* Prime-proTB vs Control: tribal who reduce TB, 50.0% vs 33.3% (p = 0.306)
tabulate crowded_out_procb treat if inlist(treat, 1, 2) & !ex_educ, col chi2
* non-tribal with TB2 > 1: 38.0% vs 11.8% (p = 0.008)
tabulate crowded_in_procb treat if inlist(treat, 1, 2) & !ex_educ, col chi2
* Fine-proTB-phase1 vs Control, Phase 1: share of tribal subjects,
* 57.6% vs 38.2% (p = 0.034), and mean TB (p = 0.470)
tabstat ingroup_fav1 cb1 if inlist(treat, 1, 3) & !ex_educ, by(treat) ///
    stat(mean N) nototal
ranksum ingroup_fav1 if inlist(treat, 1, 3) & !ex_educ, by(treat)
ranksum cb1 if inlist(treat, 1, 3) & !ex_educ, by(treat)

* (b) without subjects from Canada, Egypt and Vietnam
* tribal subjects left (16 of 21 in Prime-proTB)
tabulate treat ingroup_fav1 if !ex_ctry
* Prime-proTB vs Control: tribal who reduce TB, 43.8% vs 26.9% (p = 0.261)
tabulate crowded_out_procb treat if inlist(treat, 1, 2) & !ex_ctry, col chi2
* non-tribal with TB2 > 1: 32.7% vs 19.0% (p = 0.132)
tabulate crowded_in_procb treat if inlist(treat, 1, 2) & !ex_ctry, col chi2
* Fine-proTB-phase1 vs Control, Phase 1: share of tribal subjects,
* 61.6% vs 38.2% (p = 0.006), and mean TB (p = 0.293)
tabstat ingroup_fav1 cb1 if inlist(treat, 1, 3) & !ex_ctry, by(treat) ///
    stat(mean N) nototal
ranksum ingroup_fav1 if inlist(treat, 1, 3) & !ex_ctry, by(treat)
ranksum cb1 if inlist(treat, 1, 3) & !ex_ctry, by(treat)


 // ╭──────────────────────────────────────────────────────────────╮
 // │ Appendix F. Additional figures                               │
 // ╰──────────────────────────────────────────────────────────────╯
 // Same layout as Figures 3, 5 and 7, with TB in Phase 3 on the y axis.
 // No arm has an incentive in Phase 3, so nothing is shaded.

* --- Figure F1: main experiment, Control vs Fine-proTB ----------------------
* axes start at -60: two Control subjects have TB = -50 in Phase 3
frame change main

tbscatter, ctrl(2) trt(3) region(none) phase(3) legpos(11) lo(-60) ///
    file("$out/figF1_scatter_tb13_fineprotb.png")

* notes: mean TB (SD), Phase 1 -> Phase 3
* tribal: Control 22.28 (18.01) -> 17.97 (31.13);
*         Fine-proTB 21.46 (17.48) -> 17.29 (20.27)
tabstat cb1 cb3 if inlist(treat, 2, 3) & ingroup_fav1, by(treat) ///
    stat(mean sd N) nototal
* non-tribal: Control -2.05 (6.56) -> 2.82 (13.37);
*             Fine-proTB -2.78 (6.85) -> 5.19 (17.74)
tabstat cb1 cb3 if inlist(treat, 2, 3) & outgroup_fav1, by(treat) ///
    stat(mean sd N) nototal

* --- Figure F2: additional experiment, Control vs Prime-proTB ---------------
frame change add

tbscatter, ctrl(1) trt(2) region(none) phase(3) legpos(11) ///
    file("$out/figF2_scatter_tb13_primeprotb.png")

* notes: mean TB (SD), Phase 1 -> Phase 3
* tribal: Control 19.64 (10.97) -> 17.11 (19.62);
*         Prime-proTB 21.90 (15.04) -> 15.76 (7.32)
tabstat cb1 cb3 if inlist(treat, 1, 2) & ingroup_fav1, by(treat) ///
    stat(mean sd N) nototal
* non-tribal: Control -0.83 (4.32) -> 1.57 (8.46);
*             Prime-proTB -2.12 (6.77) -> 6.64 (13.46)
tabstat cb1 cb3 if inlist(treat, 1, 2) & outgroup_fav1, by(treat) ///
    stat(mean sd N) nototal

* --- Figure F3: main experiment, Control vs Fine-antiTB ---------------------
* axes start at -60: one Fine-antiTB subject has TB = -50 in Phase 3
frame change main

tbscatter, ctrl(2) trt(4) region(none) phase(3) legpos(11) lo(-60) ///
    file("$out/figF3_scatter_tb13_fineantitb.png")

* notes: mean TB (SD), Phase 1 -> Phase 3
* tribal: Control 22.28 (18.01) -> 17.97 (31.13);
*         Fine-antiTB 16.03 (8.13) -> 6.54 (17.06)
tabstat cb1 cb3 if inlist(treat, 2, 4) & ingroup_fav1, by(treat) ///
    stat(mean sd N) nototal
* non-tribal: Control -2.05 (6.56) -> 2.82 (13.37);
*             Fine-antiTB -1.00 (4.41) -> 3.88 (18.20)
tabstat cb1 cb3 if inlist(treat, 2, 4) & outgroup_fav1, by(treat) ///
    stat(mean sd N) nototal

