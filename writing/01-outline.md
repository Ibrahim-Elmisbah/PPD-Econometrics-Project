# **Introduction**
 
In our paper we investigate the methodology of Catoni, Mohr and Weigand (2024) which studies the impact of fiscal centralization on statebuilding in the Holy Roman Empire. Motivated by the literature on fiscal capacity, warfare, and European state formation (e.g., Tilly, 1975, 1990; Besley and Persson, 2009, 2011; Dincecco, 2009, 2015; Gennaioli and Voth, 2015), the authors address the survivorship bias in historical state-building studies by observing all territories rather than only ex post winners such as Prussia or England. To do so, they assemble a novel yearly panel covering 636 territories and 2,382 cities from 1400 to 1789, linking the Deutsches Städtebuch and Köbler (2007) with noble marriage networks, historical records on permanent fiscal administrations ("Chambers"), and Imperial tax registers. Using this dataset, they examine what drives fiscal centralization and shows that quasi-random Imperial war tax levies incentivize Chamber adoption. Then, they focus on how centralization affects state consolidation (territorial survival, size, and compactness), and through which mechanisms these gains materialize, namely higher revenues, fewer city pawns, greater military construction, and more advantageous dynastic marriages. 
 
Our paper aims to test the robustness of the results presented by Cantoni et al. (2024) and focuses on three parts of the methodology.  First, the estimation of historical territorial boundaries by Voronoi polygons raises questions on the use of imputation when historical data is fragmented. Second, we will study how to ensure the robustness of TWFE estimators while the treatment effect is heterogenous. Lastly, we will ask whether the main conclusions rest on a small number of observations, by measuring how much of the data has to be removed before they are overturned (Broderick, Giordano and Meager, 2023).
 
Below we detail our approaches to testing the robustness of the results presented by Cantoni et al. (2024) in regard of these three questions. 
 
 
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
 
 
## 3. **Sensitivity to dropping a small share of the data**
 
The third part of our work asks whether the main conclusions of Cantoni et al. (2024) depend on a small group of observations, in the sense that removing a handful of territories or events from the sample would be enough to change the sign or the significance of the estimated effects.
 
To answer it, we use the methodology developed by Broderick, Giordano and Meager (2023). Their approach starts by computing the influence score of each observation, which measures how strongly it pulls the estimated coefficient in one direction or the other. We then rank the observations and remove them one after another, starting with those that support the paper's conclusion most strongly, until the conclusion changes, meaning that the coefficient changes sign, loses its statistical significance, or becomes significant in the opposite direction. The share of the sample removed at that point tells us how much of the data the conclusion rests on, and Broderick et al. treat a conclusion that changes after removing less than one percent of the observations as fragile. All influence scores come from a single estimation through a first-order approximation, and we re-estimate the model on the reduced sample to confirm that the conclusion indeed changes.
 
The main claims of the paper, namely that territories with a Chamber were less likely to disappear, grew larger and became more compact, rest on a panel of 102,825 territory-years in which the treatment comes from only 39 territories, and in which outcomes such as vanishing by sale occur in about 0.06% of territory-years. The authors show that their results hold when they remove one territory at a time, and we want to check whether a few territories removed together are enough to change them.
 
We will apply the test to the effects on survival through conflict and sale (Table II), to the effects on size and compactness (Tables III and IV), and to the mechanism estimates that lie closest to the significance threshold, such as pawning, military construction and marriages, and we will also apply it in the opposite direction to the extinction placebo by asking how much data must be removed for it to become significant. In each case we remove data at two levels, first single territory-years and then whole territories, by adding up the influence scores of all observations that belong to the same territory. For compactness, we will also look at where the most influential cities are located, to see whether they cluster on coasts or at the edge of the study area, where the Voronoi polygons discussed in Part 1 are least reliable.
 
We will implement the analysis in R, estimating the two-way fixed effects models with the `fixest` package and computing the influence scores with `zaminfluence`, the package released by Broderick et al., before refitting each model on the reduced sample. The results will be presented in a table reporting, for each estimate, the original coefficient, the targeted change, the coefficient after removal and the share of data removed, together with a figure showing which territories drive which results.
 
 
# **References**
 
Besley, T., & Persson, T. (2009). The Origins of State Capacity: Property Rights, Taxation, and Politics. *American Economic Review*, 99(4), 1218–1244.\
Besley, T., & Persson, T. (2011). *Pillars of Prosperity: The Political Economics of Development Clusters*. Princeton: Princeton University Press.\
Broderick, T., Giordano, R., & Meager, R. (2023). An Automatic Finite-Sample Robustness Metric: When Can Dropping a Little Data Make a Big Difference? *arXiv preprint* arXiv:2011.14999.\
Callaway, B., & Sant’Anna, P. H. C. (2021). Difference-in-Differences with Multiple Time Periods. *Journal of Econometrics*, 225(2), 200–230.\
Cantoni, D., Mohr, C., & Weigand, M. (2024). The Rise of Fiscal Capacity: Administration and State Consolidation in the Holy Roman Empire. *Econometrica*, 92(5), 1439–1472. https://doi.org/10.3982/ECTA20612\
de Chaisemartin, C., & D’Haultfœuille, X. (2020). Two-Way Fixed Effects Estimators With Heterogeneous Treatment Effects. *American Economic Review*, 110(9), 2964–2996.\
de Chaisemartin, C., & D’Haultfœuille, X. (2024). Difference-in-Differences Estimators of Intertemporal Treatment Effects. *Review of Economics and Statistics* (forthcoming).\
Dincecco, M. (2009). Fiscal Centralization, Limited Government, and Public Revenues in Europe, 1650–1913. *Journal of Economic History*, 69(1), 48–101.\
Dincecco, M. (2015). The Rise of Effective States in Europe. *Journal of Economic History*, 75(3), 901–918.\
Gennaioli, N., & Voth, H.-J. (2015). State Capacity and Military Conflict. *Review of Economic Studies*, 82(4), 1409–1448.\
Herzog, I. (2022). “Computational approaches towards the understanding of past boundaries: A case study based on archaeological and historical data in a hilly region in Germany.” *it – Information Technology* 64(6): 261–283. DOI: 10.1515/itit-2022-0010\
Keyser, E., Johanek, P., Engel, E., & Stoob, H. (Eds.) (1939–2003). *Deutsches Städtebuch: Handbuch städtischer Geschichte*. Stuttgart: Kohlhammer.\
Köbler, G. (2007). *Historisches Lexikon der deutschen Länder: Die deutschen Territorien vom Mittelalter zur Gegenwart*. München: C.H. Beck.\
Sun, L., & Abraham, S. (2021). Estimating Dynamic Treatment Effects in Event Studies With Heterogeneous Treatment Effects. *Journal of Econometrics*, 225(2), 175–199.\
Tilly, C. (1975). Reflections on the History of European State-Making. In C. Tilly (Ed.), *The Formation of National States in Western Europe* (pp. 3–83). Princeton: Princeton University Press.\
Tilly, C. (1990). *Coercion, Capital, and European States, AD 990–1990*. Oxford: Blackwell.\
Wilebore, B., & Coomes, D. (2017). “Combining spatial data with survey data improves predictions of boundaries between settlements.” *Applied Geography* 77: 1–7. DOI: 10.1016/j.apgeog.2016.09.007
