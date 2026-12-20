# Model 16 sensitivity and verification runs

The unchanged Model 16 solver supplies weekly transition probabilities for three groups living in Australia. The run script passes alternative pandemic-period work costs to that solver. The recipient-specific scenario is a stress test of the restriction that makes the non-recipient comparison informative about the recipient comparison. A positive work-cost shift lowers the flow payoff from work for the affected group. The shift is a wage-equivalent composite, with no estimated mapping to risk aversion.

## How to read the outputs

- **tipping_points.csv** reports the nearest-to-zero crossing for each outcome found on the scanned grid, plus the closest simultaneous match to job finding and separation. The joint distance is the Euclidean distance in units of the reported marginal standard errors. It has no formal sampling-distribution interpretation. The JobKeeper-adjusted sensitivity changes the separation target to 2.60 pp and its marginal standard error to 1.00 pp.
- **profiles.csv** reports the entire grid, fitted parameters, pre/post levels, recipient and placebo DiDs, the training objective, convergence and a check for shared parameters near a fitting bound. The range is ±60% of wages. The original NZ calibration bound is approximately ±27.27% of wages. Results outside that bound are extrapolations of the same transition equations.
- **verification.csv** reports full-calibration checks using three solver starting points, Jacobian rank and conditioning, and recovery of pre-period rates with all shocks switched off.
- **full_fit_moments.csv** reports the observed and fitted regression coefficients for the original policy-on calibrations.
- **joint_recipient_exact.csv** reports an exact match to both empirical point estimates after allowing the separation amplitude to adjust. This is a feasibility test. The separation target selects the amplitude in this exercise.

## Fit and counterfactual

The profile holds out the two post-period recipient DiDs. The training objective uses the pre-period coefficients, the post coefficients for both matched NZ samples, and the non-recipient DiDs. Each profile point fits pre/post matching efficiency, the common separation hazard and baseline separation with the search-cost scale fixed at one. Because the separation amplitude is weakly disciplined without recipient post-period outcomes, the reference fixes it at the zero-wedge full-fit value and varies it explicitly. The reference amplitude therefore carries information from the original full calibration. The fixed alternative amplitudes, separation dispersions, search-only specification and shorter shock duration test that dependence. Profile curves represent the best training fit found for each imposed wedge. They do not formally bound the set of fits consistent with sampling uncertainty.

The policy increment is switched off in all profiles, with the baseline benefit retained. The NZ-only and recipient-only profiles vary one wedge at a time. The NZ-only case applies the same response across the two matched NZ measurements. The recipient-only case fixes the NZ-specific shift at zero and illustrates a threat that the non-recipient placebo cannot directly discipline. The placebo bands in the plot are pointwise intervals based on IID standard errors, without adjustment for calendar dependence or joint inference.

## Policy equivalence check

Model 16 uses linear flow utility over the relevant payoff range. Raising the non-employment payoff by an amount reduces the flow surplus of work by that amount. Lowering the employment payoff by the same amount produces the same surplus. In the latter scenario, both state payoffs are lower by a common amount relative to the policy-on scenario during the episode. Their continuation-value difference, acceptance, search and separation probabilities therefore coincide when the timing and all other inputs agree. The check script confirms the equality to within 2e-14 for both full calibrations using the modelled benefit increment of 28% of wages. This check matches the model's fitted paths. The point-estimate tipping exercise instead targets the empirical DiDs.

## Reproduce

Run Julia with `run_sensitivity.jl`. The optional first argument points to `16_three_agent_toy_model.jl`, and the second specifies the output directory. Run `plot_profiles.py` with Python and matplotlib to render the results in the default output directory.

## Held-out outcome and timing checks

From the SAM folder, run `julia --threads=4 model16_sensitivity/run_prediction_checks.jl` and then `Rscript model16_sensitivity/check_prediction_timing.R`. The first script saves `prediction_checks_cross_outcome.csv` and `prediction_checks_model_weeks.csv`; the second uses the cleared weekly series bundled for the paper figures and saves `prediction_checks_timing.csv`.

The four separation amplitudes are fixed without targeting recipient separation. At each common cost, the Supplement-on benchmark targets neither recipient DiD; the Supplement-off benchmark chooses a recipient wedge to match job finding and predicts separation. Both use the same shared parameters within a setting. The timing script aligns event day 7 with the first simulated shock week and reproduces the paper's RDD point estimates on the observed weekly series before applying the same linear fits to simulated rates. The timing exercise is a comparison with untargeted features of the same series, not independent data.
