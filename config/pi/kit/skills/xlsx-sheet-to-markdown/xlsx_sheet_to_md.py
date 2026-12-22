#!/usr/bin/env python3
"""Extract one or more sheets (tabs) of an .xlsx workbook into Markdown.

Reads cells directly with openpyxl (never a truncated dataframe dump), so every
non-empty row is emitted and counts are reported on stderr.

Examples:
  xlsx_sheet_to_md.py book.xlsx --list
  xlsx_sheet_to_md.py book.xlsx --sheet QnA --out QnA.md
  xlsx_sheet_to_md.py book.xlsx --sheet Scope --format table
  xlsx_sheet_to_md.py book.xlsx --all --out-dir .graphify-cache/xlsx
"""
import argparse
import datetime as dt
import re
import sys
from pathlib import Path

try:
    import openpyxl
except ImportError:
    sys.exit("openpyxl is required: pip install openpyxl")


def cell_text(v):
    if v is None:
        return ""
    if isinstance(v, float) and v.is_integer():
        v = int(v)
    if isinstance(v, (dt.date, dt.time)):
        return v.isoformat()
    return str(v).strip()


def read_rows(wb_vals, wb_form, sheet):
    """Return list of (row_number, [text...], [is_formula...]) for the used range."""
    ws, wf = wb_vals[sheet], wb_form[sheet]
    min_c, max_c = ws.min_column, ws.max_column
    rows = []
    for r in range(ws.min_row, ws.max_row + 1):
        texts, forms = [], []
        for c in range(min_c, max_c + 1):
            texts.append(cell_text(ws.cell(r, c).value))
            f = wf.cell(r, c).value
            # only auto-numbering formulas (=ROW()...) are decorative; other formulas carry data
            forms.append(isinstance(f, str) and f.startswith("=") and "ROW(" in f.upper())
        rows.append((r, texts, forms))
    return rows, min_c


def has_content(texts, forms):
    """A row counts only if some cell other than an auto-number (=ROW()) column has text."""
    return any(t and not f for t, f in zip(texts, forms, strict=True))


def slug(name):
    return re.sub(r"[^A-Za-z0-9._-]+", "_", name).strip("_") or "sheet"


def esc_cell(t):
    return t.replace("|", "\\|").replace("\r", "").replace("\n", "<br>")


def render(sheet, rows, header_row, fmt, title_col, keep_empty_cols):
    # locate header
    if header_row:
        hdr = next((x for x in rows if x[0] == header_row), None)
    else:
        hdr = next((x for x in rows if sum(1 for t, f in zip(x[1], x[2], strict=True) if t and not f) >= 2), None)
    if hdr is None:
        # no table structure: emit every non-empty cell so free-form sheets are not lost
        cells = [(r, i, t) for r, texts, forms in rows for i, t in enumerate(texts) if t]
        if not cells:
            return None, 0, 0
        out = [f"# {sheet}\n"]
        out += [f"- {t}" for _, _, t in cells]
        return "\n".join(out) + "\n", len(cells), 0
    data = [x for x in rows if x[0] > hdr[0]]
    kept = [x for x in data if has_content(x[1], x[2])]
    skipped = len(data) - len(kept)

    ncols = len(hdr[1])
    used = [i for i in range(ncols)
            if keep_empty_cols or hdr[1][i] or any(x[1][i] for x in kept)]
    names = [hdr[1][i] or f"Column {i + 1}" for i in used]

    out = [f"# {sheet}\n"]
    if fmt == "table":
        out.append("| " + " | ".join(esc_cell(n) for n in names) + " |")
        out.append("|" + "|".join("---" for _ in names) + "|")
        for _, texts, _ in kept:
            out.append("| " + " | ".join(esc_cell(texts[i]) for i in used) + " |")
    else:  # records
        tcol = names.index(title_col) if title_col in names else None
        for _, texts, _ in kept:
            vals = [texts[i] for i in used]
            if tcol is not None:
                title = vals[tcol].split("\n")[0][:120] or "(untitled)"
                heading = title
            else:
                heading = f"{names[0]} {vals[0]}" if vals[0] else "Row"
            out.append(f"## {heading}\n")
            for n, v in zip(names, vals, strict=True):
                if "\n" in v:
                    out.append(f"**{n}:**\n\n{v}\n")
                else:
                    out.append(f"**{n}:** {v if v else '(empty)'}\n")
    return "\n".join(out) + "\n", len(kept), skipped


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("xlsx")
    ap.add_argument("--list", action="store_true", help="list sheets with used ranges and exit")
    ap.add_argument("--sheet", action="append", help="sheet name (repeatable)")
    ap.add_argument("--all", action="store_true", help="extract every sheet")
    ap.add_argument("--format", choices=["records", "table"], default="records",
                    help="records = one section per row (best for long text); table = one md table")
    ap.add_argument("--header-row", type=int, help="1-based header row (default: first row with >=2 filled cells)")
    ap.add_argument("--title-col", help="column whose value becomes each record's heading (records format)")
    ap.add_argument("--keep-empty-cols", action="store_true")
    ap.add_argument("--out", help="output file (single sheet)")
    ap.add_argument("--out-dir", help="output directory (one <sheet>.md per sheet)")
    a = ap.parse_args()

    p = Path(a.xlsx)
    if not p.exists():
        sys.exit(f"not found: {p}")
    wb_vals = openpyxl.load_workbook(p, data_only=True)
    wb_form = openpyxl.load_workbook(p, data_only=False)

    if a.list:
        for s in wb_vals.sheetnames:
            print(f"{s}\t{wb_vals[s].dimensions}")
        return

    sheets = wb_vals.sheetnames if a.all else (a.sheet or [])
    if not sheets:
        sys.exit("give --sheet NAME, --all or --list. Sheets: " + ", ".join(wb_vals.sheetnames))
    missing = [s for s in sheets if s not in wb_vals.sheetnames]
    if missing:
        sys.exit(f"unknown sheet(s) {missing}. Available: {wb_vals.sheetnames}")

    chunks = []
    for s in sheets:
        rows, _ = read_rows(wb_vals, wb_form, s)
        md, n, skipped = render(s, rows, a.header_row, a.format, a.title_col, a.keep_empty_cols)
        if md is None:
            print(f"[{s}] empty or no header found - skipped", file=sys.stderr)
            continue
        print(f"[{s}] {n} rows extracted, {skipped} empty rows skipped", file=sys.stderr)
        if a.out_dir:
            d = Path(a.out_dir)
            d.mkdir(parents=True, exist_ok=True)
            (d / f"{slug(p.stem)}__{slug(s)}.md").write_text(md, encoding="utf-8")
        else:
            chunks.append(md)

    if not a.out_dir:
        text = "\n".join(chunks)
        if a.out:
            Path(a.out).write_text(text, encoding="utf-8")
        else:
            sys.stdout.write(text)


if __name__ == "__main__":
    main()
