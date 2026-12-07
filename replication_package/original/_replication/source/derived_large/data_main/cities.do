clear all
set more off

adopath + source/lib/ado

program main
    cap erase "source/derived_large/data_main/cities.log"
    use "drive/fiscal_capacity/output/derived_large/data_prepare/cities_base", ///

    create_variables
    prepare_labels

    save_data "drive/fiscal_capacity/output/derived_large/data_main/cities", ///
      key(city_id year) log("source/derived_large/data_main/cities.log") replace
end


program create_variables
    xtset city_id year

    gen decade = floor(year/10)

    replace years_since_centr = -years_until_centr if missing(years_since_centr)

    gen centrXdecade     = centr*years_since_centr/10
    replace centrXdecade = 0 if missing(centrXdecade)

    gen nbr_length_own_sh = nbr_length_own / (nbr_length_own + nbr_length_fgn)
    replace nbr_length_own_sh = 0 if missing(nbr_length_own_sh)

    foreach var of any att nbr_constr_mil_fgn {
        bysort city_id: gen cum_sum_x = sum(`var')
        gen `var'_dec = cum_sum_x - L11.cum_sum_x
        drop cum_sum_x
    }

    foreach var of any att_dec nbr_centr_fgn nbr_length_fgn nbr_constr_mil_fgn_dec {
        gen `var'_any = `var' > 0
        replace `var'_any = . if missing(`var')
    }

    // align control names with territory data
    foreach var of any att_dec nbr_centr_fgn nbr_constr_mil_fgn_dec {
      gen `var'_sh = `var'_any
    }

    local changes ext conq pur conf sec inh emp

    bysort city_id (year): gen change = terr_id != terr_id[_n-1]
    foreach change of local changes {
        bysort city_id (year): gen change_`change' = terr_id != terr_id[_n-1] & type_`change' == 1
    }
    gen change_viol = change_conq + change_conf + change_emp
    drop change_conq change_conf change_sec change_inh change_emp

    xtset city_id year
    gen lcentr             = l.centr
    gen attXlcentr         = att * lcentr 
    gen lcentrXdecade      = l.centrXdecade

    keep if !inlist(terr_id,"B316","H010","H0101","0U0001","0R0001", "D063")
    drop if inlist(foreign_rule,"B316","F117","P121","S412","S567","U034") & ///
      !inlist(terr_id, "P156", "A162", "A060", "B3742", "H262")

    merge m:1 city_id year using "drive/fiscal_capacity/output/derived_large/data_prepare/cities_sample", ///
      keep(1 3) nogen
    replace in_sample = 0 if missing(in_sample)
    keep if in_sample == 1
    keep if year >= 1400 & year <= 1789

    keep city_id TERR_ID terr_id sterr_id decade year ///    
      centr centrXdecade ever_centr years_since_centr ///
      nbr_length_own_sh constr_mil stype_pldg ///
      sconstr_mil ///
      nbr_centr_fgn_sh att_dec_sh nbr_constr_mil_fgn_dec_sh ///
      has_council estates ///
      nbr_cities_fgn ///
      att_dec_any nbr_centr_fgn_any nbr_length_fgn_any nbr_constr_mil_fgn_dec_any ///
      change change_viol change_pur change_ext ///
      lcentr lcentrXdecade att attXlcentr ///
      CIRCLE latitude longitude

    multiply_100, varlist(nbr_length_own_sh constr_mil stype_pldg)
    multiply_100, varlist(change change_viol change_pur change_ext)
end

program prepare_labels
    lab var centr                          "Treated"
    lab var centrXdecade                   "Treated $\times$ Decades Since"
    lab var nbr_length_fgn_any             "At Foreign Border"
    lab var att_dec_any                    "Attack, past decade"
    lab var nbr_constr_mil_fgn_dec_any     "Any Neighb. Mil. Constr., past decade" 
    lab var nbr_cities_fgn                 "Near Foreign Cities"
    lab var estates                        "Estates"
    lab var has_council                    "Council"
    lab var change "All"
    lab var change_viol "Violence"
    lab var change_pur "Sale"
    lab var change_ext "Extinction"
    lab var lcentr  "Treated (t-1)"
    lab var lcentrXdecade "Treated $\times$ Decades Since (t-1)"
    lab var att "Attack"
    lab var attXlcentr  "Attack $\times$ Treated (t-1)"
end


main
