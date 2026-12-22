#!/usr/bin/env bash
# Convert .pptx files under ROOT into markdown in ROOT/.graphify-cache/pptx/ (mirrors relative paths).
# Incremental: skips when the .md is newer than the .pptx. Prunes stale .md for deleted decks.
set -euo pipefail
root="$(cd "${1:-.}" && pwd)"
cache="$root/.graphify-cache/pptx"
command -v markitdown >/dev/null || { echo "markitdown not found (pip install 'markitdown[pptx]')" >&2; exit 1; }
mkdir -p "$cache"
conv=0; skip=0; fail=0
while IFS= read -r -d '' f; do
  rel="${f#"$root"/}"; out="$cache/${rel%.pptx}.md"
  if [[ -f "$out" && "$out" -nt "$f" ]]; then skip=$((skip+1)); continue; fi
  mkdir -p "$(dirname "$out")"
  if markitdown "$f" -o "$out" 2>/dev/null; then conv=$((conv+1)); else rm -f "$out"; fail=$((fail+1)); echo "FAILED: $rel" >&2; fi
done < <(find "$root" \( -name node_modules -o -name .git -o -name graphify-out -o -name .graphify-cache \) -prune -o -type f -iname '*.pptx' ! -name '~$*' -print0)
# prune orphans
while IFS= read -r -d '' m; do
  rel="${m#"$cache"/}"; [[ -f "$root/${rel%.md}.pptx" ]] || rm -f "$m"
done < <(find "$cache" -type f -name '*.md' -print0)
echo "pptx -> md: converted=$conv unchanged=$skip failed=$fail (cache: $cache)"
