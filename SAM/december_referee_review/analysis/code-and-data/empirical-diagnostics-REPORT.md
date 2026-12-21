# Cleared-data empirical diagnostics

## Status

Core weekly contrasts and selected sensitivity checks were rebuilt. Worker-level timing, matching, joint covariate balance, selection and population transport cannot be reproduced with the cleared cells and remain open. This is not a certification of the linked-data build.

## Findings

### The headline estimates reproduce as selected-sample weekly contrasts

bears on: job finding and separation in the matched panels
evidence: work/scripts/empirical_review.R; work/logs/empirical_review.log; work/results/empirical_review.csv; current Tables 3–4 (December export pp. 17–18)

The 48 group-by-week cells give −1.706 pp job finding (IID SE .819) and +3.723 pp separation (IID SE 1.404). Collapsing to 24 paired weekly gaps gives exactly the same point estimates. End-window variants give −1.59 to −1.93 for job finding and +3.50 to +3.88 for separation. The estimates do not live on the last date or on staggered-adoption weighting. There is one national announcement, one eligible recipient-labelled series and one matched NZ series in this contrast; worker-level exposure/take-up is not recoverable. The Shapley/LMG contributions of the interaction to total variance across the equally weighted weekly cells are 29.36% and 24.79%, respectively; these are descriptive regression allocations, not causal contribution or worker variance shares.

### Conditioning on 2020 outcomes is the deciding identification issue

bears on: interpreting gaps as Supplement effects
evidence: Data section, December export pp. 10–13; Methods pp. 14–16; analysis code works on already selected weekly flows

The draft explicitly discloses selection on a spell out of payroll during 2020 and classifies Australian recipients using receipt at any point in 2020. A new post-announcement separation can cause entry into the analysis sample and a later claim can classify a person as a recipient. This is conditioning on a descendant of labour-market outcomes and potentially on jointly determined access/take-up (selection/collider), not adjustment for baseline covariates. For job finding the post-announcement risk set can also change (entry to unemployment, survival to the four-week definition, receipt timing). The adverse consequence is unresolved identification, not proof of upward or downward bias. Date jackknifes and better covariance estimators cannot fix this. Marginal candidate counts do not reveal which members of the weekly risk sets would have qualified without treatment; no justified selection bound can be computed from them. Prioritize predetermined incumbents and employed workers with rule-based access, retain all baseline risk-set members, and show selected vs predetermined estimates with attrition/payroll coverage provenance. The appendix already plans this; the cells are still unfilled.

### A coincident differential shock is not a pre-trend

bears on: identifying the job-finding decline
evidence: same log; Table 10 and regional/timing appendix

Midpoint placebo in the ten pre weeks gives +0.06 pp JFR (IID SE .58) and +0.42 pp separation (.25). Linear pre-gap slopes are −0.021 and +0.096 pp/week (IID .101/.037). These are short-path diagnostics; an approximate linear trend departure and a new coincident shock are different threats. Daily timing is not observed. The most transparent sensitivity scale is that a −1.71 pp differential change in the counterfactual gap over the analysis period suffices to account for the job-finding coefficient, without asserting that such a shock occurred. Alternative subtraction of the matched 2020 non-recipient gap gives −1.60 pp JFR and +4.08 pp separation; a causal triple difference would additionally require cancellation of the same differential bias across the two distinct, selected panels. No staggered estimator or event-study software solves those issues.

### The RDD is a timing comparison; its short-window estimates are imprecise

bears on: claiming independent confirmation based on the close JFR DiD and full-window jump
evidence: Figures 10–11 and surrounding prose (December export pp. 30–31); work/results/empirical_review.csv

Separate linear calendar fits reproduce −1.69/+5.06 pp and −1.48/+7.13 pp after dropping the first two post weeks. Symmetric uniform 42-day windows without the donut give −1.03/+3.47 pp (descriptive IID SE .87/1.94); at 28 days, −1.02/+.34 pp (SE 1.39/1.31). The 28-day donut JFR extrapolation changes sign with very wide uncertainty, not evidence of a positive jump. The sensitivity says the bracketed global jump is a fragile timing diagnostic, especially for separation. Triangular rdrobust 2.2 MSE/CER diagnostic uses just 4–5 JFR and 6 separation dates and does not confirm sharp continuity-style inference. Dates are fixed weekly calendar points, so testing density manipulation of the calendar is inapplicable; it would not test entry into worker risk sets. No randomized assignment to announcement dates; an arbitrary date permutation is not an exact policy test. Earlier/later window fits don't add independent shocks.

### JobKeeper and placebo interpretations stand only at a qualified level

bears on: differing stability of the two outcomes; value of placebo evidence
evidence: JobKeeper results (December export pp. 34–35); placebo tables (pp. 32, 59); same log

With the paper's first-month date indicator, the remainder-of-post contrasts are −1.72 pp for job finding (instead of −1.71) and +2.60 for separation (instead of +3.72); first-month differential increments are +.04 and +3.14 pp. This is an interacted calendar-window split, neither an individual JobKeeper treatment control nor causal subtraction. The 2020 non-recipient placebo's IID 90% intervals are [−2.33, 2.11] for job finding and [−2.04, +1.33] for separation. The smaller paired-gap HAC standard errors (2020 recipient lags 1/2: .30/.24 for JFR; .66/.73 for separation) reflect using within-date covariance as well as serial correction; they are not assignment-level uncertainty. Some controls that look uninformative under cell IID become nominally nonzero using this diagnostic, including negative 2022 non-recipient JFR, negative 2022 recipient separation, and negative 2020 non-recipient separation. Do not market the placebos as zero or infer a diagnostic failure is causal. The broad placebo cannot rule out shocks specific to recipients; 2022 cannot replicate early-pandemic conditions.

## Inference and scope

Deleting either of the two country arms eliminates identification of the interaction, so an assignment-level CV3 cannot be estimated; a wild bootstrap cannot create more independent policy assignments. Permuting days/nationalities would require an exchangeability law absent here. Weekly paired-gap HAC and IID intervals are transparent model-dependent diagnostics. No support for a design-level equivalence margin or MDE under the actual single-shock assignment, so no equivalence or post-hoc power conclusion. Subgroup differences require direct tests with joint covariance, not comparisons of significance stars; neither the joint covariance nor worker-level observations are available. Usual cross-sectional OVB heuristics do not quantify bias from selection on future outcomes; hypothetical bias shift and direct predetermined comparisons are more informative here.
