# Shared by launch.sh and setup.sh. Source it; it prints nothing to stdout (launch.sh speaks MCP there).

# Pinned so the MCP server and the Chromium build that setup.sh installs always match.
MCP_PACKAGE="@playwright/mcp@${WSL_BROWSER_MCP_VERSION:-0.0.88}"

# Put a Linux node + npx on PATH. Claude Code often starts MCP servers without nvm/fnm/volta loaded,
# and WSL may expose the Windows node under /mnt, which cannot drive a Linux browser.
find_node() {
  local dir
  while IFS= read -r dir; do
    case "$dir" in "" | /mnt/*) continue ;; esac
    if [ -x "$dir/node" ] && [ -x "$dir/npx" ]; then
      export PATH="$dir:$PATH"
      return 0
    fi
  done < <(
    printf '%s\n' "$PATH" | tr ':' '\n'
    ls -d "${NVM_DIR:-$HOME/.nvm}"/versions/node/*/bin 2>/dev/null | sort -rV
    ls -d "${FNM_DIR:-$HOME/.local/share/fnm}"/node-versions/*/installation/bin 2>/dev/null | sort -rV
    echo "${VOLTA_HOME:-$HOME/.volta}/bin"
  )
  return 1
}

# Absolute path of the Playwright CLI that belongs to the pinned MCP package.
playwright_cli() {
  npx -y --package="$MCP_PACKAGE" -c 'readlink -f "$(command -v playwright)"' </dev/null
}
