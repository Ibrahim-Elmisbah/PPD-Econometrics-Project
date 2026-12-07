clear all
set more off
adopath + source/lib/ado


program main
    create_terrs_mil
    create_terrs_pawn
    output_exog_table
    output_data_table
end


program output_exog_table
    use "drive/fiscal_capacity/output/derived_large/data_main/territories.dta", clear

    local out_file "output/analysis/Mediation/exog"

    preserve
        constr_exog
    restore

    output_fragment, out_file("`out_file'") i("1")

    preserve
        marriages_exog
    restore

    output_fragment, out_file("`out_file'") i("2")

    esttab using "`out_file'.tex", replace booktabs  ///
      cells(none) nonote noobs  ///
      nomtitles ///
      prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
      \begin{tabular}{l*{@span}{c}} \toprule ///
      &  \\) ///
      mgroups("Vanishing" "Size" "Compactness", pattern(1 0 1 0 1 0) ///
      prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span}))  ///      
      prefoot(  ///
      \multicolumn{@span}{l}{\emph{Panel A: Chamber Controls Construction}} \\  ///
      \input{"../../../`out_file'1.tex"}  ///
      \midrule \multicolumn{@span}{l}{\emph{Panel B: Ruler Has Daughter}} \\  ///
      \input{"../../../`out_file'2.tex"}  ///
      \midrule)  ///
      scalars("N Observations" "terrfe Territory FEs" "yearfe Year FEs") ///
      sfmt(%9.0fc a a a)
end


program output_data_table
    use "drive/fiscal_capacity/output/derived_large/data_main/territories.dta", clear

    local out_file "output/analysis/Mediation/data"

    preserve
        pawn_data, cut_time(10) cut_pldg(3) pldg_var(frac_pldg) // best: 5-2-frac_pldg 2 0 stype_pldg
    restore

    output_fragment, out_file("`out_file'") i("1")

    preserve
        constr_data, cut_time(10) cut_build(3) // best: 3-1, 5-2; generally very robust. 
    restore

    output_fragment, out_file("`out_file'") i("2")

    preserve
        marriages_data, cut_time(10) cut_rule(50) cut_var(rulers_lo3_gain_ln)  // best: 5 - 75- cities_lo3
    restore

    output_fragment, out_file("`out_file'") i("3")


    esttab using "`out_file'.tex", replace booktabs  ///
      cells(none) nonote noobs  ///
      nomtitles ///
      prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
      \begin{tabular}{l*{@span}{c}} \toprule ///
      &  \\) ///
      mgroups("Vanishing" "Size" "Compactness", pattern(1 0 1 0 1 0) ///
      prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span}))  ///      
      prefoot(  ///
      \multicolumn{@span}{l}{\emph{Panel A: Reduction of Pawns}} \\  ///
      \input{"../../../`out_file'1.tex"}  ///
      \midrule \multicolumn{@span}{l}{\emph{Panel B: Construction of Military Buildings}} \\  ///
      \input{"../../../`out_file'2.tex"}  ///
      \midrule \multicolumn{@span}{l}{\emph{Panel C: Successful Marriage Politics}} \\  ///
      \input{"../../../`out_file'3.tex"}  ///
      \midrule )  ///
      scalars("N Observations" "terrfe Territory FEs" "yearfe Year FEs") ///
      sfmt(%9.0fc a a a)
end


program output_fragment
    syntax, out_file(str) i(str)

    cap drop adds_mechanism centrXmech centrXdecadeXmech
    merge m:1 terr_id using "temp/mechanism", keepus(adds_mechanism) assert(1 3) keep(1 3) nogen
    replace adds_mechanism = 0 if missing(adds_mechanism)

    gen centrXmech = centr * adds_mechanism
    gen centrXdecadeXmech = centrXdecade * adds_mechanism

    lab var centrXmech "Treated $\times$ Mechanism"
    lab var centrXdecadeXmech "Treated $\times$ Decade $\times$ Mechanism"

    estimates clear

    local outcomes fvanish_noext cities_dir_ln nbr_length_own_sh
    foreach outcome of local outcomes {
        eststo: reghdfe `outcome' centr, ///
                  cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
        estadd local terrfe   "\checkmark"
        estadd local yearfe   "\checkmark"

        eststo: reghdfe `outcome' centr centrXmech, ///
          cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
        estadd local terrfe   "\checkmark"
        estadd local yearfe   "\checkmark"
    }

    esttab using "`out_file'`i'.tex", replace booktabs fragment ///
      label nomtitles nonumbers noobs nonote nogaps noline ///
      se star(* 0.1 ** 0.05 *** 0.01)  drop(_cons)
