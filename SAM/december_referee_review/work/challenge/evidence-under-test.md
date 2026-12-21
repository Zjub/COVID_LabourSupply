# Evidence under test

Built by `build_challenge_packet.py` from the files on disk. Full findings are in the reports named; open them.

## 1. Claim-ledger rows, verbatim (analysis/claims/claim-ledger.csv)

```csv
claim_id,claim,page,centrality,holds,ground,kernel,not_established,strongest_defence,defence_tested,status,evidence
CL01,"Job finding declined relatively in the selected comparison","1;17;30",headline,holds,none,"−1.71 pp average and −1.69 pp full-window break; both descriptive comparisons","Independent validation or causal precision is not implied","Reproduction and window sensitivity",yes,settled,"work/logs/empirical_review.log"
CL02,"Separation rose relatively but magnitude is less stable","1;18–19;30;34–35",headline,holds,none,"+3.72 pp baseline and +2.60 pp with the first JobKeeper phase separated","A stable causal magnitude or worker-initiated quit effect","The direction survives end-date and weighting changes",yes,settled,"work/logs/empirical_review.log"
CL03,"Evidence is more supportive of a Supplement-related job-finding decline","1;43–44",headline,narrower,reach,"A reasonable relative interpretation: consistent with a benefit response and harder for shared work costs to reproduce under the model","The design does not establish a benefit-only effect in a predetermined population","Contemporaneous non-recipient comparison and time break have reassuring point estimates but share limitations",yes,settled,"review/paper-REPORT.md;work/logs/empirical_review.log"
CL04,"A 19.7%-of-wages differential is needed in the stated scenario","1;41;44",headline,holds,none,"Numerical threshold for the stated point target and fixed reference setting","Not a data-identified threshold or lower bound across fitting settings","Transparent conditional assumption replicated with original solver",yes,settled,"work/logs/model_threshold_audit.log"
CL05,"Infection risk alone is unlikely to explain a differential this large","Current abstract;42–44",headline,narrower,reach,"Qualitative plausibility judgment based on suggestive external evidence","External occupational benchmarks do not bound the matched-country composite wedge or identify the actual infection-risk differential","Early Australian risk context and overseas occupational-risk benchmarks",partial,settled,"work/logs/model_threshold_audit.log;review/code-and-data-REPORT.md"
CL06,"Common work costs can explain separation under some calibrations","40–41;72–74",supporting,holds,none,"Some calibrations reproduce the average gap; the simulated path misses the observed decline","An explanation of the observed temporal pattern","Held-out outcomes and weekly timing in the appendix",yes,settled,"work/logs/model_predictions.log;work/logs/model_timing.log"
CL07,"Matched non-recipient and 2022 estimates are small and imprecise","1;32;59",supporting,holds,none,"Several small point estimates relative to printed IID SE; nominal conclusions depend on error model","Equivalence or ruling out a recipient-specific shock","Contemporaneous comparison is portable only under a shared-confounding assumption",yes,settled,"work/logs/empirical_review.log"
CL08,"Subgroup patterns identify mechanisms or group differences","25–29",supporting,not established,reach,"Subgroup point estimates describe selected comparisons","Gradient or causal heterogeneity without direct contrasts and aligned exposure","Visible income instability is already acknowledged",partial,untested,"review/paper-REPORT.md"
CL09,"September and regional comparisons are sensitivity context","22;53–59",peripheral,narrower,error,"Descriptive changes under the verified June split and after September implementation","Body table's July-impact label does not describe its cutoff; neither is a clean policy experiment","Appendix correctly verifies cutoff and separates announcement from implementation",yes,settled,"figure_refresh/cleared_appendix_regional.csv;review/paper-REPORT.md"
```

## 2. Findings in the stage and module reports

### review/paper-REPORT.md

- review/paper-REPORT.md:9 — P1. The controlled comparison does not fix eligibility and cohort selection
  - bears on: causal interpretation of job finding and separation
  - evidence: Data and Empirical Methodology; December PDF pp. 11–16, 19–20, 61–63
