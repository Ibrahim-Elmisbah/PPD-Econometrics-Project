clear all
set more off
adopath + source/lib/ado

program main
    create_decade_level

    local out_path "output/analysis/Robustness/hte"
    ch_tables, breps(200) out_path(`out_path')
    weight_analysis
end


program create_decade_level
    use "drive/fiscal_capacity/output/derived_large/data_main/territories.dta", clear
    gen decade = floor(year/10)
    replace fvanish_noext = fvanish_noext/10 
    collapse (max) cities_dir_ln nbr_length_own_sh fvanish_noext centr years_since_centr, by(terr_id TERR_ID decade)

    lab var centr "Treated"
    save "temp/territory_decade", replace

    use "drive/fiscal_capacity/output/derived_large/data_main/cities", clear
    collapse (max) constr_mil stype_pldg nbr_length_own_sh centr years_since_centr, by(city_id decade TERR_ID terr_id)
    egen terrXcity = group(TERR_ID city_id)
    lab var centr "Treated"
    save "temp/city_decade", replace
end


program ch_tables
    syntax, breps(int) out_path(str)

    local dynamic 20 // the wider the window the more closely mirroring DiD
    local placebo 0

    estimates clear
    local col = 0 // count table columns

    use "temp/territory_decade", clear  
    local absorb "TERR_ID"
    local outcomes fvanish_noext cities_dir_ln nbr_length_own_sh
    foreach outcome of local outcomes {
        local col = `col' + 1
        estimate_coefficients, outcome(`outcome') absorb(`absorb') dynamic(`dynamic') placebo(`placebo') breps(`breps') col(`col')
    }

    use "temp/city_decade", clear  
    local absorb "terrXcity"
    local outcomes nbr_length_own_sh
    foreach outcome of local outcomes {
        local col = `col' + 1
        estimate_coefficients, outcome(`outcome') absorb(`absorb') dynamic(`dynamic') placebo(`placebo') breps(`breps') col(`col')
    }

    local out_path "output/analysis/Robustness/hte"

    esttab a* using "`out_path'/panela.tex", replace booktabs fragment ///
                    label drop(_cons `controls') ///
                    nomtitles nonumbers noobs nonote nogaps noline ///
                    se star(* 0.1 ** 0.05 *** 0.01)

    esttab b* using "`out_path'/panelb.tex", replace booktabs fragment ///
                    label drop(`controls') ///
                    nomtitles nonumbers noobs nonote nogaps noline ///
                    se star(* 0.1 ** 0.05 *** 0.01)

    esttab a* using "`out_path'/panels.tex", replace booktabs  ///
      cells(none) nonote noobs  ///
      nomtitles ///
      prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
      \begin{tabular}{l*{@span}{c}} \toprule) ///
      mgroups("Vanishing" "Size" "Compactness" "Comp. (Cities)", pattern(1 1 1 1) ///
      prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span}))  ///      
      prefoot(  ///
      \multicolumn{@span}{l}{\emph{Panel A: Two-Way Fixed Effects}} \\  ///
      \input{"../../../`out_path'/panela.tex"}  ///
      \midrule \multicolumn{@span}{l}{\emph{Panel B: De Chaisemartin and D'Haultfoeuille}} \\  ///
      \input{"../../../`out_path'/panelb.tex"}  ///
      \midrule )  ///
      scalars("N Observations") ///
      sfmt(%9.0fc %9.2fc a a a)  
end


program save_ch_estimates, eclass  // can only modify e in eclass program
    matrix b = e(effect_average)
    matrix V = e(se_effect_average)^2
    local N = e(N_effect_average)

    matrix rownames b = y1
    matrix colnames b = "Treated (Avg.)"
    matrix rownames V = "Treated (Avg.)"
    matrix colnames V = "Treated (Avg.)"
    ereturn post b V
    ereturn scalar N = `N'
end


program estimate_coefficients
    syntax, outcome(str) absorb(str) dynamic(str) placebo(str) breps(int) col(int) [controls(str)]

        eststo a`col': reghdfe `outcome' centr ///
          `controls', ///
          cl(TERR_ID) a(`absorb' decade) keepsingletons nosample

        did_multiplegt (old) `outcome' `absorb' decade centr, ///
          robust_dynamic dynamic(`dynamic') placebo(`placebo') ///
          covariances average_effect ///
          breps(`breps') cluster(TERR_ID) seed(912913)
        save_ch_estimates
        eststo b`col'
end


program weight_analysis
    // exported manually to output/analysis/Robustness/hte/negativeweights.csv
    use "temp/territory_decade", clear
    twowayfeweights cities_dir_ln     TERR_ID decade centr, type(feTR)    
    use "temp/city_decade", clear
    twowayfeweights nbr_length_own_sh terrXcity decade centr, type(feTR)
end


main
