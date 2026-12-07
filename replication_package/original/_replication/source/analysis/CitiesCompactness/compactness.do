clear all
set more off
adopath + source/lib/ado

program main
    use "drive/fiscal_capacity/output/derived_large/data_main/cities", clear
    output_panels, out_folder("output/analysis/CitiesCompactness/all")
    output_eventstudy, out_folder("output/analysis/CitiesCompactness/all") plottype("long")

    local controls nbr_centr_fgn_sh att_dec_sh nbr_constr_mil_fgn_dec_sh
    output_panels, out_folder("output/analysis/CitiesCompactness/all_contr") ///
      controls(`controls')
    output_eventstudy, out_folder("output/analysis/CitiesCompactness/all_contr") ///
      controls(`controls')

    keep if ever_centr
    output_panels, out_folder("output/analysis/CitiesCompactness/intensive") ///
      margin(keep if ever_centr)
    output_eventstudy, out_folder("output/analysis/CitiesCompactness/intensive") ///
      margin(keep if ever_centr)

    local controls    nbr_centr_fgn_sh att_dec_sh nbr_constr_mil_fgn_dec_sh
    local vars        has_council estates
    output_panels, out_folder("output/analysis/CitiesCompactness/intensive_contr") ///
      controls(`controls') margin(keep if ever_centr) vars(`vars')
    output_eventstudy, out_folder("output/analysis/CitiesCompactness/intensive_contr") ///
      controls(`controls') margin(keep if ever_centr)

end

program output_panels
    syntax, out_folder(str) [margin(str) vars(str) controls(str)]
    
    estimates clear

    if !missing(`"`controls'"') {
      local estadd_controls  estadd local Controls "\checkmark"
      local esttab_controls "Controls"
    }

    preserve 
        use "drive/fiscal_capacity/output/derived_large/data_main/territories.dta", clear
        `margin'

        eststo: reghdfe nbr_length_own_sh centr ///
          `vars' `controls', ///
          a(TERR_ID year) cl(TERR_ID) keepsingletons nosample
        `estadd_controls'
        estadd local terrfe   "\checkmark"
        estadd local yearfe   "\checkmark"

        eststo: reghdfe nbr_length_own_sh centr centrXdecade ///
          `vars' `controls', ///
          a(TERR_ID year) cl(TERR_ID) keepsingletons nosample
        `estadd_controls'
        estadd local terrfe   "\checkmark"
        estadd local yearfe   "\checkmark"
    restore

    eststo: reghdfe nbr_length_own_sh centr ///
      `vars' `controls', ///
      a(city_id TERR_ID year) cl(TERR_ID) keepsingletons nosample
    `estadd_controls'
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe nbr_length_own_sh centr centrXdecade ///
      `vars' `controls', ///
      a(city_id TERR_ID year) cl(TERR_ID) keepsingletons nosample
    `estadd_controls'
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    esttab using "`out_folder'/compactness.tex", replace booktabs ///
            se star(* 0.1 ** 0.05 *** 0.01) label gaps ///
            drop(_cons `controls') ///
            noobs nonotes ///
            nomtitles ///
            prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
            \begin{tabular}{l*{@span}{c}} \toprule ///
            & \multicolumn{@M}{c}{Domestic Border} \\) ///
            mgroups("Territories" "Cities", pattern(1 0 1 0) ///
            prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span}))  ///
            scalars("N Observations" "r2 \$R^2\$"  `esttab_controls' "cityfe City FEs" "terrfe Territory FEs" "yearfe Year FEs") ///
            sfmt(%9.0fc %9.2fc a a a a)
end

program output_eventstudy
    syntax, out_folder(str) [controls(str) margin(str) plottype(str)]

    if "`plottype'" == "long" {
        local leftwindow 9
    } 
    else {
        local leftwindow 4
    }
    local rightwindow 10
    
    local outcome nbr_length_own_sh
    local absorb  city_id TERR_ID year

    eventstudy, outcome(`outcome') controls(`controls') absorb(`absorb')  ///
      leftwindow(`leftwindow') rightwindow(`rightwindow') cluster(TERR_ID)  ///
      outfile("`out_folder'/cities_`outcome'")

    preserve 
        use "drive/fiscal_capacity/output/derived_large/data_main/territories.dta", clear
        local absorb  TERR_ID year
        `margin'

        eventstudy, outcome(`outcome') controls(`controls') absorb(`absorb')  ///
          leftwindow(`leftwindow') rightwindow(`rightwindow') cluster(TERR_ID)  ///
          outfile("`out_folder'/territories_`outcome'")
    restore
end

main
