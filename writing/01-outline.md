# **Introduction**

In our paper we investigate the methodology of Catoni, Mohr and Weigand (2024) which studies the impact of fiscal centralization on statebuilding in the Holy Roman Empire. Motivated by the literature on fiscal capacity, warfare, and European state formation (e.g., Tilly, 1975, 1990; Besley and Persson, 2009, 2011; Dincecco, 2009, 2015; Gennaioli and Voth, 2015), the authors address the survivorship bias in historical state-building studies by observing all territories rather than only ex post winners such as Prussia or England. To do so, they assemble a novel yearly panel covering 636 territories and 2,382 cities from 1400 to 1789, linking the Deutsches Städtebuch and Köbler (2007) with noble marriage networks, historical records on permanent fiscal administrations ("Chambers"), and Imperial tax registers. Using this dataset, they examine what drives fiscal centralization and shows that quasi-random Imperial war tax levies incentivize Chamber adoption. Then, they focus on how centralization affects state consolidation (territorial survival, size, and compactness), and through which mechanisms these gains materialize, namely higher revenues, fewer city pawns, greater military construction, and more advantageous dynastic marriages. 

Our paper aims to test the robustness of the results presented by Cantoni et al. (2024) and focuses on three parts of the methodology.  First, the estimation of historical territorial boundaries by Voronoi polygons raises questions on the use of imputation when historical data is fragmented. Second, we will study how to ensure the robustness of TWFE estimators while the treatment effect is heterogenous. Lastly, [Ibrahim\]

Below we detail our approaches to testing the robustness of the results presented by Cantoni et al. (2024) in regard of these three questions. 


---

In our paper we investigate the methodology of Catoni, Mohr and Weigand (2024) which studies the impact of fiscal centralization on statebuilding in the Holy Roman Empire. Our paper focus on three parts of the paper’s methodology: 

- The estimation of historical territorial boundaries by Voronoi polygons  
- \[Ibrahim’s test\]  
- \[Callista’s test\]

Below we detail our approaches to testing and validating these three topics. 

Our paper is motivated by three broad questions. First, when historical data is fragmented to what extent is imputation acceptable? And how credible are these imputations?  Second \[Callista\]. And lastly \[Ibrahim\]. 

## 1. **Estimating city boundaries by Voronoi polygons**

One aim of the paper is to examine the spatial and territorial consequences of fiscal centralization. In the absence of detailed digital maps for the period, the authors construct Voronoi (Thiessen) polygons around city centre points to approximate territorial boundaries. 

While practically convenient, pure Voronoi polygons have clear limitations. By construction they produce only convex cells, so they cannot capture concave shapes, protrusions, or elongated boundaries typical of real political units. They also treat all centres as equal, ignoring differences in political or economic influence that could allow more powerful cities to control larger areas relative to their neighbours. Empirical studies that compare Voronoi partitions (including weighted and least-cost variants) with known boundaries consistently find only modest correspondence (e.g. Herzog, 2022; Wilebore & Coomes, 2017).

These properties matter for the paper’s results. The claim that fiscally centralised territories expanded and became more compact relies on polygon-derived measures of compactness. The compactness indicators the authors devised are directly dependent on the geometry of the Voronoi cells. In addition, other variables in the paper also depend on the shape and coverage of these polygons, for example, distance to sea, agricultural suitability, and terrain ruggedness. 

The authors carried out one robustness check that modifies the polygons with a cost surface based on terrain ruggedness and river velocity to simulate terrain obstructions and travel time, but broader sensitivity tests are lacking. 

We propose to re-estimate key results using alternative boundary approximations constructed from the same city-centre data (available in Bogucka, Cantoni, and Weigand 2019). Particularly we propose two methods:

1. Circular buffers:   
- Fixed-radius buffers: a single radius (or a small set of radii, e.g. 5 km, 10 km, 15 km) applied to all cities.  
- Weighted-radius buffers: radius scaled by a simple proxy of city importance (e.g. presence of market rights, or a binary “market town” indicator). More important cities receive larger circles.   
- To obtain a complete, non-overlapping coverage for comparison with the original Voronoi results, residual gaps can be assigned by a nearest-centre rule  
2. Weighted Voronoi diagrams  
- A weighted Voronoi diagram gives higher-weight cities larger cells. Weights can be based on the same market-town indicator used for the buffers, or the various indicators used in the paper to proxy city influence. The result would remain a gap-free, non-overlapping partition of the territories. There are ready-made packages in GIS software (such as QGIS) that can calculate Voronoi diagrams. 

