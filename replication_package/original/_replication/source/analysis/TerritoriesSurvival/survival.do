clear all
set more off
adopath + source/lib/ado

program main
    use "drive/fiscal_capacity/output/derived_large/data_main/territories", clear

    output_panels, out_file("output/analysis/TerritoriesSurvival/all/vanishing.tex") absorb(a(year))
      
    output_panels, out_file("output/analysis/TerritoriesSurvival/all/vanishing_fe.tex") absorb(a(TERR_ID year)) ///
       estadd_terrfe(estadd local Territory_FEs "\checkmark")

    preserve
        keep if exist_1500
        output_panels, out_file("output/analysis/TerritoriesSurvival/all/vanishing_1500.tex") absorb(a(year)) ///
          
    restore

    output_eventstudy, out_folder("output/analysis/TerritoriesSurvival/all") plottype("long")

    local controls nbr_centr_fgn_sh att_dec_sh nbr_constr_mil_fgn_dec_sh
    output_panels, out_file("output/analysis/TerritoriesSurvival/all_contr/vanishing_fe.tex") absorb(a(TERR_ID year)) ///
      controls(`controls') estadd_terrfe(estadd local Territory_FEs "\checkmark")
    output_eventstudy, out_folder("output/analysis/TerritoriesSurvival/all_contr") ///
     controls(`controls')
end


program output_panels
    syntax, out_file(str) absorb(str) [controls(str) estadd_terrfe(str) esttab_terrfe(str)]

    estimates clear

    if !missing(`"`controls'"') {
      local estadd_controls  estadd local Controls "\checkmark"
      local esttab_controls "Controls"
    }

    if !missing(`"`estadd_terrfe'"') {
      local esttab_terrfe "Territory_FEs"
    }

    eststo: reghdfe fvanish_conf centr ///
      `controls', ///
      cl(TERR_ID) `absorb' keepsingletons
    sum fvanish_conf
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'
    `estadd_terrfe'
    estadd local yearfe   "\checkmark"

    eststo: reghdfe fvanish_conf centr centrXdecade ///
      `controls', ///
      cl(TERR_ID) `absorb' keepsingletons
    sum fvanish_conf
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'
    `estadd_terrfe'
    estadd local yearfe   "\checkmark"

    eststo: reghdfe fvanish_pur centr ///
      `controls', ///
      cl(TERR_ID) `absorb' keepsingletons
    sum fvanish_pur
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'
    `estadd_terrfe'
    estadd local yearfe   "\checkmark"
    
    eststo: reghdfe fvanish_pur centr centrXdecade ///
      `controls', ///
      cl(TERR_ID) `absorb' keepsingletons
    sum fvanish_pur
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'
    `estadd_terrfe'
    estadd local yearfe   "\checkmark"
    
    eststo: reghdfe fvanish_ext centr ///
      `controls', ///
      cl(TERR_ID) `absorb' keepsingletons
    sum fvanish_ext
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'
    `estadd_terrfe'
    estadd local yearfe   "\checkmark"

    eststo: reghdfe fvanish_ext centr centrXdecade ///
      `controls', ///
      cl(TERR_ID) `absorb' keepsingletons
    sum fvanish_ext
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'
    `estadd_terrfe'
    estadd local yearfe   "\checkmark"

    esttab using "`out_file'", replace booktabs ///
            se star(* 0.1 ** 0.05 *** 0.01) label gaps ///
            drop(_cons `controls') ///
            noobs nonotes ///
            nomtitles ///
            prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
            \begin{tabular}{l*{@span}{c}} \toprule ///
            & \multicolumn{@M}{c}{Vanishing} \\) ///
            mgroups("Conflict and Conquest" "Purchase" "Extinction", pattern(1 0 1 0 1 0) ///
            prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span}))  ///
            scalars("N Observations"  "r2 \$R^2\$" "depmean Mean dep. var"  `esttab_controls' `esttab_terrfe' "yearfe Year FEs") ///
            sfmt(%9.0fc %9.2fc %09.0f a a a) lz
end


program output_cox
    syntax, out_file(str) [controls(str)]

    estimates clear 

    if !missing(`"`controls'"') {
      local estadd_controls  estadd local Controls "\checkmark"
      local esttab_controls "Controls"
    }

    stset year, failure(fvanish_conf) id(TERR_ID)
    
    eststo: stcox centr ///
        `controls', ///
        cl(TERR_ID) nohr
    sum fvanish_conf
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'

    eststo: stcox centr centrXdecade ///
        `controls', ///
        cl(TERR_ID) nohr
    sum fvanish_conf
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'

    stset year, failure(fvanish_pur) id(TERR_ID)

    eststo: stcox centr  ///
        `controls', ///
        cl(TERR_ID) nohr
    sum fvanish_pur
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
     `estadd_controls'
  
   eststo: stcox centr  centrXdecade ///
        `controls', ///
        cl(TERR_ID) nohr
    sum fvanish_pur
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'

    stset year, failure(fvanish_ext) id(TERR_ID)

    eststo: stcox centr  ///
        `controls', ///
        cl(TERR_ID) nohr
    sum fvanish_ext
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'

    eststo: stcox centr centrXdecade ///
        `controls', ///
        cl(TERR_ID) nohr
    sum fvanish_ext
    local depmean = round(`r(mean)', 0.01)
    local depmean "0`depmean'"
    estadd local depmean `depmean'
    `estadd_controls'

    esttab using "`out_file'", replace booktabs ///
            se star(* 0.1 ** 0.05 *** 0.01) label gaps ///
            drop(`controls') ///
            noobs nonotes ///
            nomtitles ///
            prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
            \begin{tabular}{l*{@span}{c}} \toprule ///
            & \multicolumn{@M}{c}{Vanishing} \\) ///
            mgroups("Conflict and Conquest" "Purchase" "Extinction", pattern(1 0 1 0 1 0) ///
            prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span}))  ///
            scalars("N Observations" "depmean Mean dep. var" `esttab_controls') ///
            sfmt(%9.0fc a)
end 

program output_eventstudy
    syntax, out_folder(str) [controls(str) plottype(str)]

    if "`plottype'" == "long" {
        local leftwindow 9
    } 
    else {
        local leftwindow 4
    }
    local rightwindow 10

    local outcomes        fvanish_noext
    local absorb          TERR_ID year
	local plot_opts       ylabel(-0.3(.1)0.2)

    foreach outcome of local outcomes {
        eventstudy, outcome(`outcome') leftwindow(`leftwindow') rightwindow(`rightwindow') ///
          no_left_window("true") ///
          absorb(`absorb') cluster(TERR_ID) controls(`controls') ///
		  plot_opts(`plot_opts') ///
          outfile("`out_folder'/`outcome'")
    }

end

main 
