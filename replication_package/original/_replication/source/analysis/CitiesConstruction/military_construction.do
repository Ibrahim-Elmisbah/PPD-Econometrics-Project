clear all
set more off
adopath + source/lib/ado

program main 
    use "drive/fiscal_capacity/output/derived_large/data_main/cities", clear

    output_panels, out_folder("output/analysis/CitiesConstruction/all")
    output_eventstudy, out_folder("output/analysis/CitiesConstruction/all")
end

program output_panels
    syntax, out_folder(str)

    estimates clear

    eststo: reghdfe constr_mil centr, ///
      a(city_id TERR_ID year) cluster(TERR_ID) keepsingletons nosample
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"
    
    eststo: reghdfe constr_mil centr centrXdecade, ///
      a(city_id TERR_ID year) cluster(TERR_ID) keepsingletons nosample
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe constr_mil centr centrXdecade ///
      att_dec_any, ///
      a(city_id TERR_ID year) cl(TERR_ID) keepsingletons nosample
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe constr_mil centr centrXdecade ///
      att_dec_any nbr_constr_mil_fgn_dec_any nbr_cities_fgn, ///
      a(city_id TERR_ID year) cluster(TERR_ID) keepsingletons nosample
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe constr_mil centr centrXdecade ///
      att_dec_any nbr_length_fgn_any, ///
      a(city_id TERR_ID year) cl(TERR_ID) keepsingletons nosample
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    esttab using "`out_folder'/military_construction.tex", replace booktabs ///
            se star(* 0.1 ** 0.05 *** 0.01) label gaps ///
            noobs nonotes  ///
            drop(_cons) ///
            scalars("N Observations" "r2 \$R^2\$" "cityfe City FEs" "terrfe Territory FEs" "yearfe Year FEs") ///
            sfmt(%9.0fc %9.2fc a a a a) ///
            nomtitles ///
            mgroups("Military Construction", prefix(\multicolumn{@span}{c}{) suffix(}) ///
            span erepeat(\cmidrule(lr){@span}))
end

program output_eventstudy
    syntax, out_folder(str)

    local outcomes        constr_mil
    local absorb          city_id TERR_ID year

    foreach outcome of local outcomes {
        eventstudy, outcome(`outcome') absorb(`absorb')  ///
          leftwindow(9) rightwindow(10) cluster(TERR_ID)  ///
          outfile("`out_folder'/`outcome'")
    }
end

main
