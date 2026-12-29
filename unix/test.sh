#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# test.sh [real]: the online setup with a made-up release on this computer; `real`: with the newest
# one of the internet as well, into a folder of its own.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d); port=47912; bad=0; mac=; [ "$(uname -s)" != Darwin ] || mac=1
trap 'kill $server 2> /dev/null || true; rm -rf "$work"' EXIT
check() { if [ "$2" = "$3" ]; then echo "ok      $1"; else echo "WRONG   $1: $2, not $3"; bad=1; fi; }
sums() { (cd "$1" && if command -v sha256sum > /dev/null; then sha256sum Wusel-Engine-*; else shasum -a 256 Wusel-Engine-*; fi > SHA256SUMS); }

mkdir -p "$work/release" "$work/home" "$work/tmp" "$work/pack/wusel-engine-1.2.3-linux-x86_64" "$work/pack/Wusel Engine.app/Contents"
cat > "$work/pack/wusel-engine-1.2.3-linux-x86_64/wusel-engine-setup" <<E2
#!/bin/sh
echo "\$*" > "$work/started"
E2
chmod +x "$work/pack"/*/wusel-engine-setup
echo new > "$work/pack/Wusel Engine.app/Contents/what"
tar -czf "$work/release/Wusel-Engine-Linux.tar.gz" -C "$work/pack" wusel-engine-1.2.3-linux-x86_64
[ -z "$mac" ] || ditto -c -k --keepParent "$work/pack/Wusel Engine.app" "$work/release/Wusel-Engine-macOS.zip"
sums "$work/release"
python3 windows/made-up-release.py $port "$work/release" > /dev/null 2>&1 & server=$!
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$port/good/SHA256SUMS" && break; sleep .1; done

# (from a pipe, as people start it)
run() { how=$1; shift; rm -f "$work/started"; code=0
  HOME="$work/home" TMPDIR="$work/tmp" WUSEL_LANG=${lang:-en} WUSEL_RELEASES="http://127.0.0.1:$port/$how" \
    ${shell:-sh} -s -- "$@" < unix/Wusel-Engine-Online-Setup.sh > "$work/says" 2>&1 || code=$?; }
for shell in sh dash bash; do
  command -v $shell > /dev/null || continue
  mkdir -p "$work/apps/Wusel Engine.app"; echo old > "$work/apps/Wusel Engine.app/old"
  run good --silent --to "$work/apps"
  check "$shell: it ends well" $code 0
  if [ -n "$mac" ]; then
    check "$shell: the new one is there" "$(cat "$work/apps/Wusel Engine.app/Contents/what")" new
    check "$shell: the old one is gone" "$(ls "$work/apps/Wusel Engine.app")" Contents
  else
    check "$shell: the setup starts" "$(cat "$work/started")" "--silent --to $work/apps"
  fi
  run wrong --silent --to "$work/apps"
  check "$shell: a damaged file is refused" "$code $(tail -1 "$work/says")" "1 What was loaded is damaged. Please try again."
  check "$shell: and nothing starts" "$(ls "$work/started" 2> /dev/null)" ""
  lang=de_DE.UTF-8 run gone
  check "$shell: nothing there, in German" "$code $(tail -1 "$work/says" | grep -c "^Die neueste Version konnte nicht geladen werden\.")" "1 1"
  check "$shell: nothing is left behind" "$(ls -A "$work/tmp")" ""
done
if [ "${1:-}" = real ]; then
  code=0; HOME="$work/home" XDG_DATA_HOME="$work/home/data" WUSEL_HOME="$work/home/w" WARPZONE_HOME="$work/home/z" sh unix/Wusel-Engine-Online-Setup.sh --silent --to "$work/real" || code=$?
  check "the newest version installs itself" $code 0
  if [ -n "$mac" ]; then at="$work/real/Wusel Engine.app/Contents/MacOS"; else at=$work/real; fi
  ls -la "$at"
  check "and the program is there" "$([ -x "$at/wusel-engine" ] && echo yes)" yes
fi
exit $bad
