clear all
set more off
adopath + source/lib/ado

program main
    cap erase "source/derived_large/data_main/territories_decade.log"

    use "drive/fiscal_capacity/output/derived_large/data_prepare/territories_base.dta", replace

    merge_and_collapse_data
    create_variables
    label_variables

    save_data "drive/fiscal_capacity/output/derived_large/data_main/territories_decade", ///
     key(terr_id decade) log("source/derived_large/data_main/territories_decade.log") replace
end


program merge_and_collapse_data
    collapse (mean) rugged_mean distance_water agr_suit mining ///
      cities cities_dir ///
      srule hanse city_right ///
      market_100 constr_100 ///
      att_100 nbr_constr_mil_fgn_100 ///
      (max) nbr_constr_mil_fgn_any nbr_centr_fgn_any ///
      ever_centr centr ///
      frac_contr ///
      (sum) att constr market months, /// 
      by(TERR_ID terr_id decade)
end


program create_variables
    xtset TERR_ID decade

    gen cities_dir_ln = log(cities_dir + 1)
    gen frac_contrXmonths_ln = frac_contr*log(months + 1)

    local geographic rugged_mean distance_water agr_suit mining 
    local power srule hanse city_right
    local commercial market constr cities_dir_ln market_100 constr_100
    local pressure att nbr_constr_mil_fgn_any nbr_centr_fgn_any att_100 nbr_constr_mil_fgn_100
    local external frac_contrXmonths_ln frac_contr

    keep terr_id TERR_ID decade ///
      centr ever_centr ///
      cities ///
      `geographic' `commercial' `power' `pressure' `external'

    gen centr2 = centr
    bysort terr_id (decade): replace centr2 = . if centr & centr[_n-1]

    xtset TERR_ID decade
    foreach var of any `geographic' `commercial' `power' `pressure' `external' {
        gen `var'_fd = d.`var'
    }

    merge m:1 terr_id using "drive/fiscal_capacity/output/derived_large/data_prepare/terr_id_sample", keep(1 3) nogen
    replace terr_id_sample = 0 if missing(terr_id_sample)
    keep if decade >= 140

    gen is_1500 = decade == 150
    bysort terr_id (is_1500): gen exist_1500 = is_1500[_N]
    bysort terr_id (decade): replace is_1500 = 1 if _n == 1 & !exist_1500 // for territories that don't exist in 1500, take earliest observation

    foreach vector of any base geographic power commercial pressure external {
        foreach var of any ``vector'' {
            bysort terr_id (is_1500): gen `var'_1500 = `var'[_N]
            if !inlist("`var'", "frac_contrXmonths_ln", "cities_dir_ln") {
                gen `var'_sh = `var'/cities
                gen `var'_ln = log(`var' + 1)
                bysort terr_id (is_1500): gen `var'_ln_1500 = `var'_ln[_N]
            }
            local `vector'_1500 ``vector'_1500' `var'_1500
        }
    }

    foreach vector of any base geographic power commercial pressure external {
        foreach var of any ``vector'' {
            cap drop `var'_1500
            bysort terr_id (is_1500): gen `var'_1500 = `var'[_N]
        }
    }

    preserve
        prediction_probit
    restore

    local geographic rugged_mean distance_water agr_suit mining 
    local power srule hanse city_right
    local commercial market constr cities_dir_ln
    local pressure att nbr_constr_mil_fgn_any nbr_centr_fgn_any
    local external frac_contrXmonths_ln

    // for coding ease
    foreach var of any `geographic' `commercial' `power' `pressure' `external' {
          if !inlist("`var'", "frac_contrXmonths_ln", "cities_dir_ln") {
              replace `var' = `var'_sh
          }
    }

    keep terr_id TERR_ID decade ///
      centr2 ever_centr ///
      is_1500 exist_1500 ///
      rugged_mean distance_water agr_suit mining ///
      srule hanse city_right ///
      market constr cities_dir_ln ///
      att nbr_constr_mil_fgn_any nbr_centr_fgn_any ///
      frac_contrXmonths_ln ///
      rugged_mean_sh distance_water_sh agr_suit_sh mining_sh ///
      srule_sh hanse_sh city_right_sh ///
      market_sh constr_sh ///
      att_sh nbr_constr_mil_fgn_any_sh nbr_centr_fgn_any_sh ///
      rugged_mean_ln distance_water_ln agr_suit_ln mining_ln ///
      srule_ln hanse_ln city_right_ln ///
      market_ln constr_ln ///
      att_ln nbr_constr_mil_fgn_any_ln nbr_centr_fgn_any_ln ///
      rugged_mean_fd distance_water_fd agr_suit_fd mining_fd ///
      srule_fd hanse_fd city_right_fd ///
      market_fd constr_fd cities_dir_ln_fd ///
      att_fd nbr_constr_mil_fgn_any_fd nbr_centr_fgn_any_fd ///
      frac_contrXmonths_ln_fd ///
      rugged_mean_1500 distance_water_1500 agr_suit_1500 mining_1500 ///
      srule_1500 hanse_1500 city_right_1500 ///
      market_1500 constr_1500 cities_dir_ln_1500 ///
      att_1500 nbr_constr_mil_fgn_any_1500 nbr_centr_fgn_any_1500 ///
      frac_contrXmonths_ln_1500 ///
      rugged_mean_ln_1500 distance_water_ln_1500 agr_suit_ln_1500 mining_ln_1500 ///
      srule_ln_1500 hanse_ln_1500 city_right_ln_1500 ///
      market_ln_1500 constr_ln_1500 ///
      att_ln_1500 nbr_constr_mil_fgn_any_ln_1500 nbr_centr_fgn_any_ln_1500 ///
      frac_contr

    multiply_100, varlist(centr2)
end


program prediction_probit
    keep if is_1500

    local geographic rugged_mean_sh distance_water_sh agr_suit_sh mining_sh
    local power srule_sh hanse_sh city_right_sh
    local commercial market_100_sh constr_100_sh cities_dir_ln
    local pressure att_100_sh nbr_constr_mil_fgn_100_sh
    local external frac_contr

    local out_folder "output/analysis/TerritoriesPrediction"

    local predictors `geographic' `commercial' `power' `pressure' `external'
    probit ever_centr `predictors', r

    predict ever_centr_pred

    keep terr_id ever_centr cities_dir_ln frac_contrXmonths_ln frac_contr ever_centr_pred
    rename (cities_dir_ln frac_contrXmonths_ln frac_contr ever_centr_pred) ///
      (cities_dir_ln_1500 frac_contrXmonths_ln_1500 frac_contr_1500 ever_centr_pred_1500)
    save "output/analysis/TerritoriesPrediction/terr_probit", replace
end


program label_variables
    lab var rugged_mean "Ruggedness"
    lab var distance_water "Distance to Water"
    lab var agr_suit "Agricultural Suitability"
    lab var mining "Mining"
    lab var srule "Secondary Rulers"
    lab var hanse "Hanse Cities"
    lab var city_right "Charter Cities"
    lab var market "Markets, past decade" 
    lab var constr "Construction, past decade"
    lab var cities_dir_ln "Cities"
    lab var att "Attacks, past decade" 
    lab var nbr_constr_mil_fgn_any "Neighb. Mil. Constr., past decade" 
    lab var nbr_centr_fgn_any "Centralized Neighbors"
    lab var frac_contrXmonths_ln "Contribution (share) $\times$ ln Roman Months"
end


main
