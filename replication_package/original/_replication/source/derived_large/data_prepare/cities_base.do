clear all
set more off

adopath + source/lib/ado


program main
    cap erase "source/derived_large/data_prepare/cities_base.log"
    merge_data

    save_data "drive/fiscal_capacity/output/derived_large/data_prepare/cities_base", ///
      key(city_id year) log("source/derived_large/data_prepare/cities_base.log") replace
end


program merge_data
    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_centralization", clear
    tempfile cities_centralization
    save `cities_centralization'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_construction", clear
    tempfile cities_construction
    save `cities_construction'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_attacks", clear
    tempfile cities_attacks
    save `cities_attacks'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_markets", clear
    tempfile cities_markets
    save `cities_markets'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_towncharter", clear
    tempfile cities_towncharter
    save `cities_towncharter'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_distances", clear
    tempfile cities_distances
    save `cities_distances'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_ruggedness", clear
    tempfile cities_ruggedness
    save `cities_ruggedness'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_suitability", clear
    tempfile cities_suitability
    save `cities_suitability'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_imperial_circles", clear
    tempfile cities_imperial_circles
    save `cities_imperial_circles'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_locations", clear
    tempfile cities_locations
    save `cities_locations'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_nbr_territories", clear
    tempfile cities_nbr_territories
    save `cities_nbr_territories'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_nbr_constr", clear
    tempfile cities_nbr_constr
    save `cities_nbr_constr'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_nbr_centr", clear
    tempfile cities_nbr_centr
    save `cities_nbr_centr'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/territories_councils", clear
    tempfile territories_councils
    save `territories_councils'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_polities", clear

    keep city_id terr_id sterr_id year srule hanse sovereign_number type_change stype_reign foreign_rule
    create_dummies

    merge 1:1 city_id year using `cities_centralization', ///
      assert(3) keep(3) keepus(centr ever_centr years_until_centr years_since_centr year_centr) nogen

    merge 1:1 city_id year using `cities_construction', ///
      assert(2 3) keep(3) keepus(constr sconstr_mil constr_mil) nogen

    merge 1:1 city_id year using `cities_attacks', ///
      assert(2 3) keep(3) keepus(att) nogen

    merge 1:1 city_id year using `cities_markets', ///
      assert(2 3) keep(3) keepus(market) nogen

    merge 1:1 city_id year using `cities_towncharter', ///
      assert(2 3) keep(3) keepus(city_features city_official) nogen // 2 is year<1300

    merge m:1 city_id using `cities_distances', ///
      assert(3) keep(3) nogen keepus(distance_border distance_river distance_coast)

    merge m:1 city_id using `cities_ruggedness', ///
      assert(3) keep(3) nogen keepus(rugged_mean)

    merge m:1 city_id using `cities_suitability', ///
      assert(3) keep(3) keepus(agr_suit) nogen

    merge m:1 city_id using `cities_imperial_circles', ///
      assert(3) keep(3) keepus(imperial_circle) nogen

    merge m:1 city_id using `cities_locations', ///
      assert(2 3) keep(3) keepus(latitude longitude) nogen

    merge 1:1 city_id year using `cities_nbr_territories', ///
      assert(1 2 3) keep(1 2 3) keepus(nbr_cities_fgn nbr_length_fgn nbr_length_own) nogen // 1 because of gaps, 2 because of 1300 cutoff

    merge 1:1 city_id year using `cities_nbr_constr', ///
      assert(1 2 3) keep(1 2 3) keepus(nbr_constr_mil_fgn) nogen // 1 because of gaps, 2 because of 1300 cutoff

    merge 1:1 city_id year using `cities_nbr_centr', ///
      assert(1 3) keep(1 3) keepus(nbr_centr_fgn) nogen // 1 because of gaps, no 2 because all centr after 1300 and before 1800

    merge m:1 terr_id year using "drive/fiscal_capacity/output/derived_large/data_prepare/territories_estates", ///
      keep(1 3) nogen keepus(estates)
    replace estates = 0 if missing(estates) & ever_centr

    merge m:1 terr_id using `territories_councils', ///
      keep(1 3) nogen keepus(year_council)
    gen has_council = year >= year_council
    drop year_council
    replace has_council = 0 if missing(has_council) & ever_centr

    merge m:1 city_id using "drive/fiscal_capacity/output/derived_large/data_prepare/cities_mining", ///
      assert(1 3) keep(1 3) keepus(mining) nogen // 2 are cities in Silesia
    replace mining = 0 if missing(mining)

    drop if missing(terr_id) // outside of the respective years a city exists (pre-1350, for example)

    local eventvars ///
      nbr_constr_mil_fgn

    local netvars ///  
       nbr_length_own nbr_length_fgn
  
    local stockvars ///
      nbr_centr_fgn ///
      nbr_cities_fgn

    sort city_id year

    foreach var of any `eventvars' {
      replace `var' = 0 if missing(`var')
    }

    foreach var of any `netvars' `stockvars' {
        bysort city_id (year): replace `var' = `var'[_n-1] if missing(`var')
        replace `var' = 0 if missing(`var') // before the first event
    }

    egen distance_water = rowmin(distance_river distance_coast)

    gen city_right = city_features + city_official

    encode imperial_circle, gen(CIRCLE)

    foreach var of any nbr_cities_fgn {
        bysort city_id (year): replace `var' = `var'[_n-1] if missing(`var')
        replace `var' = 0 if missing(`var') // before the first event
    }
end

program create_dummies
    encode terr_id, gen(TERR_ID)

    gen cities           =  1 
    gen cities_noc       = (sovereign_number == 1)
    gen cities_dir       = (srule != 1)

    gen type_ext     = (type_change == 3) 
    gen type_conq    = (type_change == 4)
    gen type_pur     = (type_change == 5)
    gen type_conf    = (type_change == 7)
    gen type_sec     = (type_change == 8)
    gen type_emp     = (type_change == 9)
    gen type_inh     = (type_change == 11)

    gen stype_pldg = stype_reign == 2 & srule
end


main
