# Chain Map — Labour Market Effects of the COVID Supplement

## Status

INTERIM: matched worker construction and the predetermined-cohort bridge require cleared secure-environment output; no formal assignment-level test of the joint causal claims is available.

## Causal chain

1. **Nationality-based JobSeeker access and announcement → differential prospective benefit exposure.** “The comparison exploits variation in access to the Supplement within Australia during a common national policy episode” (December PDF methods, p. 13). Institutional eligibility is documented, but the observed treated panel consists of eventual Australian recipients, not employed and non-employed workers classified by eligibility or receipt at a pre-announcement index date. Both panels require a 2020 non-employment spell. The underlying spells, timing of take-up and matching covariates cannot be resolved from the cleared weekly cells.
2. **Prospective exposure → relative job finding and separation at the announcement.** The baseline interaction compares changes in matched weekly rates (Tables 3–4, pp. 17–18); the calendar difference in discontinuities estimates a fitted jump in the same weekly gaps (pp. 30–31). Finding counts new payroll entrants relative to an out-of-work stock; separation counts payroll exits relative to an employed stock and does not distinguish quitting from dismissal. The estimates are group-week contrasts in the selected risk sets; a Supplement-specific interpretation requires counterfactual gap stability not supplied by these contrasts alone.
3. **Untreated moments and maintained inputs → model mechanism and counterfactual threshold.** Model 16 asks how large a work-cost difference must be to match the recipient finding gap without the Supplement (pp. 39–41, 69–73). Pre-period/untreated flows fit four common shifters in the sensitivity exercise; the reference separation amplitude inherits information from the full policy-on fit. Common work cost and recipient-specific cost are not directly measured; the latter is varied to match job finding. A fixed-grid holdout without the reference amplitude probes separation out of target.
4. **Conditional counterfactual threshold plus external evidence → plausibility of benefit interpretation.** The 19.7% of wages is an additional recipient cost at a 20% common cost, not an estimate of either group's cost. External results use Australian labour supply in other waves or overseas occupational compensation/job choices (pp. 42–43; current abstract adds a sentence about infection risk). These studies inform scale but do not measure the target recipient–NZ net composite work-cost difference.

## Joint-by-joint alignment

| Joint | Links bridged | Alignment check and numbers | Evidential basis | Verdict | Evidence |
|---|---|---|---|---|---|
| J1 | Link 1 → Link 2 | Eligibility contrast is plausible, but future receipt and future non-employment select the compared risk sets. Matching on observables cannot repair the timing distinction. | descriptive | diverges | Data pp. 10–13; planned cohorts pp. 19–20 and 61–63; empirical diagnostics report |
| J2 | Link 2 → Link 3 | The calibration uses the same selected-sample target. Finding −1.71 pp, separation +3.72 pp; narrower calendar fits need not estimate either average effect. Separation responds differently to April timing. | descriptive | connects | Tables 3–4 and 12; empirical and quantitative-model diagnostics |
| J3 | Link 3 → Link 4 | The 19.7% reference differential reproduces, but approximately 32.7% and 13.4% match the same finding target at 0% and 30% common cost with nearly unchanged untreated fit. Equal benefit and cost shifts at the same timing are equivalent within the model. No external study measures this matched difference. | descriptive | diverges | work/logs/model_threshold_audit.log; work/logs/model_equivalence.log; assumption diagnostics |

## Identifying-margin check

The primary variation is one March 2020 intervention crossed with nationality within a selected matched comparison, not variation across independent policy episodes or predetermined receipt cohorts. Both outcomes use the same calendar contrast but different weekly risk sets; no cleared data identify which workers appear in those risk sets under both policy states. The interaction accounts for 29.36% of total group-week job-finding variance and 24.79% of separation variance in the descriptive Shapley accounting, not corresponding fractions of a policy effect. Subtracting the separate 2020 non-recipient gap gives −1.60 pp for finding and +4.08 pp for separation; it additionally requires equal differential counterfactual biases across the two selected panels. The IID 90% non-recipient finding interval includes a change of headline magnitude. Model timing holds the same broad calendar alignment but assumes an episode rather than claimant-specific access or payment paths. The simulated separation jump does not move when two initial weeks are omitted; the empirical fit does. No direct policy-assignment test, equivalence at the deciding inference level or structural confidence set is reported here.

## Findings

### CH1. Stable selected-sample gaps do not establish common untreated membership or trends
bears on: interpreting job finding and separation as effects of the Supplement.
evidence: December PDF Data and Methods pp. 10–16, Tables 3–4, predetermined cohort placeholders; empirical-diagnostics-REPORT.md.

The country-gap arithmetic survives; the join to a policy effect for predetermined workers is untested. Neither a contemporaneous selected non-recipient comparison nor a seasonal comparison in 2022 covers a shock specific to the recipients selected in March 2020. Selection, different pandemic responses and other contemporaneous policy exposure remain possible explanations, not established causes.

### CH2. A calibrated tipping point and an occupational-risk benchmark measure different objects
bears on: using the complementarity between the empirical contrasts and structural model to establish a benefit mechanism.
evidence: Table 12 and Tables A8–A9; quantitative-model-diagnostics-REPORT.md; whimsical-assumptions-diagnostics-REPORT.md.

The model quantifies a conditional joint mechanical test and its timing limitation. It does not identify the relevant shocks independently; the same surplus and timing can generate the same paths. The cited external evidence makes infection risk alone an economically demanding explanation without bounding a composite differential or validating the calibrated common cost. This is not evidence that such a recipient-specific disturbance occurred.

## Joined-up chain assessment

The policy institution and the reproduced recipient–NZ comparison connect descriptively. The inference from that comparison to a separate benefit effect is open because group selection, weekly risk sets and counterfactual trends are not secured at the assignment margin. The empirical target connects exactly to the model's conditional exercise, but the model-to-world plausibility link is descriptive and does not identify the relevant between-group cost. The main result that travels through the full reviewed chain is the selected-sample decline in job finding and the size of a potential alternative under stated assumptions, not a uniquely identified effect of the Supplement.
