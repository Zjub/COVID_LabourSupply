# Cleared-data audit for the December paper

Run `Rscript figure_refresh/cleared_appendix.R` from SAM to regenerate the figures and tables, optionally passing the path to the COVID Aust NZ checkout.

| Source | Finding and use |
| --- | --- |
| Cleared data/2021-097_o_0269_cleared.zip | Eight marginal balance tables: age, industry, occupation, region, sex, spouse, and own and spouse earnings ventiles. Seven match the working files after normalising line endings. The age working file reorders rows and adds a spreadsheet summary; the underlying counts agree. These margins support balance diagnostics, not reweighted transitions or joint covariate balance. |
| initial_RDD, March weekly files | The appendix uses the cleared rates and risk-set counts for paired JobKeeper timing, window sensitivity, weekly influence, risk-set weighting, and weekly-gap HAC. |
| initial_RDD, mid-year and VIC files | Covers finding and separation, recipients and non-recipients through 26 November. The regional table reproduces at the June split. Consider showing the September rate reduction after confirming group definitions are stable, with non-recipient gaps alongside. It is not an isolated policy experiment. |
| initial_RDD/2022 | Both outcomes and both matched panels are available. A 2022 placebo is already used; any extension should check cohort and rate definitions first. It cannot validate pandemic-period parallel trends. |
| Cleared data/2021-097_o_0216_cleared | Ten monthly spell-survival CSVs for Jan–Oct entry months. The board script assigns series 1 to NZ and 2 to Australia, and describes a 30-day minimum spell. The exports provide two survival curves and marginal standard errors, but only one set of risk/event/censor counts. Confirm group definitions, matching and receipt restrictions, and whether counts are pooled before adding this result to the manuscript. At day 84, the gap in remaining out of work is −5.35 pp for Jan–Feb, −3.88 pp for Mar–Jun and −2.64 pp for Jul–Oct (equal weights per entry month). March straddles the announcement; this is not a predetermined-cohort result. |
| Arrival/departure files and AusLFSflows_summary.R | The paper already uses arrival and departure evidence. National flow series can provide context, not identify the transition responses of the selected cohort. |
| Optimal benefit and newsletter | Replacement-rate and policy context, not study-cohort treatment exposure or outcomes; check dates and population before bringing this material into the paper. |

Only one ZIP was found in the checkout. Release 0216 is present as an expanded folder. The pending predetermined-cohort estimates, same-employer versus new-employer entries, and outcome reweighting by partnership cannot be recovered from these aggregates.
