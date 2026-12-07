program multiply_100
    syntax, varlist(str)

    foreach var in `varlist' {
        replace `var' = `var' * 100
    }

end
