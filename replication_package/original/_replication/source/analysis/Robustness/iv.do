clear all
set more off
adopath + source/lib/ado


program main
    use "drive/fiscal_capacity/output/derived_large/data_main/territories", clear

    output_iv_panel, out_file("output/analysis/Robustness/iv/ivpanel") ///
      instr("frac_contrXmonths_ln_max")

    reghdfe centr frac_contrXmonths_ln_sum, a(terr_id year) cl(terr_id) keepsingletons
    output_iv_panel, out_file("output/analysis/Robustness/iv/ivpanelsum") ///
      instr("frac_contrXmonths_ln_sum")
end

program output_iv_panel
    syntax, out_file(str) instr(str)

    estimates clear

    local outcomes fvanish_noext cities_dir_ln nbr_length_own_sh

    foreach outcome of local outcomes {
        local i = `i' + 1

        eststo ols`i': reghdfe `outcome' centr, ///
          cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
        estadd local terrfe   "\checkmark"
        estadd local yearfe   "\checkmark"

        eststo iv`i': ivreghdfe `outcome' (centr = `instr'), ///
          cl(TERR_ID) a(TERR_ID year)
        estadd local terrfe   "\checkmark"
        estadd local yearfe   "\checkmark" 

        local i = `i' + 1

    }

    esttab ols* using "`out_file'ols.tex", replace booktabs fragment ///
      label nomtitles nonumbers noobs nonote nogaps noline ///
      se star(* 0.1 ** 0.05 *** 0.01)  drop(_cons) 

    esttab iv* using "`out_file'iv.tex", replace booktabs fragment ///
      label nomtitles nonumbers noobs nonote nogaps noline ///
      se star(* 0.1 ** 0.05 *** 0.01)

    esttab ols* using "`out_file'.tex", replace booktabs  ///
      cells(none) nonote noobs  ///
      nomtitles ///
      prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
      \begin{tabular}{l*{@span}{c}} \toprule ///
      &  \\) ///
      mgroups("Vanishing" "Size" "Compactness", pattern(1 1 1) ///
      prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span}))  ///      
      prefoot(  ///
      \multicolumn{@span}{l}{\emph{Panel A: Fiscal Centralization (OLS)}} \\  ///
      \input{"../../../`out_file'ols.tex"}  ///
      \midrule \multicolumn{@span}{l}{\emph{Panel B: Fiscal Centralization (IV)}} \\  ///
      \input{"../../../`out_file'iv.tex"}  ///
      \midrule )  ///
      scalars("N Observations" "terrfe Territory FEs" "yearfe Year FEs") ///
      sfmt(%9.0fc %9.2fc a a a)
end

main
