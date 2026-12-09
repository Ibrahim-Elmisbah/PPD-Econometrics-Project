# Methods notes

Notes on econometric methods we investigate. One section per method: what it does, its
assumptions, how it could apply to the paper, available R implementations, and open questions.
Being listed here does **not** mean we will use it — record the final choice in
`admin/meeting_notes.md`.

---

## Template: [DiD]
- **Key reference(s):** Clément de Chaise-Martin
- **What it does / identifying assumptions:**
- **Possible relevance to Cantoni et al. (2024):**
- **R implementation(s):**
- **Data requirements / feasibility:**
- **Open questions:**
- **Notes by:** Callista

### Vocabulary
  
Binary treatment (vs. continuous, discrete): the treatment variable $D_{g,t} \in \{0;1\}$. Here, a territory either has a chamber (1) or does not (0).

Absorbing / Staggered treatment: Every unit starts untreated, and once a unit adopts the treatment at some date $F_g$, it stays treated forever ($D_{g,t} = \mathbf{1}\{t \ge F_g\}$).

Static treatment effect (vs. dynamic / intertemporal): Only today's treatment $D_{g,t}$ affects today's outcome $Y_{g,t}$; past treatment status has no lingering effect.

### Methodology employed by Cantoni et al.

Goal: estimate the impact of fiscal consolidation (getting a chamber) on state consolidation (compactness, superficy, survival). 

Model (2): $Vanish_{j,t} = β_1 Treated_{j,t} + β_2 Treated_{j,t} × DecadesTreated_{j,t} + α_j + α_t +ε_{j,t}$
Linear probability model with year and territory fixed-effects. Separating vanishing because of conflict, purchased, and lineage extinction. This is actually a TWFE DiD setting: we compare the outcome after and before treatment, before being Vanish = 0

Model (3): $Vanish_{j,t} = \sum_{\tau=1}^{10} \beta_\tau \text{Treated}_{j,t} \times \text{RelativeDecade}_\tau(j,t) + \alpha_j + \alpha_t + \varepsilon_{j,t}$ 
?? I am a little confused, other version of TWFE DiD

Model (4): $Size_{j,t} = β_1 Treated_{j,t} + β_2 Treated_{j,t} × DecadesTreated_{j,t} + α_j + α_t +ε_{j,t}$

Model (5): $Compactness_{j,t} = β_1 Treated_{j,t} + β_2 Treated_{j,t} × DecadesTreated_{j,t} + α_j + α_t +ε_{j,t}$, $Compactness_{i,t} = β_1 Treated_{j,t} + β_2 Treated_{j,t} × DecadesTreated_{j,t} + \alpha_i + α_j + α_t +ε_{i,j,t}$
With two different measures of compactness, at the city level and at the territory level

Robustness to confounding factors? 
- time + city fixed effect vs. ommited var
- the event-study analyses show that the introduction of a Chamber represents a distinct break from the periods preceding it. This absence of im
mediate pretrends speaks against territories embarking on paths of successful expansion and consolidation before reforming their fiscal institutions.
- check for other confounding reforms happening at the same time
- intensive margin analysis (reduce the sample to eventually treated) against spillover / SUTVA

### Concerns

Heterogenous treatment effect --> negative weight

The analysis on the intensive margin makes the TWFE staggered-adoption problem sharper: When you drop all never-treated units so that every territory in the sample is eventually treated, there are no permanent "clean" controls left in later decades—which is the exact setting where TWFE negative weights become most severe as the share of treated units approaches 1.

---

## Template: [Method name]
- **Key reference(s):**
- **What it does / identifying assumptions:**
- **Possible relevance to Cantoni et al. (2024):**
- **R implementation(s):**
- **Data requirements / feasibility:**
- **Open questions:**
- **Notes by:**
