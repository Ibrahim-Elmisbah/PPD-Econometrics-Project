clear all
set more off
adopath + source/lib/ado


program main
    cap erase "source/derived_large/data_prepare/territories_base.log"

    create_terrlevel_data
    create_variables
    save_data "drive/fiscal_capacity/output/derived_large/data_prepare/territories_base", ///
     key(terr_id year) log("source/derived_large/data_prepare/territories_base.log") replace

    create_samples
end

program create_terrlevel_data
    import delimited "drive/fiscal_capacity/source/raw/data_raw/territories_contributions", clear
    tempfile territories_contributions
    save `territories_contributions'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/imperial_tax", clear
    tempfile imperial_tax
    save `imperial_tax'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/territories_councils", clear
    tempfile territories_councils
    save `territories_councils'

    use "drive/fiscal_capacity/output/derived_large/data_prepare/cities_base", replace
    prepare_collapse
    collapse_data

    gen distance_water     = distance_river
    replace distance_water = distance_coast if distance_coast < distance_river

    merge m:1 terr_id using `territories_contributions', ///
      keep(1 3) keepus(frac_contr frac_contr_1648) nogen  // 2s: Magdeburg, Soest (not _reichsfrei_ in 1521)

    replace frac_contr = frac_contr_1648 if year >= 1648
    drop frac_contr_1648
    replace frac_contr = 0  if missing(frac_contr)
    replace frac_contr = frac_contr * 100  // percentage

    merge m:1 year using `imperial_tax', assert(1 3) keep(1 3) nogen
    replace months = 0 if missing(months)

    gen ever_centr = !missing(year_centr)
    gen years_since_centr = year-year_centr if year_centr!=0

    merge 1:1 terr_id year using "drive/fiscal_capacity/output/derived_large/data_prepare/territories_estates", ///
      keep(1 3) nogen
    replace estates = 0 if missing(estates) & ever_centr

    merge m:1 terr_id using `territories_councils', ///
      keepus(year_council) keep(1 3) nogen // for family specification some 2s (Juelich)
    gen has_council = year >= year_council
    drop year_council
    replace has_council = 0 if missing(has_council) & ever_centr
end


program prepare_collapse
    keep if !inlist(terr_id,"B316","H010","H0101","0U0001","0R0001", "D063")
    drop if inlist(foreign_rule,"B316","F117","P121","S412","S567","U034") & ///
      !inlist(terr_id, "P156", "A162", "A060", "B3742", "H262")

    // 1) Categorize territory change
    bysort city_id (year): gen loss = terr_id != terr_id[_n+1]

    foreach category of any ext inh conq conf sec pur {
        bysort city_id (year): gen loss_`category' = type_`category'[_n+1] & loss
    }

    // 2) Create Imperial Circle at territory level
    bysort terr_id year imperial_circle: gen freq = _N
    bysort terr_id year (freq): replace imperial_circle = imperial_circle[_N]
end

program collapse_data
    local firstnm_collapse ///
      imperial_circle

    local mean_collapse ///
      latitude longitude

    local sum_collapse ///
      cities cities_dir cities_noc ///
      att nbr_centr_fgn ///
      nbr_constr_mil_fgn ///
      nbr_length_own nbr_length_fgn ///
      rugged_mean distance_river distance_coast agr_suit mining ///
      srule hanse city_right ///
      market constr ///
      loss*

    local max_collapse ///
      centr year_centr

    collapse (sum) `sum_collapse' ///
      (mean) `mean_collapse' ///
      (firstnm) `firstnm_collapse' ///
      (max) `max_collapse', by(terr_id TERR_ID year)
end

program create_variables
    gen decade = floor(year/10)

    xtset TERR_ID year
    local window = 100
    foreach var of any att constr market nbr_constr_mil_fgn {
        bysort TERR_ID (year): gen cum_sum_x = sum(`var')
        gen prev_value = L`window'.cum_sum_x
        replace prev_value = 0 if missing(prev_value)
        gen `var'_`window' = cum_sum_x - prev_value
        drop cum_sum_x prev_value
    }

    local lnvars cities cities_noc cities_dir months
    foreach var of varlist `lnvars'{
        gen `var'_ln = ln(`var' + 1)
    }

    gen frac_contrXmonths_ln = frac_contr*months_ln

    foreach var of any nbr_constr_mil_fgn nbr_centr_fgn {
        gen `var'_any = `var' > 0
        replace `var'_any = . if missing(`var')
    }
end


program create_samples
    // Consistent territory sample: within HRE and omitting noisy first ten years of territory
    // territories
    use "drive/fiscal_capacity/output/derived_large/data_prepare/territories_base", clear
    xtset TERR_ID year
    gen one = 1
    gen l10 = l11.one
    gen l10_mis = missing(l10)
    drop one

    drop if l10_mis
    drop l10_mis

    gen in_sample = 1
    keep terr_id year in_sample

    save "drive/fiscal_capacity/output/derived_large/data_prepare/territories_sample", replace

    keep if year >= 1400
    duplicates drop terr_id, force

    keep terr_id
    gen terr_id_sample = 1

    save "drive/fiscal_capacity/output/derived_large/data_prepare/terr_id_sample", replace    

    // cities
    use "drive/fiscal_capacity/output/derived_large/data_prepare/cities_base", clear
    xtset city_id year
    gen one = 1
    gen l10 = l11.one
    gen l10_mis = missing(l10)
    drop one l10
    drop if l10_mis
    drop l10_mis
    merge m:1 terr_id using "drive/fiscal_capacity/output/derived_large/data_prepare/terr_id_sample", keep(3) nogen

    gen in_sample = 1
    keep city_id year in_sample

    save "drive/fiscal_capacity/output/derived_large/data_prepare/cities_sample", replace
end


main
