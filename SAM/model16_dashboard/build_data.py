"""Bundle the saved Julia runs for an offline dashboard; no refitting."""
import csv
import json
from math import isclose
from pathlib import Path

ROOT = Path(__file__).resolve().parent
RESULTS = ROOT.parent / "model16_sensitivity" / "results"


def read(name):
    with (RESULTS / ("common_cost_" + name + ".csv")).open(newline="") as source:
        return list(csv.DictReader(source))


def num(row, key):
    return float(row[key]) if row.get(key) else None


def key(row):
    a = float(row.get("separation_amplitude") or row["sep_amplitude"])
    return f"{'lower' if a < .2 else 'reference'}:{int(float(row['common_pct_wage']))}"


groups = ("rec", "nonrec", "nz")
variables = {"finding": "find", "separation": "sep"}


def point(row):
    return dict(
        wedge=num(row, "wedge_pct_wage"),
        loss=num(row, "training_loss"),
        converged=row["converged"] == "true",
        bound=row["near_fit_bound"] == "true",
        outcomes={
            o: dict(
                main=num(row, f"main_{s}_pp"),
                placebo=num(row, f"placebo_{s}_pp"),
                levels=[
                    [num(row, f"{t}_{g}_{s}_pct") for t in ("pre", "post")]
                    for g in groups
                ],
            )
            for o, s in variables.items()
        },
    )


data = {}
for row in read("baseline"):
    data[key(row)] = dict(
        baseline=point(row),
        amplitude=num(row, "sep_amplitude"),
        policy={o: num(row, f"policy_{s}_pp") for o, s in variables.items()},
        profiles={"NZ": [], "recipient": []},
        tipping={"NZ": {}, "recipient": {}},
    )
for row in read("profiles"):
    data[key(row)]["profiles"][row["mode"]].append(point(row))
for row in read("tipping_points"):
    data[key(row)]["tipping"][row["mode"]][row["target"]] = dict(
        result=row["result"],
        wedge=num(row, "wedge_pct_wage"),
        finding=num(row, "main_find_pp"),
        separation=num(row, "main_sep_pp"),
        distance=num(row, "joint_scaled_distance"),
    )

assert len(data) == 14
assert sum(len(series) for d in data.values() for series in d["profiles"].values()) == 1725
for d in data.values():
    for mode, series in d["profiles"].items():
        assert d["tipping"][mode].keys() == {"job_finding", "separation", "separation_JK", "joint", "joint_JK"}
        assert all(a["wedge"] < b["wedge"] for a, b in zip(series, series[1:]))
        assert any(p["wedge"] == 0 and p["outcomes"] == d["baseline"]["outcomes"] for p in series)
        for p in series:
            for values in p["outcomes"].values():
                rec, nonrec, nz = (post - pre for pre, post in values["levels"])
                assert isclose(rec - nz, values["main"], abs_tol=1e-10)
                assert isclose(nonrec - nz, values["placebo"], abs_tol=1e-10)

(ROOT / "model16-data.js").write_text(
    "const MODEL16 = " + json.dumps(data, separators=(",", ":"), allow_nan=False) + ";\n",
    encoding="utf-8",
)
