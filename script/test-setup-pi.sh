#!/bin/sh
# Tests script/setup-pi against a fixture repo and a temporary HOME.
SRC=$(cd "$(dirname "$0")" && pwd -P)
T=$(mktemp -d) && T=$(cd "$T" && pwd -P)
trap 'rm -r "$T"' EXIT

REPO="$T/repo"
PI="$REPO/config/pi"
H="$T/home"
P="$H/.pi/profiles"
FAILED=0

fail() { echo "FAIL: $1"; FAILED=1; }
linked() { [ "$(readlink "$P/$1")" = "$PI/$2" ] || fail "$1 is not linked to $2"; }
count_backups() { find "$H" -name '*.bak-*' | wc -l | tr -d ' '; }
snapshot() { find "$H" -type l -exec ls -l {} + | awk '{print $(NF-2), $NF}' | sort; }

mkdir -p "$REPO/script" "$PI/shared" "$PI/kit" "$PI/unipi" "$PI/sdlc-factory/extensions/rtk" "$P/unipi"
cp "$SRC/setup-pi" "$REPO/script/" 2>/dev/null
echo '{}' >"$PI/shared/models.json"
echo '{}' >"$PI/shared/permissions.json"
echo '{}' >"$PI/kit/package.json"
echo '{}' >"$PI/unipi/settings.json"
echo '{}' >"$PI/sdlc-factory/keybindings.json"
echo '{}' >"$PI/sdlc-factory/extensions/rtk/config.json"
echo 'old settings' >"$P/unipi/settings.json"
echo 'foreign' >"$T/foreign.json"
ln -s "$T/foreign.json" "$P/unipi/models.json"

HOME="$H" sh "$REPO/script/setup-pi" >/dev/null || fail "first run exited non-zero"

linked unipi/settings.json unipi/settings.json
linked unipi/models.json shared/models.json
linked unipi/permissions.json shared/permissions.json
linked sdlc-factory/models.json shared/models.json
linked sdlc-factory/permissions.json shared/permissions.json
linked sdlc-factory/keybindings.json sdlc-factory/keybindings.json
linked sdlc-factory/extensions/rtk/config.json sdlc-factory/extensions/rtk/config.json
[ "$(cat "$P"/unipi/settings.json.bak-* 2>/dev/null)" = "old settings" ] || fail "regular file not backed up"
[ "$(readlink "$P"/unipi/models.json.bak-* 2>/dev/null)" = "$T/foreign.json" ] || fail "foreign link not backed up"
[ "$(cat "$T/foreign.json")" = "foreign" ] || fail "foreign link destination changed"
[ ! -e "$P/unipi/keybindings.json" ] || fail "invented unipi/keybindings.json"
[ ! -e "$P/kit" ] && [ ! -e "$P/shared" ] || fail "kit or shared treated as a profile"

before=$(snapshot)
backups=$(count_backups)
(cd / && HOME="$H" sh "$REPO/script/setup-pi" >/dev/null) || fail "second run exited non-zero"
[ "$(snapshot)" = "$before" ] || fail "second run changed links"
[ "$(count_backups)" = "$backups" ] || fail "second run added backups"

echo '{"changed":true}' >"$P/unipi/settings.json"
[ "$(snapshot)" = "$before" ] || fail "write through link changed links"
grep -q changed "$PI/unipi/settings.json" || fail "write did not reach the repo"

# setup-codemie against a fake npm: it records installs and remembers the version
BIN="$T/bin"
mkdir -p "$BIN"
cat >"$BIN/npm" <<'STUB'
#!/bin/sh
case $1 in
  ls) [ "$(cat "$STATE/installed" 2>/dev/null)" = "$3" ] ;;
  install) echo "$3" >>"$STATE/log"; echo "$3" >"$STATE/installed" ;;
esac
STUB
chmod +x "$BIN/npm"
export STATE="$T"
cp "$SRC/setup-codemie" "$REPO/script/" 2>/dev/null

HOME="$H" PATH="$BIN:/usr/bin:/bin" sh "$REPO/script/setup-pi" >/dev/null || fail "setup-pi with codemie exited non-zero"
grep -q '^@codemieai/code@[0-9]*\.[0-9]*\.[0-9]*$' "$T/log" 2>/dev/null || fail "setup-pi did not install a pinned codemie"
PATH="$BIN:/usr/bin:/bin" sh "$REPO/script/setup-codemie" >/dev/null || fail "second setup-codemie exited non-zero"
[ "$(wc -l <"$T/log" 2>/dev/null | tr -d ' ')" = 1 ] || fail "setup-codemie reinstalled the same version"
echo '@codemieai/code@0.0.1' >"$T/installed"
PATH="$BIN:/usr/bin:/bin" sh "$REPO/script/setup-codemie" >/dev/null || fail "upgrade exited non-zero"
[ "$(wc -l <"$T/log" 2>/dev/null | tr -d ' ')" = 2 ] || fail "setup-codemie did not replace another version"
out=$(PATH="/nonexistent" /bin/sh "$REPO/script/setup-codemie") || fail "missing npm must not be fatal"
case $out in *WARN*) ;; *) fail "missing npm gave no warning" ;; esac

[ "$FAILED" = 0 ] && echo "PASS"
exit "$FAILED"
