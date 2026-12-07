clear all
set more off
set scheme s1mono

adopath + source/lib/ado

program main
    use "drive/fiscal_capacity/output/derived_large/data_main/territories.dta", clear
    keep if ever_centr
    levelsof terr_id, local(territories)

    use "drive/fiscal_capacity/output/derived_large/data_main/territories.dta", clear
    lab var centrXdecade "Treated X Decades Since"

    local variable  centrXdecade
    local others    centr
    local absorb    TERR_ID year

    local outcome   cities_dir_ln
    plot_coeffs, outcome(`outcome') variable(`variable') others(`others') absorb(`absorb') territories(`territories')
    plot_coeffs, outcome(`outcome') variable(`others') others(`variable') absorb(`absorb') territories(`territories')
    plot_event, outcome(`outcome') leftwindow(4) absorb(`absorb') territories(`territories')


    local outcome   nbr_length_own_sh
    plot_coeffs, outcome(`outcome') variable(`variable') others(`others') absorb(`absorb') territories(`territories') 
    plot_coeffs, outcome(`outcome') variable(`others') others(`variable') absorb(`absorb') territories(`territories') 
    plot_event, outcome(`outcome') leftwindow(4) absorb(`absorb') territories(`territories')

	local plot_opts       ylabel(-0.3(.1)0.2)

    local outcome  fvanish_noext
	
    plot_coeffs, outcome(`outcome') variable(`variable') others(`others') absorb(`absorb') territories(`territories') 
    plot_coeffs, outcome(`outcome') variable(`others') others(`variable') absorb(`absorb') territories(`territories') 
    plot_event, outcome(`outcome') leftwindow(4) absorb(`absorb') territories(`territories') plot_opts(`plot_opts') no_left_window("true")
end


program plot_coeffs
    syntax, outcome(str) variable(str) others(str) absorb(str) territories(str)

    preserve
        reghdfe `outcome' `variable' `others', ///
          cl(TERR_ID) a(`absorb') keepsingletons

        local beta_all = _b[`variable']
        local varlabel: variable label `variable'

        local i = 1
        foreach terr_id of local territories {
            di "`terr_id'"
            reghdfe `outcome' `variable' `others' ///
              if terr_id != "`terr_id'", ///
              cl(TERR_ID) a(`absorb') keepsingletons

            matrix results = ( _b[`variable'], _se[`variable'], `e(N)')
        
            if `i' == 1 matrix bV = results
            else matrix bV = bV \ results

            local i = `i' + 1
        }

        clear
        svmat bV
        rename (bV1 bV2 bV3) (beta sebeta N)

        gen beta_ub = beta+invttail(N,0.025)*sebeta
        gen beta_lb = beta+invttail(N,0.975)*sebeta

        gen terr_id = ""

        local i = 1
        foreach terr_id of local territories {
            replace terr_id = "`terr_id'" in `i'
            local i = `i' + 1
        }

        gen id = _n
        labmask id, values(terr_id)

        qui su id, d
        local N = `r(N)'

        qui su beta_lb, d
        local yrange = abs(`r(max)') + abs(0.1*`r(mean)')
        qui su beta_ub, d 
        local yrange = max(`yrange', abs(`r(max)') + abs(0.1*`r(mean)'))

        find_precision, number(`yrange')
        local yrange = round(`yrange', `r(precision)')
        local step = `yrange'/2


        twoway (rcap beta_ub beta_lb id, lcolor(gs2)) ///
          (line beta id, lcolor(black)) ///
          (scatter beta id, msymbol(O) mcolor(black)), ///
          yscale(r(-`yrange' `yrange')) ///
          ylabel(-`yrange'(`step')`yrange') ///
          subtitle("`varlabel'") ///
          ytitle("Point estimate / C.I.") xtitle("Left out treated territory") ///
          xlabel(none) ///
          yline(`beta_all') yline(0, lpattern(dash)) ///
          scheme(s1color) legend(off)

        gr export "output/analysis/Robustness/coeff_plots/`outcome'_`variable'.pdf", replace
    restore
end

program plot_event
    syntax, outcome(str) absorb(str) territories(str) leftwindow(int) [controls(str) time_trends(str) plot_opts(str) no_left_window(str)]

    eventstudy, outcome(`outcome') absorb(`absorb') cluster(TERR_ID) ///
      leftwindow(`leftwindow') plot_opts(`plot_opts') rightwindow(10) ci_opt("1") ///
      no_left_window(`no_left_window')

    foreach terr_id of local territories {
        preserve
        drop if terr_id == "`terr_id'"
        eventstudy, outcome(`outcome') absorb(`absorb') cluster(TERR_ID) ///
          leftwindow(`leftwindow') plot_opts(`plot_opts') rightwindow(10) addplot(addplot) ci_opt("1") ///
      no_left_window(`no_left_window')
        restore
    }

    eventstudy, outcome(`outcome') absorb(`absorb') cluster(TERR_ID) ///
      leftwindow(`leftwindow') rightwindow(10) addplot(addplot) ci_opt("0") ///
      no_left_window(`no_left_window')

    foreach terr_id of local territories {
        preserve
        drop if terr_id == "`terr_id'"
        eventstudy, outcome(`outcome') absorb(`absorb') cluster(TERR_ID) ///
          leftwindow(`leftwindow') plot_opts(`plot_opts') rightwindow(10) addplot(addplot) ci_opt("0") ///
      no_left_window(`no_left_window')
        restore
    }
    
    gr export "output/analysis/Robustness/coeff_plots/`outcome'_event.pdf", replace
end      

program find_precision, rclass
    syntax, number(real)

    local break = 0
    local i = 3

    while `break' == 0 {
        if round(`number'*(10^`i')) == 0 {
            local precision = (10^(-`i'-1))
            local break = 1
        } 
        local i = `i' - 1
    }

    return scalar precision = `precision'
end

main
