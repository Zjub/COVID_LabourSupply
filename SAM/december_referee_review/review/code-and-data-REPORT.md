# Code and data report — Labour Market Effects of the COVID Supplement

## Status

INTERIM for the full suite. The principal comparisons and key model experiments can be checked from cleared cells and author solver files; match construction, subgroup covariance and the pending cohort estimates are not recoverable from those inputs.

## Findings

### C1. The headline weekly comparisons reproduce, but inference is not at a replicated-policy level
bears on: job finding and separation
evidence: work/scripts/empirical_review.R, work/logs/empirical_review.log, Tables 3–4

The signs and magnitudes are robust to ordinary calendar and weighting perturbations. The paired weekly series and original two-cell regression answer different inferential questions when their errors are modelled differently; smaller weekly-gap HAC estimates do not establish the validity of a causal counterfactual. The intervention and pandemic are shared calendar events with only one realised announcement. Two nationality clusters cannot provide a meaningful cluster jackknife or wild-bootstrap/RI substitute for valid assignment variation.

### C2. Timing windows separate job finding and separation, but the exact discontinuity depends on fit window
bears on: timing and robustness
evidence: work/logs/empirical_review.log; December PDF p. 30

The job-finding phase estimates remain similar through and after the first JobKeeper month; separation declines materially. On a narrower time window the estimated jumps are less precise and smaller, so the similar full-window job-finding DiD and RD-DiD are valuable triangulation of the pattern, not independent sharp-RD identification. The post-period may include overlapping programmes and anticipation of payment.

### C3. A one-scenario tipping point is not a lower bound
bears on: model attribution and plausibility
evidence: work/logs/model_threshold_audit.log, model_predictions.log, model_equivalence.log and model_timing.log; Tables 12 and A8–A9

At the paper's reference settings the ~19.7% differential reproduces. Alternative common costs give different thresholds despite essentially the same untreated loss. A modelled policy increase and an equally sized, same-timing recipient cost can be observationally equivalent. The average separation gap can match at some settings, but the timing path cannot match its peak and decay under a constant within-episode separation hazard and work surplus. External sources motivate a qualitative case against infection risk alone, not a bound on the Australian–NZ composite differential.

## Feasibility, data audit and coverage

Internal arithmetic is auditable on the weekly cleared aggregates; raw spells, reconciliations of participant-level denominators, match quality and reweighting cannot be established here. The regional title/cutoff mismatch is documentation of the estimand, not evidence of data misconduct. No evidence above the level of a reproducible documentation/label inconsistency was found in the tested scope. See formula and source-coverage maps.

## Leads

Map the link from agreed descriptive gap to inferred Supplement effect, not only the fitted calibration-to-threshold link. Separate the absence of sufficient evidence for identification from evidence that there was no effect.
