# Quantitative model audit — December Model 16

## Status

INTERIM for a full module battery (not all fixed primitives, closure variants or equilibrium branches swept); substantive verification of the requested threshold, held-out moments, dynamics and policy/work-cost equivalence completed from cleared inputs. No manuscript or original solver change.

## Findings

### QM1. Threshold reproduced; economically meaningful but conditional, not an identified bound

bears on: headline 19.7%-of-wage threshold and the causal interpretation of the finding gap.

evidence: December paper Table 12 / §7.2 (19 December PDF pp. 39–41); `work/scripts/model_threshold_audit.jl`; `work/logs/model_threshold_audit.log`.

Reference three-start nuisance refits give 32.66, 26.11, 19.65, 16.49 and 13.39% at common costs 0, 10, 20, 25, 30%; objective is effectively 1.10560824 throughout. At common 20%, matching the −1.71 pp finding contrast implies 13.465 pp separation at the reference amplitude. Both costs are measured relative to weekly model wages; 19.65% is an increment for recipients above a common 20%, not a total cost. This is not a confidence set over common costs or a population threshold. As illustrative target perturbations, at 20% common cost targets −1.69, −1.48, −3.32 and −0.10 pp require additional costs 19.44, 17.22, 37.59 and 0.42%; the last pair approximates naive marginal-IID endpoints, not a structural confidence interval or valid shock-level inference. The first two resemble the alternative published timing summaries but are used only as magnitudes in the structural target map; the RDD and period-average estimands are not interchangeable.

### QM2. Genuine holdout shows a narrow fit and a timing failure for separation under both stories

bears on: model corroboration and interpretation of separation.

evidence: Appendix Tables A8–A9 (PDF pp. 72–73), checked visually; `work/results/model/prediction_checks_cross_outcome.csv`, `work/results/model/prediction_checks_timing.csv`; `work/logs/model_predictions.log`, `work/logs/model_timing.log`.

Author held-out program runs unmodified (16 settings); timing program rerun with only its output location altered to read and write fresh review artifacts. Neither recipient post contrast informs the nuisance fit; the recipient-cost alternative then deliberately uses finding. At 10% common cost and amplitude .15 the policy-on run predicts −1.64 pp finding and +4.58 pp separation; at zero and amplitude .15 the policy-off alternative matches finding and predicts +3.34 pp separation after applying ~34.9% cost. At common 20% and 30%, all four amplitudes overshoot the separation point estimate in both exercises. Treat this as a conditional joint-prediction challenge, not a rejection test. In the illustrative timing settings the observed separation RDD changes from +5.06 to +7.13 pp upon omitting two weeks; simulated breaks do not change. With constant work conditions the separation equation fixes the post path, unlike observed timing. The model usefully reveals this mismatch; it does not explain it as JobKeeper. Appendix comparisons are untargeted features of the same data, not an independent sample. Broad held-out shape verdict: modest finding recovery is also underpredicted.

### QM3. The model cannot separate an equivalently timed recipient shock from benefits

bears on: structural attribution to the Supplement.

evidence: §7.1 and appendix payoff equations; unchanged `model16_sensitivity/check_policy_equivalence.jl`; `work/logs/model_equivalence.log`.

Removing the 28%-of-wage Supplement and adding an equal recipient work cost preserves the flow surplus; with linear payoffs over the tested range and fixed firms' contact conditions, both state values are shifted equally, preserving the value difference and rates. Across the two author reference calibrations, maximum numerical discrepancy in the checked weekly series is below 2e−14. This is a valid model equivalence, not a validation or a fact outside the model. A recipient-only cost leaves the non-recipient contrast unchanged by construction. A fitted NZ-only response can affect both comparisons; the placebos are imprecise and used in fitting. Incorporate literal benefit timing/eligibility if extending the model: it currently models representative prospective exposure aligned to a simulated episode, not claimant-specific administrative timing.

## Parameter and source coverage

Table A6 (reference model input table) distinguishes the fixed discount factor, fixed wage and non-benefit flow, fixed matching elasticity and firm hazard, productivity/vacancy-cost/search-scale normalisations, fixed search curvature and logistic acceptance/separation parameters, and policy benefit ratios. None of the fixed acceptance/continuation settings measures an observed occupational cost difference. Shared pre/post matching shifters, the shared background hazard, and separation base are fitted using the pre and untreated moment blocks in the stress test; reference amplitude inherits information from a policy-on fit to the recipient separation moment; the four-amplitude holdout removes this leakage. No common cost is estimated from those untreated moments, and no institutional group-specific shock is measured. Non-targeted temporal moments show model misfit even where average estimates resemble observed gaps. An independent aggregate general-equilibrium closure validation, population-wide welfare analysis, and confidence sets with a defensible shock design are not possible from the cleared materials tested.
