clear all
set more off
adopath + source/lib/ado

program main
    import delimited "drive/fiscal_capacity/source/raw/data_raw/territories_contributions", clear
    hist contr, freq addlabels
    gr export "output/analysis/descriptive/contr.png", replace
    gr export "output/analysis/descriptive/contr.pdf", replace
    gr drop _all

    import delimited "drive/fiscal_capacity/source/raw/data_raw/imperial_tax", clear
    preserve 
        keep if year < 1618
        twoway bar months year
        gr export "output/analysis/descriptive/months_1521.png", replace
        gr export "output/analysis/descriptive/months_1521.pdf", replace
        gr drop _all
    restore
        keep if year >= 1618
        twoway bar months year
        gr export "output/analysis/descriptive/months_1618.png", replace
        gr export "output/analysis/descriptive/months_1618.pdf", replace
        gr drop _all
end

main
