clear all
set more off
adopath + source/lib/ado

program main
    import delimited "drive/fiscal_capacity/source/raw/data_raw/revenues", clear

    preserve 
        keep if terr_id == "A060"
        twoway bar revenues year, xline(1524)  connect(J) 
        gr export "output/analysis/descriptive/revenues_A060.pdf", replace
    restore

    preserve 
        keep if terr_id == "H262"
        twoway bar revenues year, xline(1546) barwidth(10) yscale(r(40000 120000)) ylabel(40000(20000)120000)

        gr export "output/analysis/descriptive/revenues_H262.pdf", replace
    restore
end


main
