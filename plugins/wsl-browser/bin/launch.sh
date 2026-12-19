#!/usr/bin/env bash
# Starts Playwright MCP with a visible Chromium. stdout belongs to the MCP protocol: log to stderr only.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

if ! find_node; then
  echo "[wsl-browser] No Linux Node.js found. Install Node 20+ inside WSL (e.g. with nvm), then reconnect." >&2
  exit 1
fi

# Page snapshots land in ./.playwright-mcp and can contain anything shown on screen, API keys included.
# Keep them out of commits through the repo's local exclude file, without touching .gitignore.
if exclude=$(git rev-parse --git-path info/exclude 2>/dev/null); then
  if ! grep -qsxF '.playwright-mcp/' "$exclude"; then
    { mkdir -p "$(dirname "$exclude")" && echo '.playwright-mcp/' >>"$exclude"; } 2>/dev/null || true
  fi
fi

args=(--browser chromium)
if [ "${WSL_BROWSER_ISOLATED:-0}" = 1 ]; then
  args+=(--isolated)
else
  # One profile per project: logins survive restarts but are not shared between projects.
  id="$(basename "$PWD" | tr -c 'A-Za-z0-9._\n-' '_')-$(printf '%s' "$PWD" | cksum | cut -d' ' -f1)"
  profile="${WSL_BROWSER_PROFILE:-${XDG_CACHE_HOME:-$HOME/.cache}/claude-wsl-browser/profiles/$id}"
  mkdir -p "$profile" && chmod 700 "$profile"
  args+=(--user-data-dir "$profile")
fi
[ "${WSL_BROWSER_HEADLESS:-0}" = 1 ] && args+=(--headless)

exec npx -y "$MCP_PACKAGE" "${args[@]}" "$@"