- review/paper-REPORT.md:15 — P2. Heterogeneity prose outstrips the subgroup designs
  - bears on: family, income, and geographic mechanisms
  - evidence: Tables 7–9, December PDF pp. 25 and 27; current Empirical results
- review/paper-REPORT.md:21 — P3. The June regional split is now identified in the appendix, but not clearly labelled in the body
  - bears on: separating benefit rates from mutual obligations
  - evidence: Table 6, December PDF p. 22; Table A3; current Empirical results
- review/paper-REPORT.md:27 — P4. Preserved signs and sources of uncertainty
  - bears on: empirical robustness and the conditional numerical model result
  - evidence: Tables 3–4 and 10–12, pp. 17–19, 30–35, 40–43; Tables A2 and A8–A9, pp. 53 and 72–73

### review/code-and-data-REPORT.md

- review/code-and-data-REPORT.md:9 — C1. The headline weekly comparisons reproduce, but inference is not at a replicated-policy level
  - bears on: job finding and separation
  - evidence: work/scripts/empirical_review.R, work/logs/empirical_review.log, Tables 3–4
- review/code-and-data-REPORT.md:15 — C2. Timing windows separate job finding and separation, but the exact discontinuity depends on fit window
  - bears on: timing and robustness
  - evidence: work/logs/empirical_review.log; December PDF p. 30
- review/code-and-data-REPORT.md:21 — C3. A one-scenario tipping point is not a lower bound
  - bears on: model attribution and plausibility
  - evidence: work/logs/model_threshold_audit.log, model_predictions.log, model_equivalence.log and model_timing.log; Tables 12 and A8–A9

### review/claims-REPORT.md

- review/claims-REPORT.md:9 — L1. Compositional selection remains upstream of both estimators
  - bears on: Supplement attribution
  - evidence: December PDF pp. 11–16, 19–20, 30; empirical diagnostics report
- review/claims-REPORT.md:15 — L2. The placebo is most useful against shared confounding
  - bears on: competing mechanisms and exclusion
  - evidence: December PDF pp. 32–33, 43, 59; work/logs/empirical_review.log
- review/claims-REPORT.md:21 — L3. A verified model inequality is not a quantified empirical exclusion
  - bears on: wage-equivalent work-cost threshold
  - evidence: work/logs/model_threshold_audit.log and model_equivalence.log; December PDF pp. 40–43

### analysis/code-and-data/empirical-diagnostics-REPORT.md

- analysis/code-and-data/empirical-diagnostics-REPORT.md:9 — The headline estimates reproduce as selected-sample weekly contrasts
  - bears on: job finding and separation in the matched panels
  - evidence: work/scripts/empirical_review.R; work/logs/empirical_review.log; work/results/empirical_review.csv; current Tables 3–4 (December export pp. 17–18)
- analysis/code-and-data/empirical-diagnostics-REPORT.md:16 — Conditioning on 2020 outcomes is the deciding identification issue
  - bears on: interpreting gaps as Supplement effects
  - evidence: Data section, December export pp. 10–13; Methods pp. 14–16; analysis code works on already selected weekly flows
- analysis/code-and-data/empirical-diagnostics-REPORT.md:23 — A coincident differential shock is not a pre-trend
  - bears on: identifying the job-finding decline
  - evidence: same log; Table 10 and regional/timing appendix
- analysis/code-and-data/empirical-diagnostics-REPORT.md:30 — The RDD is a timing comparison; its short-window estimates are imprecise
  - bears on: claiming independent confirmation based on the close JFR DiD and full-window jump
  - evidence: Figures 10–11 and surrounding prose (December export pp. 30–31); work/results/empirical_review.csv
- analysis/code-and-data/empirical-diagnostics-REPORT.md:37 — JobKeeper and placebo interpretations stand only at a qualified level
  - bears on: differing stability of the two outcomes; value of placebo evidence
  - evidence: JobKeeper results (December export pp. 34–35); placebo tables (pp. 32, 59); same log

