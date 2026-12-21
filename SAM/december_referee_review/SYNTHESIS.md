# Synthesis — Clarke, Nolan and Vergili (2026), “Labour Market Effects of the COVID Supplement”

## Status

INTERIM for the full review suite: worker-level matching, risk-set construction and the proposed predetermined-cohort estimates could not be verified from cleared files; not every subgroup or model variant was independently rebuilt. Replication: OPEN. Deposit: partial, consisting of cleared aggregates and model and analysis code. Current December TeX is the version reviewed; page numbers refer to the 19 December local export where exhibits agree.

## What the paper establishes and what it does not

The clearest result is a decline in weekly job finding for Australian JobSeeker recipients relative to their matched New Zealand comparison in the selected sample. The average gap changes by **−1.71 percentage points** after the announcement. The full-window fitted announcement break is **−1.69 points**. Both estimates reproduce, and the average change is stable across the end dates and weighting variants. These are different summaries of the same weekly data, not independent evidence of a policy effect. In a narrower 28-day window on each side, the fitted job-finding break is **−1.02 points** with an IID standard error of **1.39 points**. That is less precise, not a rebuttal of the full-window estimate.

The average separation gap rises **3.72 points**, or **2.60 points** when the first JobKeeper phase is distinguished. The corresponding job-finding estimate barely moves, from **−1.71 to −1.72 points**. This is good descriptive evidence for treating the two outcomes differently, not a causal decomposition of JobKeeper and the Supplement. Subtracting the contemporaneous non-recipient gap leaves **−1.60 points** for job finding and **+4.08 points** for separation. That is reassuring as a check on shared shocks, but a causal reading would require comparable differential confounding across differently selected panels. The placebo does not rule out shocks specific to recipients, and a 2022 placebo does not recreate the early pandemic.

The central identification issue is the step from institutional eligibility to the people actually compared. The design uses a real difference in eligibility, but it conditions on a four-week spell out of work during 2020 and classifies Australian recipients by receipt at any time that year. A later payroll exit can qualify someone for the sample, and a later claim can assign them to the recipient group. The Data section and conclusion acknowledge this; “selected study sample” in the abstract does not convey that the selection can occur after the announcement. The evidence does not show that selection biased the estimate in a particular direction. It does not identify a benefit-only effect for a group defined before the policy. Matching, shorter calendar windows, and a covariance correction do not resolve this. There is only one policy date, so even narrow weekly-gap standard errors do not capture uncertainty about coincident differential shocks.

Model 16 quantifies a specific alternative rather than identifying the benefit effect. At a common work-cost increase of **20% of wages**, the reference model needs an additional recipient–NZ work-cost differential of **19.7% of wages** to match the **−1.71-point** finding estimate with the Supplement off. This is the incremental difference between groups, not the total cost for either group. The corresponding thresholds at **0% and 30%** common cost are **32.7% and 13.4%**, with virtually unchanged fit to untreated outcomes. At the 20% reference setting, the same wedge predicts a **13.46-point** separation gap, versus **3.72** observed. Both benefit-on and benefit-off exercises can approximate the average gaps under some settings, but the model does not reproduce the observed separation peak and decline. Equal-sized benefit and recipient-cost shocks with identical timing are observationally equivalent within the model.

It is reasonable to judge that a differential this large is difficult to explain by infection risks alone. External studies give an order of magnitude, not an estimate or bound on the composite difference between the matched groups. My recommendation is to keep job finding as the headline *selected-sample contrast*, keep separation as the more specification-sensitive finding, and retain the model as a conditional stress test. The next investment should be in the pre-announcement cohorts, not a larger search model.

## Design-level findings

### D1. Eligibility does not define the compared groups before treatment
bears on: relative job finding, separation and Supplement attribution.

evidence: Data/Methods pp. 10–16; Tables 3–5 and 10–11; [empirical diagnostics](analysis/code-and-data/empirical-diagnostics-REPORT.md); [independent reconstruction](work/challenge/rerun-check.md).

The selected association was tested directly on cleared cells. The causal bridge is descriptive only. Holding the same matched people across time is not equivalent to defining the study group before the announcement. Prioritise an out-of-work cohort with incumbent receipt and matched NZ comparators under the same baseline risk-set rules. For separation, a fixed employed cohort should use predetermined potential access, not future claiming, and retain workers who never leave payroll. Report both sample-construction timing and differences in population/horizons rather than treating any gap between the resulting estimates as pure selection bias.

