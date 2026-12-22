---
name: graphify-pptx
description: Use before running /graphify (or graphify update) on a folder that contains .pptx files. Graphify cannot extract PowerPoint, so this converts decks to markdown in .graphify-cache/pptx/ so they get included in the graph.
---

# graphify + pptx

Graphify supports only .docx/.xlsx among Office formats. Pre-convert decks first.

1. Run the converter on the corpus root:
   `<this skill's directory>/pptx_to_md.sh <root>`
   (incremental; mirrors paths into `<root>/.graphify-cache/pptx/`; removes stale output)
2. Run graphify as usual on `<root>`; the `.md` files are picked up as documents.
3. Tell the user how many decks were converted/failed. Suggest adding `.graphify-cache/` to `.gitignore`.

Notes: slide text, tables and speaker notes come through; images/charts are not described. Requires `markitdown` with pptx support (installed via mise python).
