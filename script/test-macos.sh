#!/bin/sh
# Tests the checksum skip of script/macos with system commands stubbed and a temporary HOME.
SRC=$(cd "$(dirname "$0")" && pwd -P)
T=$(mktemp -d) && T=$(cd "$T" && pwd -P)
trap 'rm -r "$T"' EXIT

H="$T/home"
BIN="$T/bin"
LOG="$T/calls"
STATE="$H/.local/state/dotfiles/macos.sha256"
FAILED=0

mkdir -p "$H" "$BIN"
cp "$SRC/macos" "$T/macos"
for cmd in defaults sudo killall osascript; do
  printf '#!/bin/sh\necho "%s $*" >>"%s"\n' "$cmd" "$LOG" >"$BIN/$cmd"
  chmod +x "$BIN/$cmd"
done

fail() { echo "FAIL: $1"; FAILED=1; }
run() { : >"$LOG"; env -u XDG_STATE_HOME HOME="$H" PATH="$BIN:$PATH" bash "$T/macos" "$@" >"$T/out" 2>&1; }
applied() { grep -q '^defaults write' "$LOG"; }
stored() { [ "$(cat "$STATE" 2>/dev/null)" = "$(shasum -a 256 "$T/macos" | awk '{print $1}')" ]; }

run || fail "first run exited non-zero"
applied || fail "first run did not apply"
stored || fail "first run did not store the checksum"

run || fail "unchanged run exited non-zero"
[ -s "$LOG" ] && fail "unchanged run still called system commands"

run --force || fail "forced run exited non-zero"
applied || fail "--force did not apply"

echo '# changed' >>"$T/macos"
run || fail "changed run exited non-zero"
applied || fail "changed script did not apply"
stored || fail "changed run did not update the checksum"

# sudo refused: nothing applied, nothing recorded
printf '#!/bin/sh\nexit 1\n' >"$BIN/sudo"
echo '# changed again' >>"$T/macos"
run && fail "run without sudo exited zero"
applied && fail "run without sudo still applied"
stored && fail "run without sudo stored the checksum"

[ "$FAILED" -eq 0 ] && echo "OK"
exit "$FAILED"
