clear all
set more off
adopath + source/lib/ado

program main
    use "drive/fiscal_capacity/output/derived_large/data_main/territories.dta", clear

    output_panels, out_folder("output/analysis/TerritoriesSize/all")
    output_eventstudy, out_folder("output/analysis/TerritoriesSize/all") plottype("long")

    local controls nbr_centr_fgn_sh att_dec_sh nbr_constr_mil_fgn_dec_sh
    output_panels, out_folder("output/analysis/TerritoriesSize/all_contr") ///
      controls(`controls')
    output_eventstudy, out_folder("output/analysis/TerritoriesSize/all_contr") ///
      controls(`controls')

    keep if ever_centr

    output_panels, out_folder("output/analysis/TerritoriesSize/intensive")
    output_eventstudy, out_folder("output/analysis/TerritoriesSize/intensive")

    local controls nbr_centr_fgn_sh att_dec_sh nbr_constr_mil_fgn_dec_sh
    local vars     has_council estates
    output_panels, out_folder("output/analysis/TerritoriesSize/intensive_contr") ///
      controls(`controls') vars(`vars')
    output_eventstudy, out_folder("output/analysis/TerritoriesSize/intensive_contr") ///
      controls(`controls') vars(`vars')
end

program output_panels
    syntax, out_folder(str) [vars(str) controls(str)]
    
    local out_file "`out_folder'/size_all_noc.tex"

    if !missing(`"`controls'"') {
      local estadd_controls  estadd local Controls "\checkmark"
      local esttab_controls "Controls"
    }

    estimates clear

    eststo: reghdfe cities_dir_ln centr ///
      `vars' `controls', ///
      cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
    `estadd_controls'
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe cities_dir_ln centr centrXdecade ///
      `vars' `controls', ///
      cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
    `estadd_controls'
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe cities_noc_ln centr ///
      `vars' `controls', ///
      cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
    `estadd_controls'
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe cities_noc_ln centr centrXdecade ///
      `vars' `controls', ///
      cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
    `estadd_controls'
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe cities_ln centr ///
      `vars' `controls', ///
      cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
    `estadd_controls'
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe cities_ln centr centrXdecade ///
      `vars' `controls', ///
      cl(TERR_ID) a(TERR_ID year) keepsingletons nosample
    `estadd_controls'
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    esttab using "`out_file'", replace booktabs  ///
            se star(* 0.1 ** 0.05 *** 0.01) label gaps ///
            drop( _cons `controls') ///
            noobs nonotes ///
            nomtitles ///
            prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
            \begin{tabular}{l*{@span}{c}} \toprule) ///
            mgroups("Single Ruler" "Uncontested" "All", pattern(1 0 1 0 1 0) ///
            prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span}))  ///
            scalars("N Observations" "r2 \$R^2\$" `esttab_controls' "terrfe Territory FEs" "yearfe Year FEs") ///
            sfmt(%9.0fc %9.2fc a a a)         
end 


program output_eventstudy
    syntax, out_folder(str) [controls(str) vars(str) plottype(str)]

    if "`plottype'" == "long" {
        local leftwindow 9
    } 
    else {
        local leftwindow 4
    }
    local rightwindow 10
    
    local outcome cities_dir_ln

    eventstudy, outcome(`outcome') absorb(TERR_ID year) controls(`controls' `vars') cluster(TERR_ID) ///
      leftwindow(`leftwindow') rightwindow(`rightwindow') ///
      outfile("`out_folder'/`outcome'")

end

main 
