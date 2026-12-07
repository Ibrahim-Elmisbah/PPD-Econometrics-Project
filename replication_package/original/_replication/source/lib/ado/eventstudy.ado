program eventstudy
    syntax, outcome(str) absorb(str) cluster(str) leftwindow(int) rightwindow(int) [ci_opt(str) outfile(str) addplot(str) controls(str) plot_opts(str) no_left_window(str)]
    // omitted category is -1

    preserve

    cap drop centr_m* 
    cap drop centr_p*

    local count = 0
    forvalues i = -`leftwindow'/`rightwindow' {
        if `i' < 0 {
            local prefix "m"
            local j = abs(`i')
        }
        if `i' >= 0 {
            local prefix "p"
            local j = `i'
        }

        if `count' == 0 {
            gen centr_`prefix'`j' = (years_since_centr <= 10*(`i'))
        }
        else if `count' == `leftwindow' + `rightwindow' {
            gen centr_`prefix'`j' = (years_since_centr > 10*(`i'-1)) & (years_since_centr < .)
        }
        else {
            gen centr_`prefix'`j' = (years_since_centr > 10*(`i'-1)) & (years_since_centr <= 10*`i')
        }
        local count = `count' + 1
    }

    tempname p
    tempfile figures
    postfile `p' str30 var float beta sebeta N df using `figures', replace

    local indicators  

    // workaround for no pre-treatment event studies
    local drop_pre_periods = 0
    if "`no_left_window'" == "true" {
        forvalues i = -`leftwindow'/-1 {
            local i = -`i'
            replace centr_m`i' = 0
            su centr_m`i'
        }
        local drop_pre_periods = 1
    }

    foreach var of varlist centr_m`leftwindow'-centr_m1 {
        local pre_indicators `pre_indicators' `var' 
    }        
     foreach var of varlist centr_p1-centr_p`rightwindow' {
        local post_indicators `post_indicators' `var'
     }

    reghdfe `outcome' `pre_indicators' `post_indicators' `controls', cl(`cluster') a(`absorb') keepsingletons

    foreach X of varlist `pre_indicators' `post_indicators' {
        post `p' ("`X'") (_b[`X']) (_se[`X']) (`e(N)') (`e(df_r)')
    }
    
    postclose `p'

    use `figures', clear

    local newobs = `c(N)' + 1
    set obs `newobs' // add one observation for decade -1

    gen time = .

    local j = -1 // since we omit decade -1
    foreach var in `pre_indicators' {
        replace time=-`leftwindow' + `j' if var == "`var'"
        local j = `j' + 1
    }

    replace time=-1 if var == ""

    local j = 0
    foreach var in `post_indicators' {
        replace time = `j' if var == "`var'"
        local j = `j' + 1
    }

    replace beta = 0 if time == -1
    cap drop ub_beta
    cap drop lb_beta


    gen ub_beta = beta+invttail(N,0.025)*sebeta
    gen lb_beta = beta+invttail(N,0.975)*sebeta

    cap label drop relativeyear

    forvalues i = -`leftwindow'/`rightwindow' {
        cap label drop label_add
        if `i' < 0 {
            label define relativeyear `i' "`i'", add
        }
        else {
            local j = `i' + 1
            label define relativeyear `i' "`j'", add
        }
    }

    // no pre-period analysis
    if `drop_pre_periods' == 1 {
        replace beta    = . if time < -1
        replace ub_beta = . if time < -1
        replace lb_beta = . if time < -1
    }


    label values time relativeyear

    sort time
    local rightwindow = `rightwindow' - 1
    local leftwindow  = `leftwindow'  + 1

    if missing(`"`addplot'"') {
        local addplot twoway
    }

    if missing(`"`ci_opt'"') {
        local lineplot (line beta time, pstyle(p1) lwidth(0.1)) (scatter beta time, pstyle(p1))
        local ciplot (rcap ub_beta lb_beta time, pstyle(ci))
    }
    else if `"`ci_opt'"' == "0" {
        local lineplot (line beta time, pstyle(p1) lwidth(0.1))
    }
    else if `"`ci_opt'"' == "1" {
        local ciplot (rarea ub_beta lb_beta time, color(gs14%50))
    }

    graph `addplot' `ciplot' `lineplot', ///
    ytitle("Point estimate / C.I.") xtitle("Decades since treatment") ///
    xlabel(-`leftwindow'(1)`rightwindow', valuelabel)  ///
    yline(0, lcolor(black)) xline(-0.5, lcolor(black)) ///
    `plot_opts' ///
    legend(off)

    if !missing(`"`outfile'"') {
        graph export "`outfile'.png", replace
        graph export "`outfile'.pdf", replace
    }

    restore

end
