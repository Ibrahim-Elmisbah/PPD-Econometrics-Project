program textfield_to_decimal
  syntax, invar(varname)
  replace `invar' = subinstr(`invar', ",", ".", .) 
  destring `invar', replace

end
