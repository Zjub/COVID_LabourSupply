"""Package a single HTML file using only aggregate, precomputed Julia results."""
import csv
import json
from math import isclose
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def read(name):
    return (ROOT / name).read_text(encoding="utf-8")


def replace_once(s, old, new):
    assert s.count(old) == 1, f"Expected one instance: {old}"
    return s.replace(old, new)


with (ROOT / "share_contributions.csv").open(newline="", encoding="utf-8") as f:
    rows = list(csv.DictReader(f))
scenarios = {}
for row in rows:
    key = ":".join(row[k] for k in ("amplitude", "common", "mode", "wedge", "supplement"))
    assert key not in scenarios
    pred = {
        o: {label: round(float(row[o + "_" + col]), 8)
            for label, col in (("work", "work"), ("supplement", "supplement"),
                               ("background", "other"), ("total", "total"))}
        for o in ("finding", "separation")
    }
    for p in pred.values():
        assert isclose(p["work"] + p["supplement"] + p["background"], p["total"], abs_tol=2e-8)
    scenarios[key] = pred
assert len(scenarios) == 2100

html = read("index.html")
start = html.index('  <div class="live-actions">', html.index('id="live-title"'))
end = html.index('  <details><summary>How the contributions', start)
html = html[:start] + """  <small>Coauthor edition · precomputed with Model 16 · no live refitting</small>
  <div id="contribution-split" class="split"></div>
  <small id="split-context" aria-live="polite"></small>
""" + html[end:]
html = replace_once(html, "This section shows exact saved runs only. It is separate from the live solver above.",
    "Changes update the contribution split above immediately. Only precomputed model settings are available.")
html = replace_once(html, '    <label for="outcome">Show outcome',
    """    <label for="share-supplement">Supplement increase (% of weekly wage)
      <select id="share-supplement"><option value="0">0% (off)</option><option value="14">14%</option><option value="28" selected>28% (modelled policy)</option></select>
      <small>Updates the contribution split. The tipping-point plots and transition rates below hold the Supplement off.</small>
    </label>
    <label for="outcome">Show outcome""")
html = replace_once(html, "Parameters are held fixed across all counterfactuals, even after a refit.",
    "For each selection the decomposition holds the stored sensitivity-profile parameters fixed across all counterfactuals. The underlying matched-NZ profile can use different fitted parameters at different offsets.")

split_renderer = read("live.js").split("(async function connectLiveModel()", 1)[0]
scripts = (read("model16-data.js"), read("dashboard.js"),
    split_renderer + "\nconst SHARE = " + json.dumps(scenarios, separators=(",", ":"), allow_nan=False)
    + ";\n" + read("share_controls.js"))
for name, script in zip(("model16-data", "dashboard", "live"), scripts):
    assert "</script" not in script.lower(), f"Unexpected script terminator in {name}"
    html = replace_once(html, f'<script src="{name}.js"></script>', "<script>\n" + script + "\n</script>")
assert "<script src=" not in html and "/api/" not in html and "127.0.0.1" not in html
out = ROOT / "Model 16 - coauthor dashboard.html"
out.write_bytes(html.encode("utf-8"))
print(f"Wrote {out.name}: {len(scenarios)} scenarios, {out.stat().st_size:,} bytes.")
