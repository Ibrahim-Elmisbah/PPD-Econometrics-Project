**Introduction**

In our paper we investigate the methodology of Catoni, Mohr and Weigand (2024) which studies the impact of fiscal centralization on statebuilding in the Holy Roman Empire. Our paper focus on three parts of the paper’s methodology: 

- The estimation of historical territorial boundaries by Voronoi polygons  
- \[Ibrahim’s test\]  
- \[Callista’s test\]

Below we detail our approaches to testing and validating these three topics. 

Our paper is motivated by three broad questions. First, when historical data is fragmented to what extent is imputation acceptable? And how credible are these imputations?  Second \[Callista\]. And lastly \[Ibrahim\]. 

1. **Estimating city boundaries by Voronoi polygons**

One aim of the paper is to examine the spatial and territorial consequences of fiscal centralization. In the absence of detailed digital maps for the period, the authors construct Voronoi (Thiessen) polygons around city centre points to approximate territorial boundaries. 

While practically convenient, pure Voronoi polygons have clear limitations. By construction they produce only convex cells, so they cannot capture concave shapes, protrusions, or elongated boundaries typical of real political units. They also treat all centres as equal, ignoring differences in political or economic influence that could allow more powerful cities to control larger areas relative to their neighbours. Empirical studies that compare Voronoi partitions (including weighted and least-cost variants) with known boundaries consistently find only modest correspondence ().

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

