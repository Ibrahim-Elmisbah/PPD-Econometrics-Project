clear all
set more off
adopath + source/lib/ado

program main
    use "drive/fiscal_capacity/output/derived_large/data_main/marriages.dta", clear
    output_panels, out_file("output/analysis/TerritoriesMarriages/intensive/marriages_children_close.tex") ///
      rulers_gain(close_gain_ln) cities_gain(close_c_gain_ln)
    output_panels, out_file("output/analysis/TerritoriesMarriages/intensive/marriages_children_lo.tex") ///
      rulers_gain(rulers_lo3_gain_ln) cities_gain(cities_lo3_gain_ln)
    output_eventstudy, out_folder("output/analysis/TerritoriesMarriages/intensive") ///
      outcomes(close_gain_ln close_c_gain_ln rulers_lo3_gain_ln cities_lo3_gain_ln)
end


program output_panels
    syntax, out_file(str) rulers_gain(str) cities_gain(str)

    estimates clear

    eststo: reghdfe `rulers_gain' centr, ///
      cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe `rulers_gain' centr centrXdecade, ///
      cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe `cities_gain' centr, ///
      cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe `cities_gain' centr centrXdecade, ///
      cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    esttab using "`out_file'", replace booktabs  ///
            se star(* 0.1 ** 0.05 *** 0.01) label gaps ///   
            drop( _cons) ///         
            noobs nonotes ///
            nomtitles ///
            prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
            \begin{tabular}{l*{@span}{c}} \toprule ///
            & \multicolumn{@M}{c}{Connectedness Gains} \\) ///
            mgroups("Rulers" "Land Holdings", pattern(1 0 1 0) ///
            prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span}))  ///
            scalars("N Observations" "r2 \$R^2\$" "terrfe Territory FEs" "yearfe Year FEs") ///
            sfmt(%9.0fc %9.2fc a a a)
end 


program output_eventstudy
    syntax, out_folder(str) outcomes(str)

    foreach outcome of local outcomes {
        eventstudy, outcome(`outcome') absorb(TERR_ID year) cluster(TERR_ID) ///
          leftwindow(9) rightwindow(10) ///
          outfile("`out_folder'/`outcome'")
    }

end

main
