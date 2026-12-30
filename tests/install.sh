#!/usr/bin/env bash
# EN: install.sh --no-start for every skin, into a temporary home, with a stand-in conky.
# RU: install.sh --no-start для каждого скина, во временную домашнюю папку, с подставным conky.
set -euo pipefail
cd "$(dirname "$0")/.."
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir "$t/bin" "$t/home"
printf '#!/bin/sh\nexit 1\n' > "$t/bin/conky"; chmod +x "$t/bin/conky"
n=0
for d in skins/*/; do
  s=$(basename "$d"); [ "$s" != common ] || continue
  env -u XDG_DATA_HOME HOME="$t/home" PATH="$t/bin:$PATH" ./install.sh "$s" --no-start >/dev/null
  [ -s "$t/home/.conky/$s/$s.conkyrc" ] || { echo "FAIL: $s was not copied" >&2; exit 1; }
  if [ -f "$d$s.lua" ] && grep -q p4c-data.lua "$d$s.lua"; then
    [ -s "$t/home/.conky/$s/p4c-data.lua" ] || { echo "FAIL: $s has no p4c-data.lua" >&2; exit 1; }
  fi
  n=$((n + 1))
done
for bad in nosuchskin ../common; do
  if HOME="$t/home" PATH="$t/bin:$PATH" ./install.sh "$bad" --no-start >/dev/null 2>&1; then echo "FAIL: $bad is accepted" >&2; exit 1; fi
done
echo "install.sh ok ($n skins)"
