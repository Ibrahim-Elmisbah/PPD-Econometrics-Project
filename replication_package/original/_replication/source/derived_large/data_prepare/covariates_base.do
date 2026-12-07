clear all
set more off
adopath + source/lib/ado

program main
    prepare_add_data
end


program prepare_add_data
    // Estates for analysis
    import delimited "drive/fiscal_capacity/source/raw/data_raw/territories_centralization", clear
    expand !missing(estates_start_2) + 1

    rename (estates_start_1 estates_end_1) (estates_start estates_end)
    bysort terr_id: replace estates_start = estates_start_2 if _n == 2
    bysort terr_id: replace estates_end = estates_end_2 if _n == 2

    drop if missing(estates_start)
    expand estates_end - estates_start + 1
    sort terr_id estates_start
    bysort terr_id: gen year = estates_start + _n - 1

    keep terr_id year
    gen estates = 1
    keep terr_id year estates
    save "drive/fiscal_capacity/output/derived_large/data_prepare/territories_estates", replace

    // Estates and Councils for graph
    import delimited "drive/fiscal_capacity/source/raw/data_raw/territories_centralization", clear
    keep terr_id year_centr estates_start_1 estates_end_1 estates_start_2 estates_end_2

    replace estates_start_1 = 1400 if estates_start_1 < 1400
    replace estates_end_1 = 1789 if estates_end_1 > 1789
    replace estates_start_2 = 1400 if estates_start_2 < 1400
    replace estates_end_2 = 1789 if estates_end_2 > 1789

    tempfile estates
    save `estates'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/territories_councils", clear

    merge 1:1 terr_id using `estates', nogen
    encode terr_id, gen(TERR_ID)

    save "drive/fiscal_capacity/output/derived_large/data_prepare/territories_estates_councils", replace

    // Mining
    import delimited "drive/fiscal_capacity/source/raw/data_raw/towncharter.csv", encoding("utf8") clear
    keep if regexm(comment, "Berg-") | regexm(comment, "Bergm") | regexm(comment, "Bergf") | regexm(comment, "Bergb") ///
      | regexm(comment, "Bergs")  | regexm(comment, "Bergr") | regexm(comment, "Bergo") ///
      | regexm(comment, "Bergw") | regexm(comment, "Bergl")
    duplicates drop city_id, force
    gen mining = 1
    save "drive/fiscal_capacity/output/derived_large/data_prepare/cities_mining", replace
end


main
