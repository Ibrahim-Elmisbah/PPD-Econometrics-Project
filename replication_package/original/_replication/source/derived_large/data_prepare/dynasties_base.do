clear all
set more off
adopath + source/lib/ado

program main
    cap erase "source/derived_large/data_prepare/dynasties_base.log"

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_imperial_circles", clear
    tempfile cities_imperial_circles
    save `cities_imperial_circles'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_locations", clear
    tempfile cities_locations
    save `cities_locations'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/territories_centralization", clear
    tempfile territories_centralization
    save `territories_centralization'

    import delimited "drive/fiscal_capacity/source/raw/data_raw/cities_dynasties", clear
    keep city_id terr_id year foreign_rule
    encode terr_id, gen(TERR_ID)

    merge m:1 city_id using `cities_imperial_circles', ///
      assert(3) keep(3) keepus(imperial_circle) nogen

    merge m:1 city_id using `cities_locations', ///
      assert(2 3) keep(3) keepus(latitude longitude) nogen

    bysort terr_id year imperial_circle: gen freq = _N
    bysort terr_id year (freq): replace imperial_circle = imperial_circle[_N]

    // drop non-HRE
    keep if !inlist(terr_id,"B316","H010","H0101","0U0001","0R0001", "D063")
    drop if inlist(foreign_rule,"B316","F117","P121","S412","S567","U034") & ///
      !inlist(terr_id, "P156", "A162", "A060", "B3742", "H262")

    collapse ///
      (mean) latitude longitude ///
      (firstnm) imperial_circle, by(terr_id TERR_ID year)

    merge m:1 terr_id using `territories_centralization', ///
      assert(1 3) keep(1 3) keepus(year_centr) nogen

    encode imperial_circle, gen(CIRCLE)
    gen centr = year >= year_centr
    gen ever_centr = !missing(year_centr)
    gen years_since_centr = year-year_centr

    gen centrXdecade     = centr*years_since_centr/10
    replace centrXdecade = 0 if missing(centrXdecade)

    xtset TERR_ID year
    gen one = 1
    gen l10 = l11.one
    gen l10_mis = missing(l10)
    drop one
    drop if l10_mis

    keep if year >= 1400 & year <= 1789

    save_data "drive/fiscal_capacity/output/derived_large/data_prepare/dynasties_base", ///
     key(terr_id year) log("source/derived_large/data_prepare/dynasties_base.log") replace
end


main
