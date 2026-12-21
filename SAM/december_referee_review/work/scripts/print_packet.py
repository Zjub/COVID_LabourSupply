"""Local PDF extraction and page images; never modify the author PDF."""
from pathlib import Path
import fitz

job = Path(__file__).resolve().parents[2]
downloads = Path("C:/Users/OEM/Downloads")
dst = job / "review" / "extracts"
dst.mkdir(parents=True, exist_ok=True)
for ver in (10, 11):
    src = downloads / f"COVID_Labour_Supply__NZ_Aus_ ({ver}).pdf"
    with fitz.open(src) as pdf:
        all_text = []
        for i, page in enumerate(pdf, 1):
            t = page.get_text()
            all_text.append(f"\n=== PDF page {i} ===\n" + t)
            if ver == 11 and i in {1,11,12,13,17,19,20,25,27,29,30,31,32,34,35,40,41,42,43,44,52,53,59,69,70,72,73,74}:
                page.get_pixmap(matrix=fitz.Matrix(1.3,1.3), alpha=False).save(
                    job / "work" / f"page-{i:02}.png")
        (dst / f"export-{ver}.txt").write_text("".join(all_text), encoding="utf-8")
        print(f"{src.name}: {len(pdf)} pages")
