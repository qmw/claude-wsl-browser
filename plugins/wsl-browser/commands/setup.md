---
description: Check and install what the WSL browser needs (Chromium, system libraries)
---
Run `bash "${CLAUDE_PLUGIN_ROOT}/bin/setup.sh"` with a timeout of at least 5 minutes; the first run downloads Chromium.

- Every line starting with `FIX` is something to solve. Explain it to the user in plain words.
- If it prints a `sudo` command, do not run it yourself: ask the user to run it in a separate WSL terminal, because it needs their password. Afterwards run setup again.
- When it says `Ready.`, open https://example.com with the plugin's browser and ask the user whether they see the window. If the browser tools are not available, tell the user to reconnect the server with `/mcp` or restart the session.
