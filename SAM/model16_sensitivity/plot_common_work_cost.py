"""Plot the common work-cost experiment after running the Julia profile."""
import csv
from pathlib import Path

import matplotlib.pyplot as plt


directory = Path(__file__).resolve().parent / "results"


def read(name):
    with (directory / name).open(newline="", encoding="utf-8") as source:
        return list(csv.DictReader(source))


baseline = read("common_cost_baseline.csv")
thresholds = read("common_cost_tipping_points.csv")
figure, axes = plt.subplots(1, 2, figsize=(11, 4.8))
colors = {"job_finding": "#0D8982", "separation": "#ED7F00"}
for amplitude, linestyle, name in [(0.379135, "-", "Reference amplitude"),
                                    (0.15, "--", "Lower amplitude")]:
    data = [r for r in baseline if abs(float(r["sep_amplitude"]) - amplitude) < 1e-9]
    x = [float(r["common_pct_wage"]) for r in data]
    for column, field in [("job_finding", "main_find_pp"), ("separation", "main_sep_pp")]:
        label = "Job finding" if column == "job_finding" else "Separation"
        axes[0].plot(x, [float(r[field]) for r in data], color=colors[column],
                     ls=linestyle, marker="o", label=f"{label} · {name}")
        rows = [r for r in thresholds if float(r["separation_amplitude"]) == amplitude
                and r["mode"] == "recipient" and r["target"] == column]
        axes[1].plot([float(r["common_pct_wage"]) for r in rows],
                     [float(r["wedge_pct_wage"]) if r["result"] == "crossing"
                      else float("nan") for r in rows],
                     color=colors[column], ls=linestyle, marker="o")

axes[0].axhline(-1.71, color=colors["job_finding"], ls=":", alpha=0.65)
axes[0].axhline(3.72, color=colors["separation"], ls=":", alpha=0.65)
axes[0].set(title="Shared work cost alone", ylabel="Predicted recipient DiD (pp)")
axes[1].set(title="Recipient-specific cost needed to match each DiD",
            ylabel="Additional recipient cost (% of wage)")
for axis in axes:
    axis.set_xlabel("Common work-cost increase (% of wage)")
    axis.grid(axis="y", alpha=0.2)
    axis.spines[["top", "right"]].set_visible(False)
handles, labels = axes[0].get_legend_handles_labels()
figure.legend(handles, labels, loc="lower center", ncol=2, frameon=False)
figure.suptitle("Model 16 with the Supplement switched off", color="#152B3C")
figure.tight_layout(rect=(0, 0.14, 1, 0.92))
for extension in ("png", "pdf"):
    figure.savefig(directory / f"common_work_cost.{extension}", dpi=210)
