# claude-wsl-browser

A real, visible browser for [Claude Code](https://code.claude.com) running inside WSL2. Claude opens pages and clicks; you watch the window on your Windows desktop and log in yourself when a site asks for it.

Claude Code's own Chrome integration [isn't supported in WSL](https://code.claude.com/docs/en/chrome). This plugin runs Microsoft's [Playwright MCP](https://github.com/microsoft/playwright-mcp) instead, with a Linux Chromium that WSLg shows as a normal window. Playwright does the real work. The plugin takes care of the WSL part:

- finds Node from nvm, fnm or volta, which Claude Code often can't see when it starts MCP servers, and skips the Windows Node under `/mnt/c`
- uses Playwright's Chromium, because Playwright MCP looks for an installed Google Chrome by default
- checks for missing system libraries and gives you the exact command that installs them
- keeps a separate browser profile for each project, so you stay logged in between sessions
- keeps page snapshots out of git (through `.git/info/exclude`), since they can contain anything on screen
- tells Claude to leave logins, payments and terms to you, and not to print secrets in chat

Unofficial: not affiliated with Anthropic or Microsoft.

## Requirements

- WSL2 with WSLg (Windows 11, or Windows 10 with a current WSL from the Microsoft Store)
- Node.js 20+ installed inside WSL
- A distribution [supported by Playwright](https://playwright.dev/docs/intro#system-requirements). Developed on Ubuntu 26.04.

## Install

In Claude Code:

```
/plugin marketplace add qmw/claude-wsl-browser
/plugin install wsl-browser@claude-wsl-browser
```

Restart Claude Code, then run:

```
/wsl-browser:setup
```

It downloads Chromium and tells you if anything is missing. If it shows a `sudo` command, run that in a separate terminal.

Then just ask, for example: *"open the Grafana login page, I'll sign in, then find the alerts that fired last night"*.

## Settings

Set these environment variables before starting Claude Code:

| Variable | Effect |
|---|---|
| `WSL_BROWSER_ISOLATED=1` | Keep nothing on disk; every session starts logged out |
| `WSL_BROWSER_PROFILE=/path` | Use this browser profile folder instead of one per project |
| `WSL_BROWSER_HEADLESS=1` | No window |
| `WSL_BROWSER_MCP_VERSION=x.y.z` | Another `@playwright/mcp` version (run setup again afterwards) |

## Good to know

- **It is not your Windows Chrome.** Your bookmarks, passwords and logins are not there.
- **Google may refuse the login** ("This browser or app may not be secure"), because the browser is automated. Do that step in your normal browser.
- **Claude can act in every account you log into here.** Log in only where you want its help. Claude Code's permission prompts still apply.
- **Web pages can contain text meant to trick an AI.** Keep an eye on the window when sensitive accounts are open.
- **Profiles hold login cookies.** They are in `~/.cache/claude-wsl-browser/profiles`. Delete that folder to log out everywhere.
- **One session per project at a time** can use the saved profile. For a second one, set `WSL_BROWSER_ISOLATED=1`.

## Development

```
claude plugin validate .
node test/smoke.mjs            # headless; HEADED=1 shows the window
```

## License

MIT
