clear all
set more off

*cd INSERT-PATH

adopath + source/lib/ado

do "source/derived_large/data_prepare/covariates_base.do"
do "source/derived_large/data_prepare/cities_base.do"
do "source/derived_large/data_prepare/dynasties_base.do"
do "source/derived_large/data_prepare/territories_base.do"

do "source/derived_large/data_main/cities.do"
do "source/derived_large/data_main/marriages.do"
do "source/derived_large/data_main/territories.do"
do "source/derived_large/data_main/territories_decade.do"
