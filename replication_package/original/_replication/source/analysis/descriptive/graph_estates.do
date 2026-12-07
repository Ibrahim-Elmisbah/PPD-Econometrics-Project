clear all
set more off
adopath + source/lib/ado

program main
    use "drive/fiscal_capacity/output/derived_large/data_prepare/territories_estates_councils", clear
    twoway rspike estates_start_1 estates_end_1 TERR_ID, horizontal || ///
      rspike estates_start_2 estates_end_2 TERR_ID, horizontal || ///
      scatter TERR_ID year_centr, ysc(reverse) yla(1/9, ang(h) noticks)  ///
      legend(order(1 "Territorial Diets" 3 "Fiscal Centralization") pos(6) col(1)) ytitle("") ylabel("") ///
      msymbol("circle")

    gr export "output/analysis/descriptive/centr_estates.png", replace
    gr export "output/analysis/descriptive/centr_estates.pdf", replace

    twoway scatter TERR_ID year_council, msymbol(S) || ///
      scatter TERR_ID year_centr, ysc(reverse)   ///
      legend(order(1 "Council" 2 "Fiscal Centralization") pos(6) col(1)) ytitle("") ylabel("") ///
      msymbol("circle") ///
      yline(1(1)39)

    gr export "output/analysis/descriptive/centr_councils.png", replace
    gr export "output/analysis/descriptive/centr_councils.pdf", replace

end

main
