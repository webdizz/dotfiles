---
name: xlsx-sheet-to-markdown
description: Use when the user wants text from a specific tab/sheet of an Excel (.xlsx) workbook extracted into Markdown, re-extracted after edits, or prepared for indexing (e.g. before /graphify). Works for any sheet (Q&A, scope, risks, rate cards). Do not write ad-hoc pandas/openpyxl code; run the bundled script.
---

# xlsx-sheet-to-markdown

Deterministic sheet to Markdown extraction. Reads cells directly, so nothing is lost to truncated output, and it reports how many rows it wrote.

## Usage

Script: `xlsx_sheet_to_md.py` in this skill's directory

1. List tabs: `xlsx_sheet_to_md.py book.xlsx --list`
2. Extract one tab: `xlsx_sheet_to_md.py book.xlsx --sheet "QnA" --out QnA.md`
3. Extract every tab: `xlsx_sheet_to_md.py book.xlsx --all --out-dir .graphify-cache/xlsx`
4. Check the stderr summary (`[QnA] 16 rows extracted, 9 empty rows skipped`) and report that number to the user.

## Options

- `--format records` (default): one `##` section per row, `**Column:** value`. Best for long or multi-line text such as questions and descriptions.
- `--format table`: one Markdown table. Best for numeric or short-cell sheets (rate cards, scope).
- `--title-col NAME`: column used as each record's heading (default: first column).
- `--header-row N`: set when the header is not the first row with 2+ filled cells.
- `--keep-empty-cols`: keep columns with no data.

## Behaviour to rely on

- Auto-number columns (`=ROW()-...`) are ignored when deciding if a row is empty, so trailing numbered blanks are skipped. Other formulas are kept (their cached values).
- Blank cells in records are shown as `(empty)`, so a missing "Asked By" or "Response" stays visible instead of silently disappearing.
- Cached formula results are used. If a workbook was never saved by Excel, formula cells may come out empty.
- Merged cells give their value only in the top-left cell. Charts, images and comments are not extracted.

## After extracting for graphify

Write output into the corpus, then rebuild with `graphify . --update --force`. If the model returns one coarse node per file, see the project memory on injecting per-row nodes.
