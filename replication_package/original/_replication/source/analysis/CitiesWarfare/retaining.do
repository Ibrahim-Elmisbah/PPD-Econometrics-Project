clear all
set more off
adopath + source/lib/ado

program main 
    use "drive/fiscal_capacity/output/derived_large/data_main/cities", clear
    
    local controls nbr_centr_fgn_any nbr_constr_mil_fgn_dec_any sconstr_mil nbr_length_fgn_any
    output_panels, out_folder("output/analysis/CitiesWarfare/all") ///
      controls(`controls')
end


program output_panels
    syntax, out_folder(str) [controls(str)]

    estimates clear

    eststo:  reghdfe change lcentr lcentrXdecade att attXlcentr ///
      `controls', ///
      a(TERR_ID city_id year) cl(TERR_ID) keepsingletons nosample
    sum change
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    estadd local military "\checkmark"
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"
    
    eststo:  reghdfe change_viol lcentr lcentrXdecade att attXlcentr ///
      `controls', ///
      a(TERR_ID city_id year) cl(TERR_ID) keepsingletons nosample
    sum change_viol
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    estadd local military "\checkmark"
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo:  reghdfe change_pur lcentr lcentrXdecade att attXlcentr ///
      `controls', ///
      a(TERR_ID city_id year) cl(TERR_ID) keepsingletons nosample
    sum change_pur
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    estadd local military "\checkmark"
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo:  reghdfe change_ext lcentr lcentrXdecade att attXlcentr ///
      `controls', ///
      a(TERR_ID city_id year) cl(TERR_ID) keepsingletons nosample
    sum change_ext
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    estadd local military "\checkmark"
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    esttab using "`out_folder'/retaining.tex", replace booktabs ///
            se star(* 0.1 ** 0.05 *** 0.01) label gaps ///
            drop(_cons `controls') ///
            noobs nonotes ///
            nomtitles ///
            prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
            \begin{tabular}{l*{@span}{c}} \toprule ///
            & \multicolumn{@M}{c}{Change Ruler Due To} \\) ///
            mgroups("All" "Violence" "Purchase" "Extinction", pattern(1 1 1 1))  ///
            scalars("N Observations" "r2 \$R^2\$" "depmean Mean dep. var" "military Military Covariates" "cityfe City FEs" "terrfe Territory FEs" "yearfe Year FEs") ///
            sfmt(%9.0fc %9.2fc %9.2fc a a a a) lz
end

main
