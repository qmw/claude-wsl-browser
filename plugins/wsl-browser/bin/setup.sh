#!/usr/bin/env bash
# Checks everything the browser needs and downloads Chromium. Never runs sudo: it prints the command instead.
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
problems=0
ok() { echo "ok    $*"; }
bad() { echo "FIX   $*"; problems=$((problems + 1)); }

if grep -qi microsoft /proc/version 2>/dev/null; then ok "running in WSL"; else echo "note  not WSL: this should still work on a Linux desktop"; fi

if [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
  ok "display available (DISPLAY=${DISPLAY:-} WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-})"
else
  bad "no display. Run 'wsl --update' and then 'wsl --shutdown' in Windows PowerShell to get WSLg"
fi

if ! find_node; then
  bad "no Linux Node.js. Install Node 20+ inside WSL, e.g. with https://github.com/nvm-sh/nvm"
  exit 1
fi
ok "node $(node --version) ($(command -v node))"

cli=$(playwright_cli) && [ -f "$cli" ] || { bad "could not download $MCP_PACKAGE with npx"; exit 1; }
ok "$MCP_PACKAGE"

if ! out=$(node "$cli" install chromium 2>&1); then
  bad "Chromium download failed:"; echo "$out" | tail -5
  exit 1
fi
dir=$(node "$cli" install --dry-run chromium 2>/dev/null | sed -n 's/^ *Install location: *//p' | head -1)
chrome=$(find "$dir" -maxdepth 2 -name chrome -type f 2>/dev/null | head -1)
if [ -z "$chrome" ]; then
  bad "Chromium not found in $dir"
  exit 1
fi
ok "Chromium ($chrome)"

missing=$(ldd "$chrome" 2>/dev/null | awk '/not found/ {print $1}' | sort -u)
if [ -n "$missing" ]; then
  bad "missing system libraries: $(echo $missing)"
  echo
  echo "Run this in a separate WSL terminal (it asks for your sudo password):"
  echo "  sudo \"$(command -v node)\" \"$cli\" install-deps chromium"
else
  ok "system libraries"
fi

echo
if [ "$problems" = 0 ]; then echo "Ready."; else echo "$problems thing(s) to fix, then run setup again."; exit 1; fi
