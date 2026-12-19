# Model 16 · Search and matching lab

## Share privately with coauthors

Share **Model 16 - coauthor dashboard.html** from this folder. It is a single file with all styles, scripts and aggregate scenario outputs embedded. On GitHub, open the file in the private repository and use the file's download option (or download the repository and extract it). Open the downloaded file in a browser. It works offline with no Julia, Python, or server.

The file lives under `SAM/model16_dashboard/` in the `COVID_LabourSupply` checkout. Commit and push the file to your **private** repository, and give your coauthors repository access if they don't already have it. Pushing makes the file available to download; it does not publish a website. GitHub Pages is not needed.

The coauthor edition includes 2,100 stored runs: seven common costs, 25 values of one differential at a time, two groups to assign the differential to, two separation amplitudes, and three Supplement increments (0%, 14%, 28% of the model wage). It includes no microdata and makes no network requests. The top contribution split responds immediately to a selection; the lower levels, profile and tipping points hold the Supplement off. It can't run new calibrations outside this grid.

To regenerate the coauthor file after revising the model, run from the SAM directory:

```powershell
julia model16_dashboard/precompute_share.jl
python model16_dashboard/build_share.py
node model16_dashboard/check_share.js
```

The Julia script accepts the original Model 16 path as its first argument if needed. The CSV that it generates is a build input; only the final HTML file is required for sharing.

## Run locally with Julia

On Windows, double-click `Start live dashboard.cmd` in this folder. Or, from the SAM directory, run:

```powershell
python model16_dashboard/serve_dashboard.py --open
```

The launcher uses Python's standard library and the existing Julia installation (with CSV, DataFrames, and Optim). It finds the original Model 16 in the sibling TVHENZ repository on this workspace. If either path differs, supply `--julia` and/or `--model`. Once Julia is ready, the dashboard opens at <http://127.0.0.1:8616/>. Keep the terminal open; Ctrl+C stops the service. No data are uploaded. The original solver and saved results are not modified.

Open `index.html` directly to use only the offline saved sensitivity grid. Keep the JavaScript files next to it.

Start with the reference amplitude, 20% common work cost, and recipients selected. At a zero differential, the predicted job-finding DiD is about −0.07 pp. The additional recipient cost that matches the job-finding estimate is about 19.7% of wages; the cost that matches separation is about 8.0%. Then select the NZ group and set the common cost to 30%: hitting the job-finding benchmark requires an offset of about −38.8%, implying a net decline in the NZ cost of working. Those are examples from the stored Julia profiles, not estimates of the underlying work-cost shocks.

## Design references

- [Bhattacharya, Jackson and Jenkins: DMP Model Simulation Tool](https://www.briancjenkins.com/dmp-model/simulation-tool.html). Closest interface precedent: change a model input and see which predictions move together. Their teaching model solves for a full-market equilibrium; ours is a partial-equilibrium sensitivity exercise about selected worker flows.
- [QuantEcon: Job Search II—Search and Separation](https://python.quantecon.org/mccall_model_with_separation.html). A useful model for the teaching layer: distinguish the payoff, worker decision, and resulting transition. It is not the numerical engine used here.
- [SF Fed Data Explorer](https://www.frbsf.org/research-and-insights/data-and-indicators/sf-fed-data-explorer/). A useful precedent for pairing a chart with measured definitions and making underlying values inspectable.

## Live contribution table

The top panel evaluates the original Julia model for the selected common, recipient and NZ work costs and the selected Supplement increase. All four inputs are entered as percentages of the weekly model wage. The shocks and Supplement share the timing in Model 16. The table reports differences of consecutive predicted recipient DiDs:

1. **Other shared shocks:** introduce the post-period matching efficiency and background separation hazard, with no added work cost or Supplement.
2. **Work cost:** add the common cost and both offsets, with the Supplement off. Expand the diagnostics to separate the common cost from the incremental group offsets.
3. **Supplement:** switch the Supplement on, leaving those work costs unchanged.

The contrast is zero in the no-shock baseline. The displayed contributions sum to the modelled total before rounding. Because this is an ordered decomposition, any work-cost/Supplement interaction enters the Supplement row. These are model-implied contributions, not separate causal estimates. The empirical row is a comparison, not a fitting constraint; a hypothetical can substantially overshoot it.

After changing the live assumptions, select **Update model**. The default update method, **Keep calibration fixed**, uses the saved zero-differential calibration for the chosen anchor and amplitude. The work-cost input can change without changing that anchor. **Refit without recipient DiDs** re-estimates the same four shared inputs as the paper's sensitivity runs with the Supplement off, holding out the two post-period recipient DiDs. The amplitude stays fixed and the full-fit reference amplitude indirectly uses the recipient outcomes. After either choice the same parameter vector is used across all counterfactuals. The anchor is a starting point for a refit, not a restriction on the fitted parameters.

## Reproduction

`python model16_dashboard/build_data.py` rebuilds the offline bundle from `common_cost_baseline.csv`, `common_cost_profiles.csv` and `common_cost_tipping_points.csv` in `model16_sensitivity/results`. Run `node model16_dashboard/check_dashboard.js` to check the default displays, selected manuscript results, and the regular grid. On this workspace, Node is also installed with RStudio.

The live panel does not search for tipping points under arbitrary combinations. The lower explorer retains the published grid, where a single group offset varies at a time. The two matched NZ samples are empirical comparisons of one model group, not additional types.
