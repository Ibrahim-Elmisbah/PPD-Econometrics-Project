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

\paragraph{Example on how negative weights may occur}

A standard Two-Way Fixed Effects (TWFE) regression can be understood as a weighted average of many simple $2 \times 2$ Difference-in-Differences (DiD) comparisons. Negative weights arise because, in some of those comparisons, the regression uses an \emph{already-treated} group as the ``control'' group. When it subtracts the control group's outcome evolution, it inadvertently subtracts the change in that group's own treatment effect.
Consider two groups (Group $0$ and Group $1$) observed over three periods ($t \in \{0, 1, 2\}$) with staggered adoption (de Chaisemartin \& D'Haultf\oe uille, 2020):
\begin{itemize}
    \item \textbf{Group $1$ (Early Adopter):} Untreated in period $0$, then treated in periods $1$ and $2$ ($D_{1,0}=0, D_{1,1}=1, D_{1,2}=1$).
    \item \textbf{Group $0$ (Late Adopter):} Untreated in periods $0$ and $1$, then treated in period $2$ ($D_{0,0}=0, D_{0,1}=0, D_{0,2}=1$).
\end{itemize}

Under parallel trends, the TWFE estimator $\beta_{fe}$ is the average of two $2 \times 2$ DiD comparisons:
\\[
\beta_{fe} = \frac{DID_1 + DID_2}{2}.
\\]
\begin{enumerate}
    \item \textbf{$DID_1$ (Period $0 \to 1$, ``clean'' comparison):} Group $1$ switches from $0$ to $1$, while Group $0$ remains untreated in both periods. This cleanly identifies Group $1$'s treatment effect in period $1$:
    \\[
    DID_1 = \Delta_{1,1}.
    \\]
    \item \textbf{$DID_2$ (Period $1 \to 2$, ``forbidden'' comparison):} Group $0$ switches from $0$ to $1$, while Group $1$ is already treated in both periods. Because Group $1$'s treatment status does not change between $t=1$ and $t=2$, TWFE treats Group $1$ as the control group and subtracts its outcome trend. However, Group $1$'s trend includes the evolution of its own treatment effect, $(\Delta_{1,2} - \Delta_{1,1})$:
    \\[
    DID_2 = \Delta_{0,2} - (\Delta_{1,2} - \Delta_{1,1}).
    \\]
\end{enumerate}

Averaging $DID_1$ and $DID_2$ yields:
\\[
\beta_{fe} = \frac{1}{2}\Delta_{0,2} + \Delta_{1,1} - \frac{1}{2}\Delta_{1,2}.
\\]
Here, Group $1$'s period-2 treatment effect $\Delta_{1,2}$ enters with a \textbf{negative weight} of $-\frac{1}{2}$ because Group $1$ served as a control while already treated. (Equivalently, in linear projection terms, TWFE predicts a treatment probability greater than $1$ for Group $1$ in period $2$, producing a negative regression residual.)

\paragraph{Why Heterogeneity Causes Bias and Sign Reversal.}
If the treatment effect is constant across groups and time ($\Delta_{1,1} = \Delta_{1,2} = \Delta_{0,2} = \Delta$), the negative weight cancels out harmlessly because the weights sum to $1$:
\\[
\beta_{fe} = \frac{1}{2}\Delta + \Delta - \frac{1}{2}\Delta = \Delta.
\\]
However, if treatment effects grow over time---for instance, $\Delta_{1,1} = 1$ and $\Delta_{0,2} = 1$, while Group $1$'s effect grows to $\Delta_{1,2} = 4$ in its second period of treatment---then:
\\[
\beta_{fe} = \frac{1}{2}(1) + 1 - \frac{1}{2}(4) = -0.5.
\\]
Even though every group-period cell has a strictly positive treatment effect, $\beta_{fe}$ becomes negative.


The DiD methodology may use units treated in earlier periods as controls, leading to negative weights. These may bias or even flip the sign of the estimate when the treatment effect is heterogenous. 

In 2020, De Chaisemartin diagnoses this problem and propose to compute he exact weights attached to $\beta_{fe}$, check how many are negative, and compute $\sigma_{fe}$—the minimum standard deviation of treatment effects across cells required for $\beta_{fe}$ to have the opposite sign of the true average effect. They suggest an alternative estimator, under binary and absorbing treatment. However, when the treatment effect is dynamic/lagged, the estimator $DID_M$ is unbiased but only estimate the instantaneous effect and misses what happen after.

In 2024, De Chaisemartin generalize to other methodologies, in particular with the event study estimator $DID_\ell$.

**What is already checked in the paper** (Section 5.6 + Appendix D.6)
- compare average of $DID^+_l$ over 20 decades
- report the count and the sum of negative weights for territories and cities

**What we are going to add**

1) implementing the full pipeline of De Chaisemartin (2020) to test if negative weights matter
Using the \texttt{TwoWayFEWeights} package, we will
-  Compute the minimal standard deviation of cell-level treatment effects compatible with $\hat{\beta}_{fe}$ having the opposite sign of the true ATT
-  Regress/correlate the estimated TWFE weights $w_{g,t}$ against predictors of treatment-effect heterogeneity (such as time $t$ and baseline territory size) to test whether negative weights fall disproportionately on cells with larger effects.
-  Compare the fixed-effects estimate $\hat{\beta}_{fe}$ to the first-difference estimate $\hat{\beta}_{fd}$ as a joint test of whether weights are uncorrelated with treatment effects under common trends.

2) Check all of this again for the tables focusing on the intensive-margin (the absence of never-treated controls intensifies negative weighting)

3) Estimate and plot the full horizon-by-horizon event-study path $DID_\ell$ for each decade $\ell \in \{1, \dots, 20\}$ rather than pooling into a single 200-year average, allowing us to inspect short-run versus long-run consolidation effects.

4) Compute the placebo estimators mimicking $DID_\ell$ over $\ell$ pre-switch periods (via the \texttt{placebo} option) to formally test the parallel-trends assumption over the exact horizons required for unbiased estimation.

5) Compare the $DID_\ell$ event-study path against Sun \& Abraham (2021) (cited in Section 5.6 but not reported) and Callaway \& Sant'Anna (2021) estimators.

---

## Template: [Method name]
- **Key reference(s):**
- **What it does / identifying assumptions:**
- **Possible relevance to Cantoni et al. (2024):**
- **R implementation(s):**
- **Data requirements / feasibility:**
- **Open questions:**
- **Notes by:**
