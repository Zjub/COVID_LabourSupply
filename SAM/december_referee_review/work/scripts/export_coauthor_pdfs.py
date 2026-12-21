"""Generate the two coauthor PDFs; source reports and manuscript are read-only."""
from html import escape
from pathlib import Path
import os
import re

import markdown
from bs4 import BeautifulSoup
from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import PageBreak, Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle

root = Path(__file__).resolve().parents[2]
fonts = Path(os.environ.get("WINDIR", "C:/Windows")) / "Fonts"
for name, filename in (("ReviewSans", "arial.ttf"), ("ReviewBold", "arialbd.ttf"),
                       ("ReviewItalic", "ariali.ttf"), ("ReviewBoldItalic", "arialbi.ttf")):
    pdfmetrics.registerFont(TTFont(name, str(fonts / filename)))
pdfmetrics.registerFontFamily("ReviewSans", normal="ReviewSans", bold="ReviewBold",
                              italic="ReviewItalic", boldItalic="ReviewBoldItalic")

ink = colors.HexColor("#17333B")
teal = colors.HexColor("#087E76")
muted = colors.HexColor("#415C63")
light = colors.HexColor("#EEF5F4")
styles = {
    "p": ParagraphStyle("body", fontName="ReviewSans", fontSize=10.6, leading=15.4,
                        textColor=ink, spaceAfter=8, allowWidows=0, allowOrphans=0),
    "h1": ParagraphStyle("title", fontName="ReviewSans", fontSize=25, leading=29,
                         textColor=ink, spaceAfter=9, keepWithNext=True),
    "h2": ParagraphStyle("section", fontName="ReviewSans", fontSize=15, leading=19,
                         textColor=teal, spaceBefore=12, spaceAfter=6, keepWithNext=True),
    "h3": ParagraphStyle("subsection", fontName="ReviewBold", fontSize=11, leading=15,
                         textColor=ink, spaceBefore=8, spaceAfter=3, keepWithNext=True),
    "td": ParagraphStyle("cell", fontName="ReviewSans", fontSize=9.1, leading=12.4,
                         textColor=ink, alignment=TA_LEFT),
    "th": ParagraphStyle("header", fontName="ReviewBold", fontSize=9.1, leading=12.4,
                         textColor=ink, alignment=TA_LEFT),
}


def read(path):
    return (root / path).read_text(encoding="utf-8")


def clean(s):
    # Keep paper/exhibit locators and external references; remove job-local metadata.
    s = re.sub(r"(?m)^(?:bears on|evidence):.*\n(?:\n)?", "", s)
    s = re.sub(r"(?m)^(### )\w+\d+\. ", r"\1", s)
    return re.sub(r"\[([^\]]+)\]\((?!https?://)[^)]+\)", r"\1", s)


