# Independent challenge — Labour Market Effects of the COVID Supplement

Scope: mechanically assembled evidence-under-test packet, current December Data, Methods, Empirical Results and Structural 16 sources, and visual comparison with the December 19 preliminary export (not a published version). Independent base-R reconstruction uses the untouched project release and direct mean/OLS formulas; see `work/challenge/check_from_release.R` and `work/challenge/challenge-rebuild.log`. This challenge does not certify the other model calculations as independently rebuilt.

## (a) Claim rulings

- CL01 **STANDS**: the selected comparison's −1.71 pp average change and −1.69 pp full-window fitted jump reproduce. The shorter time window does not overturn the signs, nor is the timing exercise independent identification.
- CL02 **STANDS**: +3.72 pp becomes +2.60 pp outside the first JobKeeper phase, independent of any inference convention, and the announcement jump depends on which weeks anchor the two fitted lines. The numerical change is not proof of a causal JobKeeper channel.
- CL03 **STANDS WITH CHANGES**: the descriptive comparative evidence is consistent with a benefit response, not the identification of a benefit-only effect. Selection is acknowledged on p. 11, not a previously concealed defect. Explain that its effect on the magnitude and even direction of causal attribution cannot be signed without worker-level construction or predetermined risk-set estimates.
- CL04 **STANDS WITH CHANGES**: keep the statistic explicitly as the conditional calibration output on p. 41; do not read the exact numerical fit as a small uncertainty set or as a bound. The original solver threshold was not independently rerun by this worker.
- CL05 **STANDS WITH CHANGES**: retain the qualitative argument against infection risk alone and credit the explicit limitations on p. 43. The external occupational-risk measures do not test a composite work-cost differential for this matched sample.
- CL06 **STANDS**: the print explicitly presents some calibrations and a timing miss, not an unconditional separation explanation. The claim is about conditional sufficiency for the average, not confirmation of a mechanism.
- CL07 **STANDS WITH CHANGES**: the reported imprecision is relative to the stated IID model and does not imply negligible confounding. The recipient-minus-non-recipient arithmetic is independently reproducible and does not attenuate the point estimates to zero; it is an additional conditional comparison, not a remedy for endogenous group membership.
- CL08 **STANDS**: subgroup signs/magnitudes are descriptive; separate stars do not establish pairwise differences, and household income does not identify the replacement-rate response. Do not imply the authors report a falling income gradient now; the current text correctly gives the ordering but overinterprets it.
- CL09 **STANDS**: June estimates independently match the existing regional table, whereas a July 21 split does not. The timing distinction survives; September arithmetic not rebuilt here.

## (b) Element decisions

| Element | Direction | Ruling | Evidence | Proposed wording |
|---|---|---|---|---|
| Similar full-window average and fitted break for job finding | Both | STANDS | Independent rebuild log, lines 2–6; p. 30 | Similar magnitudes from different summaries of the same selected series. |
| Short-window result bears on causal interpretation | Against | STANDS WITH CHANGES | Same, four observations on each side | This is a sparse window diagnostic, not an overturning result or a separate identifying design. |
| After first JobKeeper phase the separation gap is smaller | Both | STANDS | Independent rebuild log, lines 7–11 | Timing sensitivity, not an isolated JobKeeper effect. |
| Subtracting the non-recipient change is reassuring | For | STANDS WITH CHANGES | Independent rebuild log, lines 2 and 7 | Supports the sign under shared differential bias; receipt and sample selection remain. |
| July impact label | Against | STANDS | Independent rebuild log, lines 12–17; Table 6 | Mid-year descriptive comparison using weeks strictly after 25 June. |
| 19.7% diagnostic is treated as conditional | Both | STANDS WITH CHANGES | pp. 41–43 and Table A8 p. 72 | Illustrative differential at the stated common cost, target and calibration; not a lower bound. |

## (c) Strongest case in each direction

For the authors, the central descriptive comparison survives both timing summaries and the contemporaneous placebo subtraction. The paper already discloses selection and model equivalence, and Table A8 shows explicitly that both proposed mechanisms can approximate the average contrasts under different assumptions. Against overclaiming, neither independent reconstruction nor a matched placebo can vary the announcement separately from the first pandemic wave or reconstruct the no-Supplement recipient group. A coincident group shock is an untested alternative, not an established explanation. The data do not measure the object needed to exclude it.

## (d) Not rebuilt

No independent reconstruction here of paired HAC, Shapley shares, September changes, the microdata cohort/linkage, full model objective and held-out runs, equilibrium/risk-transfer premises, or subgroup joint inference. Their upstream findings are not reversed. Visual checks used the current export where the printed statements align, not an assertion of exact equivalence between export and source.

## (e) Adverse results in the independent log

Lines 4–6 and 9–11: the shorter time window yields −1.02 pp for job finding and +0.34 pp for separation versus −1.69 and +5.06 pp over the full time-fitting window; omitting the first post fortnight gives −1.48 and +7.13 pp. The alternative windows cannot all be given the same estimand or treated as independent. Lines 12–17: the July regional split yields positive point estimates in both regions versus the June split's near-zero/slightly negative pair; dates must be labelled correctly.

## (f) Not tested

Secure worker-level traces and a valid assignment-level resampling distribution are unavailable. The role of collateral policy changes and individual uptake are not identifiable in the released country-by-week cells.

## (g) Counts

Claim rulings: five stand, four stand with changes, none wrong. Element rulings: three stand, three stand with changes. Independent aggregate reconstruction meets date/sample count alignment, signs/scale, exact published single-point rounding, and symmetric sample restrictions. It does not establish assignment-level inference or reconcile worker-level construction.
