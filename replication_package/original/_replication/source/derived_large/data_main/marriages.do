clear all
set more off
adopath + source/lib/ado


program main
    cap erase "source/derived_large/data_main/marriages.log"

    import delimited "drive/fiscal_capacity/source/raw/data_raw/marriages_ruler_id_dynasty", clear
    tempfile marriages_ruler_id_dynasty
    save `marriages_ruler_id_dynasty'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/marriage_gains_daugthers", clear
    merge 1:1 id using `marriages_ruler_id_dynasty', ///
      assert(2 3) keep(3) nogen  // keep only those with children
    prepare_ind

    merge 1:1 terr_id year using "drive/fiscal_capacity/output/derived_large/data_prepare/dynasties_base", ///
      keep(3) keepus(TERR_ID centr centrXdecade ever_centr years_since_centr CIRCLE latitude longitude) nogen  // this merge is messy but makes sense: unmatched 2 are people without daughters

    prepare_variables
    label_variables

    save_data "drive/fiscal_capacity/output/derived_large/data_main/marriages.dta", ///
     key(terr_id year) log("source/derived_large/data_main/marriages.log") replace
end


program prepare_ind
    drop if end_reign < start_reign  // drop faulty entries

    foreach var of varlist _all {
        cap replace `var' = 0 if missing(`var') // only changes if I have childless people
    }

    expand end_reign - start_reign + 1

    bysort id: gen year = start_reign + _n - 1
end 


program prepare_variables
    gen close_gain = close_1_gain + close_2_gain + close_3_gain
    gen close_c_gain = close_1c_gain + close_2c_gain + close_3c_gain

    local outcomes cities_lo3_gain rulers_lo3_gain ///
      close_gain close_c_gain

    foreach var of local outcomes {
        gen `var'_ln = ln(`var' + 1)
    }
    
    keep if ever_centr
end

program label_variables
    lab var centr                      "Treated"
    lab var centrXdecade               "Treated $\times$ Decades Since"
end


main
