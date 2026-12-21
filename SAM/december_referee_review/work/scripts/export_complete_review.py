"""Export substantive review records, without duplicating manuscript extracts."""
import csv
import re

from export_coauthor_pdfs import export, read, root

files = [
    ("Synthesis", "SYNTHESIS.md"),
    ("Paper and research design", "review/paper-REPORT.md"),
    ("Code and data review", "review/code-and-data-REPORT.md"),
    ("Empirical diagnostics", "analysis/code-and-data/empirical-diagnostics-REPORT.md"),
    ("Quantitative model audit", "analysis/code-and-data/quantitative-model-diagnostics-REPORT.md"),
    ("Structural assumptions and external evidence", "analysis/code-and-data/whimsical-assumptions-diagnostics-REPORT.md"),
    ("Claims report", "review/claims-REPORT.md"),
    ("Causal chain map", "analysis/claims/chain-map.md"),
    ("Independent challenge", "review/challenge-REPORT.md"),
    ("Independent numerical checks", "work/challenge/rerun-check.md"),
    ("Draft comparisons", "analysis/paper/drift-table.md"),
    ("Diagnostic coverage", "analysis/code-and-data/module-walk.md"),
    ("External references", "review/external-evidence.md"),
]


def records(filename, heading_key):
    with (root / filename).open(encoding="utf-8-sig", newline="") as handle:
        rows = list(csv.DictReader(handle))
    return "\n\n".join(
        "## " + row[heading_key] + "\n\n" + "\n\n".join(
            "**" + k.replace("_", " ").capitalize() + ":** " + (v or "—")
            for k, v in row.items() if k != heading_key
        ) for row in rows
    )


sections = [(title, re.sub(r"^# [^\n]*\n+", "", read(path), count=1)) for title, path in files]
for title, path, key in [
    ("Claim ledger", "analysis/claims/claim-ledger.csv", "claim"),
    ("Robustness statements", "analysis/paper/robustness-claims.csv", "claim"),
    ("Formula and source coverage", "analysis/code-and-data/formula-map.csv", "printed_ref"),
    ("Data provenance", "analysis/code-and-data/source-coverage.csv", "construct"),
    ("Model assumptions ledger", "analysis/code-and-data/assumption-ledger.csv", "assumption"),
]:
    sections.append((title, records(path,key)))

cover = """## About this copy

This PDF contains the complete substantive referee review, including the independent challenge, diagnostic reports and claim ledger. Apart from PDF formatting and the removal of duplicate headings, the section text is not abridged. Paths in evidence notes are references to the accompanying review workspace, not attachments in this PDF.

The manuscript and its page extracts, execution logs, scripts, raw output CSVs, and operational notes are not embedded. The review uses cleared aggregate files and does not certify the linked worker-level construction.

## Contents

""" + "\n".join(f"{i}. {title}" for i,(title,_) in enumerate(sections,1))
export("December draft - Complete referee review.pdf", "Complete referee review", cover, sections)
