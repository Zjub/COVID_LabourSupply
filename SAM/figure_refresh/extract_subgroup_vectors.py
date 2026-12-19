"""Recover displayed series from the six vector PDFs whose source CSVs are unavailable.

Run with the December paper directory and an output CSV as arguments.
Requires PyMuPDF. Coordinates reproduce the plotted data to PDF precision.
"""
import csv
from datetime import date, timedelta
from pathlib import Path
import sys

import fitz

paper = Path(sys.argv[1])
output = Path(sys.argv[2])
panels = {
    "JFR_panel_depn_nodepn": ["With dependents", "No dependents"],
    "JFR_panel_couple_single": ["Couples", "Singles"],
    "JFR_panel_age": ["Young", "Mid-age", "Old"],
    "JFR_panel_income": ["Low income", "Middle income", "High income"],
    "JFR_panel_region": ["Rural", "Urban"],
    "JFR_panel_states": ["NSW & ACT", "QLD & NT", "SA, TAS & WA", "VIC"],
}


def colour(path, rgb):
    return path["color"] and max(abs(a - b) for a, b in zip(path["color"], rgb)) < .002


rows = []
for figure, labels in panels.items():
    with fitz.open(paper / "figures" / (figure + ".pdf")) as pdf:
        paths = pdf[0].get_drawings()
    grid = {}
    for path in paths:
        if path["type"] == "s" and colour(path, (0.804,) * 3):
            rect = path["rect"]
            assert len(path["items"]) == 1 and rect.height < .01
            grid.setdefault(round(rect.x0, 2), []).append(rect.y0)
    for i, panel in enumerate(labels):
        pair = [
            p for p in paths if p["type"] == "s" and len(p["items"]) == 23
            and (colour(p, (.4, .808, .839)) or colour(p, (0, .502, .502)))
        ][2*i:2*i+2]
        assert len(pair) == 2 and abs(pair[0]["rect"].x0 - pair[1]["rect"].x0) < .01
        left = max(x for x in grid if x < pair[0]["rect"].x0)
        ys = sorted(grid[left])
        n_grid = 9 if figure.endswith("income") else 6
        y0, y3 = ys[(i//2+1)*n_grid-2:(i//2+1)*n_grid][::-1]
        for p in pair:
            group = "Australia" if colour(p, (.4, .808, .839)) else "New Zealand"
            points = [p["items"][0][1]] + [item[2] for item in p["items"]]
            assert len(points) == 24 and all(a.x < b.x for a, b in zip(points, points[1:]))
            # The original figure has six coloured paths per panel: two
            # weekly traces and four single-segment pre/post averages.
            matching = [q for q in paths if q["type"] == "s"
                        and len(q["items"]) == 1 and q["rect"].width > 70
                        and q["rect"].height < .01 and colour(q, p["color"])
                        and left-15 <= q["rect"].x0 <= points[-1].x
                        and y0-9*(y0-y3) < q["rect"].y0 < y0
                        and abs(q["width"]-2.13) < .02]
            matching.sort(key=lambda q:q["rect"].x0)
            # Filter other panels in the same column by the vertical span.
            matching = [q for q in matching
                        if abs(q["rect"].y0 - sum(v.y for v in points)/24) < 100]
            assert len(matching) == 2, (figure, panel, group, matching)
            for j, point in enumerate(points):
                rows.append([figure,panel,group,date(2020,1,16)+timedelta(weeks=j),
                             (y0-point.y)*.03/(y0-y3),
                             *[(y0-q["rect"].y0)*.03/(y0-y3) for q in matching]])
with output.open("w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow(["figure","panel","group","date","value","pre","post"])
    writer.writerows(rows)
