"""Plot the Model 16 sensitivity runs. Requires matplotlib."""
import csv
from pathlib import Path

import matplotlib.pyplot as plt


directory = Path(__file__).resolve().parent / "results"
with (directory / "profiles.csv").open(newline="", encoding="utf-8") as file:
    profiles = [row for row in csv.DictReader(file) if row["variant"] == "reference"]

figure, axes = plt.subplots(2, 2, figsize=(12, 7.5), sharex=True)
for column, (suffix, title, main, placebo, se) in enumerate(
    [("find", "Job finding", -1.71, -0.11, 1.32),
     ("sep", "Separation", 3.72, -0.36, 1.00)]
):
    for row, (mode, description) in enumerate(
        [("NZ", "NZ-specific work cost"), ("recipient", "Recipient-specific work cost")]
    ):
        axis = axes[row, column]
        data = [record for record in profiles if record["mode"] == mode]
        x = [float(record["wedge_pct_wage"]) for record in data]
        axis.axhspan(placebo - 1.96 * se, placebo + 1.96 * se,
                     color="#66CED6", alpha=0.22, label="Placebo estimate ± 1.96 IID SE")
        axis.axhline(main, ls="--", lw=1.4, color="#152B3C", label="Observed recipient DiD")
        axis.plot(x, [float(record[f"main_{suffix}_pp"]) for record in data],
                  color="#ED7F00", lw=2, label="Predicted recipient DiD")
        axis.plot(x, [float(record[f"placebo_{suffix}_pp"]) for record in data],
                  color="#0D8982", lw=2, label="Predicted placebo DiD")
        axis.axvline(0, color="#6B747C", lw=0.7, alpha=0.7)
        if mode == "NZ":
            axis.axvline(-100 * 0.15 / 0.55, color="#6B747C", lw=0.7, ls=":")
            axis.axvline(100 * 0.15 / 0.55, color="#6B747C", lw=0.7, ls=":",
                         label="Original NZ wedge bounds")
        axis.set_title(f"{description} · {title}")
        axis.set_ylabel("DiD (percentage points)")
        axis.grid(axis="y", alpha=0.17)
        axis.spines[["top", "right"]].set_visible(False)
        if row == 1:
            axis.set_xlabel("Additional cost of work (% of weekly wage)")

handles, labels = axes[0, 0].get_legend_handles_labels()
figure.legend(handles, labels, loc="lower center", ncol=3, frameon=False, fontsize=9)
figure.suptitle("How much differential pandemic response can explain the DiD?",
                fontsize=17, y=0.985, color="#152B3C")
figure.text(0.5, 0.935, "Model 16 with the Supplement off and recipient post-period DiDs held out",
            ha="center", color="#6B747C")
figure.tight_layout(rect=(0, 0.09, 1, 0.92))
for extension in ("png", "pdf"):
    figure.savefig(directory / f"tipping_point_profiles.{extension}", dpi=210)