source = read("SYNTHESIS.md")
main = source[source.index("## What the paper establishes"):source.index("## Moves and rulings")]
main = re.sub(r"## Data integrity\n.*?(?=## Findings)", """## Scope of verification

The cleared aggregate files support arithmetic and timing checks. They do not support verification of worker-level matching, spell construction, or the pending predetermined-cohort estimates. Source locators refer to the December draft or to the 19 December PDF where exhibits match.

""", main, flags=re.S)
main = clean(main)
main = main.replace("## Findings\n", "## Revision priorities\n")
support = """## Empirical estimates and timing

All effects below are Australian-minus-NZ gap changes in percentage points. The baseline uses equally weighted weekly country cells. Shorter-window fits are descriptive and do not locate a policy effect independently of contemporaneous shocks or sample selection.

| Specification | Job finding | Separation |
|---|---:|---:|
| Baseline DiD | −1.71 | +3.72 |
| Full-window calendar discontinuity | −1.69 | +5.06 |
| Calendar discontinuity omitting the first two post weeks | −1.48 | +7.13 |
| Calendar discontinuity within 28 days on either side | −1.02 | +0.34 |
| DiD separating the first JobKeeper month | −1.72 | +2.60 |
| Recipient DiD minus contemporaneous non-recipient DiD | −1.60 | +4.08 |

Tables 3–4, the discussion accompanying Figures 10–11, and Table 11 in the December draft are the principal source exhibits. The 28-day comparison has four observed weeks per side; its IID standard errors are 1.39 pp and 1.31 pp. The contemporaneous subtraction is descriptive unless both selected comparisons share the same differential counterfactual bias.

## Inference and placebos

The weekly country-cell IID standard errors for the baseline are 0.82 pp for job finding and 1.40 pp for separation. The paired weekly-gap Newey–West standard errors at lags one and two are 0.30 and 0.24 pp for job finding, and 0.66 and 0.73 pp for separation. The change reflects using within-date pairing as well as the temporal covariance convention. None of these methods creates an independent policy episode or measures uncertainty about a coincident differential shock.

In the 2020 non-recipient comparison, illustrative 90% cell-IID intervals are [−2.33, +2.11] pp for job finding and [−2.04, +1.33] pp for separation. The job-finding interval includes the headline decline in magnitude. Some placebo contrasts become nominally nonzero under paired weekly-gap standard errors, so the placebo readout is sensitive to the uncertainty convention. The comparisons do not establish equivalence or rule out recipient-specific changes.

## Structural sensitivity and held-out fit

The reference exercise turns the Supplement off, changes the common work cost, refits the shared inputs, and then finds the additional recipient cost that reproduces −1.71 pp in job finding. The fit to untreated moments is virtually unchanged over the grid.

| Assumed common cost (% of wages) | Additional recipient–NZ cost (% of wages) |
|---:|---:|
| 0 | 32.7 |
| 10 | 26.1 |
| 20 | 19.7 |
| 25 | 16.5 |
| 30 | 13.4 |

At 20% common cost, the implied separation change is +13.46 pp, versus +3.72 pp in the data. In the held-out amplitude exercise, the Supplement-on case at 10% common cost and amplitude 0.15 gives −1.64 pp for job finding and +4.58 pp for separation. With no common work cost and the same amplitude, the Supplement-off alternative matches job finding at an extra recipient cost of roughly 34.9% of wages and predicts +3.34 pp for separation. Both exercises can approach the average outcomes under some settings. At common costs of 20% and 30%, both overshoot the separation point estimate at every amplitude tested. These comparisons are not significance tests. Table 12 and Appendix Tables A8–A9 set out the paper's model evidence.

The timing check compares untargeted features of the same source series. The model produces a flat separation gap within the episode, unlike the observed post-announcement peak and decline. The model's equal-payoff result is also exact in the tested setting: a recipient work-cost increase equal to the Supplement and with the same timing reproduces the same transition paths. This limits what the observed transitions can reveal about the mechanism.

## What would resolve the remaining concerns

1. Define the study population and exposure before 22 March. Re-estimate re-entry among workers already out of work, including Australian incumbent recipients paired with baseline-matched NZ workers. For separation, follow the whole baseline employed population and use predetermined potential access, not subsequent claiming. Report balance, exact risk-set rules, sample coverage, and four- and eight-week contrasts.
2. Use the calendar break and descriptive placebos as diagnostics. Account for short series and one policy date, and show how large an unobserved differential change would need to be to account for the headline contrast.
3. Retain Model 16 as a conditional stress test. Occupational compensation and stated job choices provide useful scale for infection risk but neither measures nor bounds the composite work-cost differential between the paper’s matched groups.

""" + read("review/external-evidence.md").split("\n", 1)[1].split("\n\nThe external occupational-risk evidence")[0].strip()
support = support.replace("## What would resolve", "## What would resolve").replace(
    "- [Hausman", "## References for interpretation\n\n- [Hausman", 1)


class ReviewDoc(SimpleDocTemplate):
    def afterFlowable(self, flowable):
        if isinstance(flowable, Paragraph) and hasattr(flowable, "review_bookmark"):
            key = flowable.review_bookmark
            self.canv.bookmarkPage(key)
            self.canv.addOutlineEntry(flowable.getPlainText(), key, level=0)


