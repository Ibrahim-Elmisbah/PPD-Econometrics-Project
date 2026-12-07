clear all
set more off
adopath + source/lib/ado

program main
    use "drive/fiscal_capacity/output/derived_large/data_main/cities", clear
    output_panels, out_folder("output/analysis/CitiesSecondaryRule/all")
    output_eventstudy, out_folder("output/analysis/CitiesSecondaryRule/all")
end


program output_panels
    syntax, out_folder(str)

    estimates clear

    eststo: reghdfe stype_pldg centr, ///
      a(TERR_ID city_id year) cl(TERR_ID) nosample keepsingletons
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe stype_pldg centr centrXdecade, ///
      a(TERR_ID city_id year) cl(TERR_ID) nosample keepsingletons
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe stype_pldg centr centrXdecade nbr_length_fgn_any, ///
      a(TERR_ID city_id year) cl(TERR_ID) nosample keepsingletons
    estadd local cityfe   "\checkmark"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"

    esttab using "`out_folder'/pledge.tex", replace booktabs ///
            se star(* 0.1 ** 0.05 *** 0.01) label gaps ///
            noobs nonotes  ///
            drop(_cons) ///
            scalars("N Observations" "r2 \$R^2\$" "cityfe City FEs" "terrfe Territory FEs" "yearfe Year FEs") ///
            sfmt(%9.0fc %9.2fc a a a a) ///
            nomtitles ///
            mgroups("City Put in Pawn", prefix(\multicolumn{@span}{c}{) suffix(}) ///
            span erepeat(\cmidrule(lr){@span}))

end


program output_eventstudy
    syntax, out_folder(str)

    local outcome stype_pldg 
    local absorb  city_id TERR_ID year

    eventstudy, outcome(`outcome') absorb(`absorb')  ///
      leftwindow(9) rightwindow(10) cluster(TERR_ID)  ///
      outfile("`out_folder'/`outcome'")
end

main
