# December paper figure reproduction

Run `Rscript --vanilla make_figures_new.R`. The script uses the included inputs and writes 37 plots under `figures/`, plus `plot_data.csv` and `figure_manifest.csv`. The run used theme61 0.8.0 and ggplot2 4.0.3. Other dependencies are data.table, patchwork, scales, ragg, rdrobust, seasonal and x13binary. Optional first and second arguments point to alternative directories for the empirical inputs and Model 16 results.

Filter the long-form dataset by `figure`. The `kind` field identifies weekly values, fits, averages and reference lines where applicable. Empirical rates are fractions. The Model 16 values use percentage points for gaps and percentages of weekly wages for costs. The manifest identifies each figure's source.

Six subgroup figures use coordinates recovered from the original vector PDFs. Their underlying weekly CSVs were unavailable locally. The extracted data are marked as rounded PDF values. The reconstructed 16 subgroup DiDs and cell coefficients agree with the manuscript tables to within 0.01 percentage points, allowing for rounding. To repeat the extraction, run `python extract_subgroup_vectors.py <December-paper-directory> inputs/subgroup_pdf_coordinates.csv` with PyMuPDF installed. The supplied coordinate CSV lets the R script run without Python.

The other plots use aggregate inputs referenced by the legacy graph scripts or existing Model 16 outputs. The March discontinuity plots use the original bin counts, event-time cutoff and two-week exclusions. The Victoria figure retains the 25 June marker and the legacy script's 23 June split for period means. The migration series is seasonally adjusted from the bundled Stats NZ inputs.