### D2. Structural replication does not identify the cost from the data
bears on: the work-cost threshold and the interpretation of separation.

evidence: Table 12 and Tables A8–A9; [model audit](analysis/code-and-data/quantitative-model-diagnostics-REPORT.md); [assumptions audit](analysis/code-and-data/whimsical-assumptions-diagnostics-REPORT.md); [independent reconstruction](work/challenge/rerun-check.md).

Exact simulations and independent threshold inversion support the model arithmetic. The external plausibility bridge is qualitative and the separation dynamics fail the untargeted timing comparison. Lead with the reference threshold and the range and joint predictions across assumptions; the independently fixed amplitude grid is especially useful because the reference amplitude inherits information from the policy-on full fit. A threshold from a single target is not a statistical interval or empirical lower bound. Display a reduced-form sensitivity to a coincident differential shift alongside the structural exercise if space permits. Do not broaden the model simply to fit the timing of separation.

## Estimator table

| Result | Estimator | Inference basis | What survives |
|---|---|---|---|
| Job finding −1.71 pp; separation +3.72 pp | Equal-weight nationality × post DiD on 48 cells | Cell IID and paired-gap HAC are model-dependent; no independent policy assignments or measured coincident shocks | Selected-sample association |
| Job finding −1.69 pp; separation +5.06 pp | Difference in discontinuities in weekly time | Sparse and window-dependent; no local randomization of the calendar | Descriptive fitted breaks |
| Separation +2.60 pp | DiD with separately interacted first JobKeeper phase | Timing contrast, not individual exposure to JobKeeper | Sensitivity of average gap |
| Cost differential 19.7% of wages | Inversion of calibrated response, 20% common cost | Verified solver value, no confidence set or direct cost measure | Conditional numerical magnitude |

## Data integrity

Rung 2 for the independently verified June-versus-July regional label error, not a headline-data error. Cleared aggregates support arithmetic and timing reconstruction, not worker-level lineage, spell ascertainment, covariate timing or match quality. No evidence of higher-rung defects in the tested scope. Restricted access is a verification limit, not adverse evidence.

## Findings

### F1. The pre-announcement cohorts are the main outstanding evidence
evidence: planned Table 5 and cohort appendix; [chain map](analysis/claims/chain-map.md).

Report these first, then show how much coincident differential change would be needed to account for the job-finding gap and explain why any chosen sensitivity range is relevant. Calendar permutations and short pre-trend tests cannot stand in for assignment variation. Keep the 2022 and September exercises in their descriptive role.

### F2. Subgroup results do not identify a mechanism gradient
evidence: Tables 7–9, pp. 25–29; [paper audit](review/paper-REPORT.md).

The source correctly reports the income ordering, but the discussion emphasising a more pronounced low-income response does not follow from these cells. Direct differences need joint covariance and predetermined exposure. Household income, own wages and the replacement rate are distinct. Differences in significance across groups are not evidence of different effects.

### F3. The regional label and plot should use the verified split
evidence: Table 6 and Appendix Table A3; [independent challenge](review/challenge-REPORT.md); figure_refresh/make_figures_new.R.

The June split reproduces Table 6, while the July split does not. The plot uses 25 June for the marker and 23 June for the sample means, assigning the 25 June weekly observation differently from the regression. Align the table and plot; neither cutoff isolates mutual obligations. September implementation was anticipated after the July announcement and does not isolate a second benefit surprise.

### F4. Limits
evidence: [intake](00_INTAKE.md); [empirical diagnostics](analysis/code-and-data/empirical-diagnostics-REPORT.md).

No worker-level construction or pending cohorts were verified; no welfare or aggregate general-equilibrium inference was reviewed. No manuscript files were changed.

## Moves and rulings

The conditional solver result is separated from the empirical plausibility judgment: the numerical result stands under the stated calibration, without warrant for reading it as a lower bound. The placebo claim survives as a statement about point estimates and reported precision, not equivalence. Causal attribution remains qualified, and subgroup mechanisms are not established. The challenge recorded 5 stands and 4 stands with changes; the element table included 3 stands and 3 stands with changes across favourable, adverse and two-sided questions. The independent mechanical reruns support the narrow-window and threshold results. Claim-level rulings are recorded in the ledger.
