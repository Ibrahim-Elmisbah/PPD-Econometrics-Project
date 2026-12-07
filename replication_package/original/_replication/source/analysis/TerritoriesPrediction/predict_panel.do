clear all
set more off
adopath + source/lib/ado

program main
    use "drive/fiscal_capacity/output/derived_large/data_main/territories_decade.dta", clear

    local geographic rugged_mean distance_water agr_suit mining 
    local power srule hanse city_right
    local commercial market constr cities_dir_ln
    local pressure att nbr_constr_mil_fgn_any nbr_centr_fgn_any
    local external frac_contrXmonths_ln

    output_panels, out_file("output/analysis/TerritoriesPrediction/predictpanel") ///
      absorb(a(TERR_ID decade)) ///
      geographic(`geographic') power(`power') commercial(`commercial') pressure(`pressure') external(`external')

    output_appendix, out_file("output/analysis/TerritoriesPrediction/predictpanel_appendix.tex") ///
      geographic(`geographic') power(`power') commercial(`commercial') pressure(`pressure') external(`external')
  end



program output_panels
    syntax, out_file(str) absorb(str) [geographic(str) commercial(str) power(str) pressure(str) external(str)]

    xtset TERR_ID decade

    estimates clear

    eststo: reghdfe centr2 `geographic', ///
      cl(TERR_ID) `absorb' keepsingletons
    test `geographic'
    local pval: display %3.2f `r(p)'
    estadd local pgeographic "[`pval']"
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"
    
    eststo: reghdfe centr2 `power', ///
      cl(TERR_ID) `absorb' keepsingletons
    test `power'
    local pval: display %3.2f `r(p)'
    estadd local ppower "[`pval']"
    estadd local terrfe "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe centr2 `commercial', ///
      cl(TERR_ID) `absorb' keepsingletons
    test `commercial'
    local pval: display %3.2f `r(p)'
    estadd local pcommercial "[`pval']"
    estadd local terrfe "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe centr2 `pressure', ///
      cl(TERR_ID) `absorb' keepsingletons
    test `pressure'
    local pval: display %3.2f `r(p)'
    estadd local ppressure "[`pval']"
    estadd local terrfe "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe centr2 `external', ///
        cl(TERR_ID) `absorb' keepsingletons
    estadd local terrfe "\checkmark"
    estadd local yearfe   "\checkmark"

    eststo: reghdfe centr2 `geographic' `power' `commercial' `pressure' `external', ///
        cl(TERR_ID) `absorb' keepsingletons
    test `geographic'
    local pval: display %3.2f `r(p)'
    estadd local pgeographic "[`pval']"
    test `power'
    local pval: display %3.2f `r(p)'
    estadd local ppower "[`pval']"
    test `commercial'
    local pval: display %3.2f `r(p)'
    estadd local pcommercial "[`pval']"
    test `pressure'
    local pval: display %3.2f `r(p)'
    estadd local ppressure "[`pval']"

    estadd local terrfe "\checkmark"
    estadd local yearfe   "\checkmark"

    esttab using "`out_file'pval.tex", replace booktabs fragment ///
      label nomtitles nonumbers noobs nonote nogaps noline ///
      se star(* 0.1 ** 0.05 *** 0.01)  drop(_cons `geographic' `commercial' `power' `pressure' `external')  ///
        scalars("pgeographic Geographic (p-value)" "ppower Internal Power (p-value)" "pcommercial Commercial (p-value)" "ppressure External Pressure (p-value)")   ///
        sfmt(a a a a)

    esttab using "`out_file'coef.tex", replace booktabs fragment ///
      label nomtitles nonumbers noobs nonote nogaps noline ///
      se star(* 0.1 ** 0.05 *** 0.01)  drop(_cons `geographic' `commercial' `power' `pressure')

    esttab using "`out_file'.tex", replace booktabs  ///
      cells(none) nonote noobs  ///
      nomtitles ///
      prehead({\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi} ///
      \begin{tabular}{l*{@span}{c}} \toprule ///
      &  \\) ///
      mgroups("Fiscal Centralization", prefix(\multicolumn{@span}{c}{) suffix(})  ///
      span erepeat(\cmidrule(lr){@span})) ///
      prefoot(  ///
      \input{"../../../`out_file'pval.tex"}  ///
      \input{"../../../`out_file'coef.tex"}  ///
      \midrule )  ///
      scalars("N Observations" "r2 \$R^2\$" "terrfe Territory FEs" "yearfe Decade FEs") ///
      sfmt(%9.0fc %9.2fc a a)
end


program output_appendix
    syntax, out_file(str) ///
      [geographic(str) commercial(str) power(str) pressure(str) external(str)]

    estimates clear

    local absorb a(TERR_ID decade)
    eststo: reghdfe centr2 `geographic' `power' `commercial' `pressure' `external', ///
      cl(TERR_ID) `absorb' keepsingletons
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"
    estadd local model "OLS"
    estadd local data "all"


    foreach var of any `geographic' `commercial' `power' `pressure' `external' {
          if !inlist("`var'", "frac_contrXmonths_ln", "cities_dir_ln") {
              replace `var' = `var'_ln
          }
    }

    local absorb a(TERR_ID decade)
    eststo: reghdfe centr2 `geographic' `power' `commercial' `pressure' `external', ///
      cl(TERR_ID) `absorb' keepsingletons
    estadd local terrfe   "\checkmark"
    estadd local yearfe   "\checkmark"
    estadd local model "OLS"
    estadd local data "all (ln sums)"

    foreach vector of any geographic power commercial pressure external {
        foreach var of any ``vector'' {
            local `vector'_1500 ``vector'_1500' `var'_1500
        }
    }

    foreach var of any `geographic' `commercial' `power' `pressure' `external' {
          replace `var' = `var'_fd
    }

    local absorb a(decade)
    eststo: reghdfe centr2 `geographic' `geographic_1500' `power' `power_1500' ///
      `commercial' `commercial_1500' `pressure' `pressure_1500' `external' `external_1500', ///
      cl(TERR_ID) `absorb' keepsingletons
    estadd local baseline "\checkmark"
    estadd local yearfe   "\checkmark"
    estadd local model "OLS"
    estadd local data "all (fd)"

    preserve
    stset decade, failure(centr2) id(TERR_ID)
    eststo: stcox `geographic' `geographic_1500' `power' `power_1500' ///
      `commercial' `commercial_1500' `pressure' `pressure_1500' `external' `external_1500'  if !missing(centr2), ///
      cl(TERR_ID) nohr
    estadd local model    "Cox"
    *estadd local baseline "\checkmark"
    estadd local data "all (fd)"
    restore

    local absorb a(decade)
    eststo: reghdfe centr2 `geographic' `geographic_1500' `power' `power_1500' ///
      `commercial' `commercial_1500' `pressure' `pressure_1500' `external' `external_1500' if exist_1500, ///
      cl(TERR_ID) `absorb' keepsingletons
    estadd local baseline "\checkmark"
    estadd local yearfe   "\checkmark"
    estadd local model "OLS"
    estadd local data "1500 (fd)"

    preserve
    stset decade, failure(centr2) id(TERR_ID)
    eststo: stcox `geographic' `geographic_1500' `power' `power_1500' ///
      `commercial' `commercial_1500' `pressure' `pressure_1500' `external' `external_1500' if exist_1500 & !missing(centr2), ///
      cl(TERR_ID) nohr
    estadd local model    "Cox"
    estadd local baseline "\checkmark"
    estadd local data "1500 (fd)"
    restore

    esttab using "`out_file'", replace booktabs ///
            se star(* 0.1 ** 0.05 *** 0.01) label gaps  ///
            noobs nonotes  ///
            drop( _cons *_1500) ///
            scalars("N Observations" "model Model" "data Territories" "r2 \$R^2\$" "baseline Baseline Controls" "terrfe Territory FEs" "yearfe Decade FEs") ///
            sfmt(%9.0fc a %9.2fc a a a) ///
            nomtitles ///
            mgroups("Fiscal Centralization", prefix(\multicolumn{@span}{c}{) suffix(})  ///
            span erepeat(\cmidrule(lr){@span}))
end


main
