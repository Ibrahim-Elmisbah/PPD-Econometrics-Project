clear all
set more off

*cd INSERT-PATH

adopath + source/lib/ado
set scheme s1mono, perm


do "source/analysis/CitiesCompactness/compactness.do"
do "source/analysis/CitiesConstruction/military_construction.do"
do "source/analysis/CitiesSecondaryRule/secondary_rule.do"
do "source/analysis/CitiesWarfare/retaining.do"

do "source/analysis/descriptive/graph_contributions.do"
do "source/analysis/descriptive/graph_estates.do"
do "source/analysis/descriptive/graph_revenue.do"

do "source/analysis/Mediation/mediation.do"

do "source/analysis/TerritoriesPrediction/predict_panel.do"

do "source/analysis/Robustness/iv.do"

do "source/analysis/TerritoriesMarriages/marriages.do"

do "source/analysis/TerritoriesSize/size.do"
do "source/analysis/TerritoriesSurvival/survival.do"

do "source/analysis/Robustness/coeff_plot.do"
do "source/analysis/Robustness/heterogeneous_effects.do"
