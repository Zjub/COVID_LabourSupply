# Diagnostic applicability

| Module | Status | Reason |
|---|---|---|
| did-event-study-diagnostics | fired | Weekly nationality-by-announcement contrast; `analysis/code-and-data/empirical-diagnostics-REPORT.md` |
| small-n-diagnostics | fired | One calendar intervention and placebo precision; `analysis/code-and-data/empirical-diagnostics-REPORT.md` |
| time-series-diagnostics | not fired | No levels-on-levels regression with stochastic regressors; weekly serial dependence handled in the DiD and small-sample checks |
| controls-samples-diagnostics | fired | Year-based receipt and sample selection; `analysis/code-and-data/empirical-diagnostics-REPORT.md` |
| rdd-diagnostics | fired | Separate linear time fits; `analysis/code-and-data/empirical-diagnostics-REPORT.md` |
| quantitative-model-diagnostics | fired | Model-generated cost thresholds and transition paths |
| whimsical-assumptions-diagnostics | fired | Structural comparison and external plausibility bridge |

| Design family | Applicable checks | Limits |
|---|---|---|
| Matched weekly DiD and placebo | DiD/event-study, small-N, time series and controls/samples; reconstruct dates, pre-period paths, weighting and weekly error sensitivity. | National assignment does not yield independent policy clusters. Worker-level sample repair and pre-registered equivalence thresholds unavailable. |
| Announcement timing | RDD in time; bandwidth and omitted weeks, paired-country gap. | No conventional independent continuous-score sample; density tests not informative for calendar ticks. |
| Regional and September changes | Controls/samples, time series and DiD; cutoff and timing audit. | No separately assigned dose or validated parallel trends. |
| Subgroups and balance | Controls/samples; inspect all headline subgroup cells and contrasts reported. | Exact joint covariance and estimation cells unavailable. |
| Structural sensitivity | Quantitative model and assumption diagnostics; replicate reference and held-out exercises, isolate common versus differential work cost and audit valuation bridge. | Not a new structural estimation or uncertainty set. |
| Other design modules | Not applicable: no instrument, random assignment, synthetic control, shift-share, spatial exposure identification or standalone formal identification theorem. | Supplement and work-cost equivalence audited as a model property. |
