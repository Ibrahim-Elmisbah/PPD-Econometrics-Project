clear all
set more off
adopath + source/lib/ado

program main
    cap erase "source/derived_large/data_main/territories.log"

    use "drive/fiscal_capacity/output/derived_large/data_prepare/territories_base", clear

    create_variables
    label_variables

    merge 1:1 terr_id year using "drive/fiscal_capacity/output/derived_large/data_prepare/territories_sample"
    drop if missing(in_sample)
    drop in_sample

    keep if year >= 1400

    save_data "drive/fiscal_capacity/output/derived_large/data_main/territories", ///
     key(terr_id year) log("source/derived_large/data_main/territories.log") replace
end


program create_variables
    gen nbr_length_own_sh = nbr_length_own / (nbr_length_fgn + nbr_length_own)
    replace nbr_length_own_sh = 0 if missing(nbr_length_own_sh)

    local decadevars att nbr_constr_mil_fgn
    xtset TERR_ID year
    foreach var of varlist `decadevars' {
        bysort TERR_ID (year): gen cum_sum_x = sum(`var')
        gen `var'_dec = cum_sum_x - L11.cum_sum_x
        drop cum_sum_x
    }

    local sharevars nbr_centr_fgn att_dec nbr_constr_mil_fgn_dec
    foreach var of varlist `sharevars' {
        gen `var'_sh = `var'/cities
    }

    gen centrXdecade     = centr*years_since_centr/10
    replace centrXdecade = 0 if missing(centrXdecade)

    encode imperial_circle, gen(CIRCLE)

    bysort terr_id (year): gen frac_contrXmonths_ln_max = frac_contrXmonths_ln if _n == 1
    bysort terr_id (year): replace frac_contrXmonths_ln_max = max(frac_contrXmonths_ln, frac_contrXmonths_ln_max[_n-1]) if _n > 1
    bysort terr_id (year): gen frac_contrXmonths_ln_sum = sum(frac_contrXmonths_ln)

    categorize_vanishing

    gen is_1500 = year == 1500
    bysort terr_id (is_1500): gen exist_1500 = is_1500[_N]

    keep TERR_ID terr_id year ///
      centr centrXdecade years_since_centr ever_centr ///
      fvanish_noext cities_dir_ln nbr_length_own_sh ///
      fvanish_ext fvanish_pur fvanish_conf exist_1500 ///
      cities_noc_ln cities_ln ///
      nbr_centr_fgn_sh att_dec_sh nbr_constr_mil_fgn_dec_sh ///
      has_council estates ///
      frac_contr ///
      frac_contrXmonths_ln_max frac_contrXmonths_ln_sum ///
      CIRCLE latitude longitude ///

    multiply_100, varlist(fvanish_noext nbr_length_own_sh)
    multiply_100, varlist(fvanish_ext fvanish_pur fvanish_conf)
end


program categorize_vanishing
    bysort terr_id (year): gen fvanish = _n == _N & year != 1789

    // create variables for vanishing
    gen loss_els = loss - (loss_ext + loss_inh  + loss_conq + loss_conf + loss_sec + loss_pur)
    assert(loss == loss_ext + loss_inh + loss_els + loss_conq + loss_conf + loss_sec + loss_pur)

    local categories ext inh conq conf sec pur

    foreach category of local categories {
        gen loss_other = loss - loss_els - loss_`category'
        gen fvanish_`category' = fvanish & loss_`category' > loss_other
        drop loss_other
    }

    gen fvanish_els = fvanish & loss == loss_els
    replace fvanish_pur = 1 if fvanish & loss_pur == loss_ext & loss_pur > 0 // tie break

    replace fvanish_conf = fvanish_conf + fvanish_conq + fvanish_els
    replace fvanish_ext = fvanish_ext + fvanish_inh

    gen fvanish_noext = fvanish_conf + fvanish_pur
end


program label_variables
    lab var centr                      "Treated"
    lab var centrXdecade               "Treated $\times$ Decades Since"

    lab var estates                    "Estates"
    lab var has_council                "Council"

    xtset TERR_ID year
end


main