Comparing results across these partition methods will show how sensitive the paper’s findings on territorial change are to the choice of spatial units, an important check given the scarcity of direct evidence on historical city boundaries.


## 2.TWFE with heterogeneous treatment

To estimate the effect of fiscal centralization (adopting a Chamber) on state consolidation, measured by territory vanishment, size, and territorial or city-level compactness, Cantoni et al. (2024) rely on staggered Two-Way Fixed Effects (TWFE) regressions $(\*)$ and another version with event-study specification $(\*\*)$. For the size of territories, they are as follows:
$(\*) \qquad Size_{j,t} = \beta_1 Treated_{j,t} + \beta_2 Treated_{j,t} \times DecadesTreated_{j,t} + \alpha_j + \alpha_t + \varepsilon_{j,t}$
$(\*\*) \quad Size_{j,t} = \sum_{\tau = 1}^{10} \beta_{\tau} Treated_{j,t} \times RelativeDecade_{\tau(j,t)} + \alpha_j  + \alpha_t + \varepsilon_{j,t}$
They run similar regression with differents subsets of the sample.

De Chaisemartin and D'Haultfœuille (2020) show that TWFE regressions identify weighted sums of cell-level average treatment effects that can assign strictly negative weights to some treated observations —typically early adopters in later periods, when already-treated units serve as implicit controls. Whenever treatment effects are heterogeneous across territories or build up gradually over decades, these negative weights can bias TWFE estimates and even reverse their sign. To address this, de Chaisemartin and D'Haultfœuille (2020) propose a diagnostic pipeline to assess the severity of negative weighting. They also propose robust estimators that restrict comparisons to clean, not-yet-treated controls: an alternative TWFE estimator $`DID_M`$ which only estimates the instantaneous treatment effect in 2020, and an estimator for dynamic event-study$`DID_\ell`$ in 2024.

In Supplemental Appendix Section D.6, the authors partially implement these checks. Table D.XXIV reveals that negative weights are non-trivial, particularly at the city level, where 8,875 out of 32,779 treated cells (roughly 27%) receive negative weights summing to $`-0.086`$ (compared to 49 out of 543 cells summing to $`-0.0038`$ at the territory level). In Table D.XXIII, they report the robust $ `DID_\ell^+`$ estimator, which averages all decades $`\ell \in \{0, \dots, 20\}`$ into a single 200-year summary coefficient, and they compare it with their static TWFE coefficients from $(\*)$.

To go beyond the appendix, we will first implement the full de Chaisemartin and D'Haultfœuille (2020) pipeline in R. This consists in computing the sensitivity thresholds $`\hat{\sigma}_{fe}`$ and $`\underline{\hat{\sigma}}_{fe}`$ to quantify how much treatment-effect heterogeneity would be required to overturn the estimators's signs. Then, we will test whether the TWFE weights correlate with time or territory characteristics, and compare fixed-effects against first-difference estimates. 
Second, Cantoni et al. (2024) only compare their static TWFE coefficients from $(\*)$ with robust alternatives. We will also compare the coefficients of $(\*\*)$ with robust ones by disaggregating the dynamic $`DID_\ell`$ estimator decade by decade to trace the full event-study path. 

Moreover, $(\*)$ and $(\*\*)$ are also run on subsets of the sample. In particular, facing concerns that never-treated territories (597/636) may differ from the rest of the sample on non-observable characteristics, they focus on the *intensive margin* i.e. restrcit to territories who eventually adopted a chamber. In this settings, the share of treated territories reaches $1$ by the 18th century, raising the probability for negative weights to occur. If we have time, we will adopt a similar methodology to check the robustness of these estimators.

Finally, we consider comparing De Chaisemartin's estimators (2024) against the ones proposed by Sun and Abraham (2021) and Callaway and Sant'Anna (2021).


# **References**
Cantoni, D., Mohr, C., & Weigand, M. (2024). The Rise of Fiscal Capacity: Administration and State Consolidation in the Holy Roman Empire. Econometrica, 92(5), 1439–1472. https://doi.org/10.3982/ECTA20612
Herzog, I. (2022). “Computational approaches towards the understanding of past boundaries: A case study based on archaeological and historical data in a hilly region in Germany.” it – Information Technology 64(6): 261–283.  DOI: 10.1515/itit-2022-0010
Wilebore, B., & Coomes, D. (2017). “Combining spatial data with survey data improves predictions of boundaries between settlements.” Applied Geography 77: 1–7. DOI: 10.1016/j.apgeog.2016.09.007