def export(filename, label, body, sections=()):
    doc = ReviewDoc(str(root / filename), pagesize=A4, leftMargin=52,
                            rightMargin=52, topMargin=58, bottomMargin=56,
                            title=label + " — Labour Market Effects of the COVID Supplement",
                            author="Applied economics referee review")
    story = [
        Paragraph(escape(label), styles["h1"]),
        Paragraph("Labour Market Effects of the COVID Supplement", styles["h2"]),
        Paragraph("Clarke, Nolan and Vergili · December 2026 working draft", styles["p"]),
        Spacer(1, 7),
    ]
    def inline(tag):
        # Keep external links and inline formatting; local evidence paths stay
        # readable without creating dead links in a shared copy.
        return re.sub(r"<a href=\"(?!https?://)[^\"]*\">([\s\S]*?)</a>", r"\1",
                      tag.decode_contents())

    def add_markdown(text):
        for tag in BeautifulSoup(markdown.markdown(text, extensions=["tables"]), "html.parser").children:
            if tag.name in {"p", "h1", "h2", "h3", "h4", "h5", "h6", "blockquote"}:
                style = tag.name if tag.name in {"p", "h2", "h3"} else ("h2" if tag.name == "h1" else "h3")
                story.append(Paragraph(inline(tag), styles[style]))
            elif tag.name == "table":
                rows = [[Paragraph(inline(cell), styles[cell.name]) for cell in tr.find_all(["th", "td"])]
                        for tr in tag.find_all("tr")]
                n = len(rows[0])
                weights = {2:(.54,.46), 3:(.56,.22,.22), 4:(.25,.24,.33,.18),
                           5:(.25,.12,.16,.22,.25), 6:(.09,.15,.31,.13,.11,.21)}.get(n, (1/n,)*n)
                t = Table(rows, colWidths=[doc.width * w for w in weights], repeatRows=1)
                t.setStyle(TableStyle([("BACKGROUND",(0,0),(-1,0),light),
                                      ("VALIGN",(0,0),(-1,-1),"TOP"),
                                      ("LINEBELOW",(0,0),(-1,0),0.6,teal),
                                      ("LINEBELOW",(0,1),(-1,-1),0.35,colors.HexColor("#CDDAD9")),
                                      ("TOPPADDING",(0,0),(-1,-1),6),
                                      ("BOTTOMPADDING",(0,0),(-1,-1),6)]))
                story.extend([t, Spacer(1, 9)])
            elif tag.name in {"ol", "ul"}:
                for i, item in enumerate(tag.find_all("li", recursive=False), 1):
                    mark = str(i) + "." if tag.name == "ol" else "•"
                    story.append(Paragraph(inline(item), styles["p"], bulletText=mark))
            elif tag.name == "pre":
                story.append(Paragraph(escape(tag.get_text()).replace("\n", "<br/>"), styles["p"]))

    add_markdown(body)
    for i, (heading, content) in enumerate(sections, 1):
        story.append(PageBreak())
        p = Paragraph(escape(f"{i}. {heading}"), styles["h1"])
        p.review_bookmark = f"review-section-{i}"
        story.append(p)
        add_markdown(content)

    def furniture(c, d):
        w, h = A4
        c.setStrokeColor(teal)
        c.setLineWidth(1.3)
        c.line(52, h - 38, w - 52, h - 38)
        c.setFont("ReviewSans", 8.3)
        c.setFillColor(muted)
        c.drawString(52, 35, "December draft · For coauthor discussion")
        c.drawRightString(w - 52, 35, str(d.page))
    doc.build(story, onFirstPage=furniture, onLaterPages=furniture)


if __name__ == "__main__":
    export("December draft - Referee report.pdf", "Referee report", main)
    export("December draft - Technical appendix.pdf", "Technical appendix to the review", support)