### analysis/code-and-data/quantitative-model-diagnostics-REPORT.md

- analysis/code-and-data/quantitative-model-diagnostics-REPORT.md:9 — QM1. Threshold reproduced; economically meaningful but conditional, not an identified bound
  - bears on: headline 19.7%-of-wage threshold and the causal interpretation of the finding gap.
  - evidence: December paper Table 12 / §7.2 (19 December PDF pp. 39–41); `work/scripts/model_threshold_audit.jl`; `work/logs/model_threshold_audit.log`.
- analysis/code-and-data/quantitative-model-diagnostics-REPORT.md:17 — QM2. Genuine holdout shows a narrow fit and a timing failure for separation under both stories
  - bears on: model corroboration and interpretation of separation.
  - evidence: Appendix Tables A8–A9 (PDF pp. 72–73), checked visually; `work/results/model/prediction_checks_cross_outcome.csv`, `work/results/model/prediction_checks_timing.csv`; `work/logs/model_predictions.log`, `work/logs/model_timing.log`.
- analysis/code-and-data/quantitative-model-diagnostics-REPORT.md:25 — QM3. The model cannot separate an equivalently timed recipient shock from benefits
  - bears on: structural attribution to the Supplement.
  - evidence: §7.1 and appendix payoff equations; unchanged `model16_sensitivity/check_policy_equivalence.jl`; `work/logs/model_equivalence.log`.

### analysis/code-and-data/whimsical-assumptions-diagnostics-REPORT.md

- analysis/code-and-data/whimsical-assumptions-diagnostics-REPORT.md:9 — WA1. Suggestive against infection-only, not a bound on the relevant differential
- analysis/code-and-data/whimsical-assumptions-diagnostics-REPORT.md:19 — WA2. Policy closure and group-cost premise

## 3. Calculations the review built itself

| id | family | spec | variant_of | artifact | patch | moments | state | validity |
|---|---|---|---|---|---|---|---|---|
| E2 | robustness | End dates and JobKeeper phase |  | work/logs/empirical_review.log |  | work/results/empirical_moments.json | done | clean |
| E3 | rdd | Published and 28-day windows |  | work/logs/empirical_review.log |  | work/results/empirical_moments.json | done | clean |
| E4 | placebo | Original cell fit and paired time series |  | work/logs/empirical_review.log |  | work/results/empirical_moments.json | done | clean |

## 4. Chain map (analysis/claims/chain-map.md)

### Chain findings

- analysis/claims/chain-map.md:28 — CH1. Stable selected-sample gaps do not establish common untreated membership or trends
  - bears on: interpreting job finding and separation as effects of the Supplement.
  - evidence: December PDF Data and Methods pp. 10–16, Tables 3–4, predetermined cohort placeholders; empirical-diagnostics-REPORT.md.
- analysis/claims/chain-map.md:34 — CH2. A calibrated tipping point and an occupational-risk benchmark measure different objects
  - bears on: using the complementarity between the empirical contrasts and structural model to establish a benefit mechanism.
  - evidence: Table 12 and Tables A8–A9; quantitative-model-diagnostics-REPORT.md; whimsical-assumptions-diagnostics-REPORT.md.

### Joined-up chain assessment (verbatim)

The policy institution and the reproduced recipient–NZ comparison connect descriptively. The inference from that comparison to a separate benefit effect is open because group selection, weekly risk sets and counterfactual trends are not secured at the assignment margin. The empirical target connects exactly to the model's conditional exercise, but the model-to-world plausibility link is descriptive and does not identify the relevant between-group cost. The main result that travels through the full reviewed chain is the selected-sample decline in job finding and the size of a potential alternative under stated assumptions, not a uniquely identified effect of the Supplement.

Open `analysis/claims/chain-map.md` for the full causal chain and joint-by-joint table.
