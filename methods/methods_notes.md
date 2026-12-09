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
Linear probability model with year and territory fixed-effects. 

---

## Template: [Method name]
- **Key reference(s):**
- **What it does / identifying assumptions:**
- **Possible relevance to Cantoni et al. (2024):**
- **R implementation(s):**
- **Data requirements / feasibility:**
- **Open questions:**
- **Notes by:**
