# Model 16 with a common pandemic work cost

The runs add a common pandemic-period increase in the flow cost of employment for Australian recipients, Australian non-recipients, and their New Zealand comparators living in Australia. The common cost is imposed at 0, 5, 10, 15, 20, 25 or 30 percent of the weekly model wage. For each experiment, the Supplement is switched off while the pre-existing benefit is retained. The two recipient DiDs are held out. Matching conditions, the background separation hazard and baseline separation are refitted using pre-period and untreated moments. The reference separation amplitude comes from the full-fit exercise. The lower amplitude is an alternative sensitivity input.

| Common cost (% of wage) | Shared-cost-only job-finding DiD (pp) | Shared-cost-only separation DiD (pp) | Extra recipient cost to match job finding (% of wage) | Extra recipient cost to match separation (% of wage) |
|---:|---:|---:|---:|---:|
| 0 | +0.28 | 0.00 | 32.7 | 27.9 |
| 10 | +0.13 | +0.26 | 26.1 | 17.9 |
| 20 | −0.07 | +1.25 | 19.7 | 8.0 |
| 25 | −0.21 | +2.49 | 16.5 | 3.1 |
| 30 | −0.39 | +4.70 | 13.4 | −1.8 |

These are reference-amplitude results. At a 30% common cost the shared shock overshoots the observed separation increase of 3.72 pp, so the recipient-specific adjustment to hit it is negative. With the lower amplitude the same common cost produces a separation DiD of 1.86 pp and requires an extra recipient cost of 6.0% of wages to match 3.72 pp. At 20%, the reference recipient-specific cost that matches job finding implies a separation gap of 13.46 pp, illustrating the tension between the two target outcomes when the separation amplitude is fixed. The grid is a sensitivity range. Equal fit of the reference zero-differential cases (loss approximately 1.106 throughout) means these moments leave considerable room to trade off a common work cost against the other shared inputs.

The NZ-only runs permit offsets of either sign, extending past the original NZ wedge bound. In the reference, job-finding crossings occur at common costs of 20–30% and require a negative NZ offset larger than the common increase, implying a net fall in NZ work cost. For example, the 30% common cost and −38.8% NZ offset produce approximately −1.71 pp for recipient job finding and +4.81 pp for recipient separation, with a −1.76 pp placebo job-finding gap. That placebo gap lies inside the descriptive IID interval. On the evaluated grid restricted to a nonnegative total NZ cost, the most negative job-finding gap is −1.49 pp in the reference and −1.37 pp with lower separation amplitude.

The supplementary equivalence check replaces the modelled benefit increase with an equal additional recipient work cost in every common-cost setting. Predicted regression coefficients agree up to numerical error. The grid and the closest joint matches describe conditional model fits, without formal inference from the marginal IID standard errors.

Reproduce the runs with run_common_work_cost.jl and the figure with plot_common_work_cost.py. The original solver and manuscript were left unchanged.