end


program constr_exog
    use "temp/terrs_mil", clear
    gen adds_mechanism = inlist(terr_id, "A060", "H266", "H262", "H273", "B400", "L0071", "C0031", "W480") // "W289" "A162", "W487" "M027",

    duplicates drop terr_id, force
    drop if adds_mechanism == 0

    qui su adds_mechanism if adds_mechanism == 1, d
    local sample_size = `r(N)'
    di "Construction Sample N: `sample_size'"

    save "output/analysis/Mediation/mechanism_constr.dta", replace
    save "temp/mechanism", replace
end


program marriages_exog
    import delimited "drive/fiscal_capacity/source/raw/data_raw/marriages_successors_daughters", clear
    rename female_child_successor adds_mechanism
    qui su adds_mechanism if adds_mechanism == 1, d
    local sample_size = `r(N)'
    di "Marriage Sample N: `sample_size'"

    save "output/analysis/Mediation/mechanism_marr.dta", replace
    save "temp/mechanism.dta", replace
end


program pawn_data
	syntax, cut_time(int) cut_pldg(int) pldg_var(str)

    use "temp/terrs_pldg", clear

    keep if centrXdecade < `cut_time' & centrXdecade > 0
	gen frac_pldg = stype_pldg/cities
	bysort terr_id (centrXdecade): gen reduces_pldg = `pldg_var'[_n-1] > `pldg_var' & _n > 1

    collapse (sum) reduces_pldg, by(terr_id)

    drop if reduces_pldg <= `cut_pldg'

    gen adds_mechanism = 1
    keep terr_id adds_mechanism

    qui su adds_mechanism if adds_mechanism == 1, d
    local sample_size = `r(N)'
    di "Pawn Sample (Data) N: `sample_size'"

    save "temp/mechanism.dta", replace
end


program constr_data
    syntax, cut_time(int) cut_build(int)

    use "temp/terrs_mil", clear

    keep if constr_mil > 0 & centrXdecade < `cut_time' & centrXdecade > 0

    collapse (sum) constr_mil, by(terr_id)

    drop if constr_mil <= `cut_build'

    gen adds_mechanism = 1
    keep terr_id adds_mechanism

    qui su adds_mechanism if adds_mechanism == 1, d
    local sample_size = `r(N)'
    di "Construction Sample (Data) N: `sample_size'"

    save "temp/mechanism.dta", replace
end


program marriages_data
	syntax, cut_time(int) cut_rule(int) cut_var(str)

	use "drive/fiscal_capacity/output/derived_large/data_main/marriages.dta", clear

	keep if centrXdecade < `cut_time' & centrXdecade > 0

	collapse (sum) close_gain_ln close_c_gain_ln rulers_lo3_gain_ln cities_lo3_gain_ln, by(terr_id)

	su `cut_var', d
	gen adds_mechanism = `cut_var' >= `r(p`cut_rule')'
    keep terr_id adds_mechanism

    qui su adds_mechanism if adds_mechanism == 1, d
    local sample_size = `r(N)'
    di "Marriage Sample (Data) N: `sample_size'"


	save "temp/mechanism", replace
end


program create_terrs_mil
    use "drive/fiscal_capacity/output/derived_large/data_main/cities", clear
    collapse (sum) constr_mil sconstr_mil, by(terr_id centrXdecade)

    save "temp/terrs_mil", replace
end


program create_terrs_pawn
    use "drive/fiscal_capacity/output/derived_large/data_main/cities", clear
    gen cities = 1
    collapse (sum) stype_pldg cities, by(terr_id centrXdecade)

    save "temp/terrs_pldg", replace
end


main
