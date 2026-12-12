# Wirepane Claude Code plugin: plan

Status as of 2026-12-12: v0.4.0 is pushed to the public repo `wirepane/wirepane-plugin`, and v0.4.4 points every link at it (moved from Saif1803 to the wirepane GitHub org before submitting; `wirepane-releases` stays under Saif1803 for now) (`claude plugin validate --strict` passes for the plugin and the marketplace, and the directory checks find nothing). The plugin targets Windows, macOS and Linux. The Wirepane app is out for Windows only so far; the macOS and Linux apps are coming, and the plugin's POSIX sh launcher and setup check will work with them unchanged (not yet run on a real Mac). Not yet submitted to Anthropic's plugin directory.

## What's here

```
.claude-plugin/marketplace.json   marketplace "wirepane" (repo root = marketplace)
wirepane/
  .claude-plugin/plugin.json      manifest (name "wirepane", icon from the app's 1024px icon)
  .claude-plugin/icon.png
  .mcp.json                       Wirepane MCP server: runs scripts/wirepane-mcp
  scripts/wirepane-mcp            launcher for macOS/Linux (POSIX sh, must stay executable and LF)
  scripts/wirepane-mcp.cmd        launcher for Windows (Claude Code picks it over the sh file)
  hooks/hooks.json                SessionStart: check-setup.sh (sh, Git Bash) or check-setup.ps1 (PowerShell); silent unless the app is missing
  LICENSE                         Apache-2.0 (also at the repo root)
  agents/designer.md              wirepane:designer subagent
  skills/best-practices/          loaded by Claude for any canvas work: craft, costs, gaps (+ references/markup-quickref.md)
  skills/design/                  /wirepane:design
  skills/redesign/                /wirepane:redesign
  skills/recreate/                /wirepane:recreate
  skills/flow/                    /wirepane:flow
  skills/diagram/                 /wirepane:diagram
  skills/review/                  /wirepane:review
  skills/theme/                   /wirepane:theme
  skills/team/                    /wirepane:team
  skills/implement/               /wirepane:implement
  skills/setup/                   /wirepane:setup (+ references/connecting.md: every way to connect)
  README.md
```

Install id: `wirepane@wirepane`.

## How it works, and what we learned

- **MCP server.** `.mcp.json` runs `${CLAUDE_PLUGIN_ROOT}/scripts/wirepane-mcp mcp`. On Windows, Claude Code resolves that extension-less path to `wirepane-mcp.cmd` (even with the sh file of the same name next to it); elsewhere it runs the sh script. Both start the agent command the Wirepane app writes (`~/.wirepane/bin/wirepane`, or `wirepane.cmd` on Windows; `WIREPANE_HOME` moves it), so users need no Node or npm package, tool calls can open the app, and the Connect card works as before. When the command is missing they exit with a message on stderr.
- **Why not one path in `.mcp.json`.** Tested on Claude Code 2.1.337 (Windows): `${VAR:-default}` works, but a default isn't expanded (`${A:-${B}}` stays literal), `~` isn't expanded, `HOME` isn't set when Claude Code starts from PowerShell, and there are no per-OS fields. A launcher inside the plugin is the only form that works everywhere.
- **Duplicates.** Claude Code merges a plugin server with a user entry only when the resolved command and args match exactly. The plugin's launcher path never matches the app's **Add to Claude Code** entry, so with both installed every tool loads twice and the session shows twice in Wirepane. The app's agent setup now detects the plugin (enabled in `~/.claude/settings.json`, installed for the user in `~/.claude/plugins/installed_plugins.json`): it shows "Added by the Wirepane plugin", and with both it offers **Remove** for the extra entry. The README and the setup skill say the same.
- **Setup check on every shell.** The hook is one shell-form line: `exec sh check-setup.sh; powershell -File check-setup.ps1; exit 0`. Under sh (macOS, Linux) or Git Bash, `exec` hands the shell to the sh script, so PowerShell never runs. Under PowerShell (Windows without Git Bash), `exec` isn't a command: it writes an error to stderr and the line goes on to the .ps1. Exit code 0 either way, so a missing piece never shows as a failed hook.
- **Tool names.** The plugin's server gives `mcp__plugin_wirepane_wirepane__*`; a user entry from the app's button gives `mcp__wirepane__*`. The skills' `allowed-tools` lists both, so they work either way.
- **Validation.** `claude plugin validate ./wirepane --strict` and `claude plugin validate . --strict` (the marketplace) both pass, including the directory checks (license, declared hosts). `--strict` needs `version`, so keep it and bump it on every release. `engines` asks for Claude Code 2.1.328+ (the first with `network`); `network.hosts` lists 127.0.0.1, the bridge.
- **Line endings and modes.** The directory refuses any `.gitattributes` text/eol rule without `eol=lf`, because installed files could then differ from what it validated (`* text=auto` counts). So every text rule says `eol=lf` (sh, .ps1 and everything else), and `.cmd` is `-text`: stored byte for byte with CRLF, which cmd.exe needs for `goto` labels. If you edit the .cmd, keep it CRLF before committing (since 0.4.5). The two sh files are staged with mode 100755 (`git add --chmod=+x`); keep it, or macOS can't run the launcher.
- **Local testing.** `claude --plugin-dir ./wirepane` loads it for one session. `claude --plugin-dir ./wirepane mcp list` shows which servers load. `/reload-plugins` picks up edits in a running session.
- **Shell tip.** The Bash tool collapses `\\` in heredocs and printf. Write JSON that contains backslashes with node or the Write tool.

## Next steps

### 1. Publish (the plugin's own repo)

- [x] Create the public repo `wirepane/wirepane-plugin` and push this folder. Keep `wirepane-releases` for installers only.
- [x] Update `homepage`, `repository` and the README's install commands to the new repo (0.4.1). Added `documentationUrl`, `supportUrl` (GitHub issues) and a root README.
- [x] License: Apache-2.0 (chosen 2026-12-10), in `LICENSE` and plugin.json.
- [ ] Before each release, run `claude plugin validate --strict` (a GitHub Action can do this). Bump `version` on every release, or users see "already at the latest version".

Users would then install it with:

```
claude plugin marketplace add wirepane/wirepane-plugin
claude plugin install wirepane@wirepane
```

### 2. Day-to-day use

- [x] **Fewer permission prompts.** Done in 0.2.0 (`allowed-tools: mcp__wirepane, mcp__plugin_wirepane_wirepane`). Pre-approve the Wirepane tools in the skills' `allowed-tools` (both name prefixes), so designing doesn't stop for "allow?" on every call. Small change, big payoff.
- [x] **Designer subagent (`agents/designer.md` → `wirepane:designer`).** Canvas work runs in its own context (screenshots and markup are heavy) and returns a short summary, keeping the main coding chat clean. Probably the most valuable addition for Claude Code users.
- [x] **Setup check when a session starts.** Done in 0.2.0, on every shell and platform since 0.4.0 (see "Setup check on every shell" above). A small SessionStart hook that notices when the Wirepane app isn't set up (no `~/.wirepane/bin/wirepane`, or `wirepane.cmd` on Windows) and says where to get it, instead of a failed server with no explanation in `/mcp`.



### 3. More skills

- [x] **`/wirepane:recreate`**: match a screenshot or URL on the canvas, using the method from the benchmarks (measure with `get_layout`, compare y values section by section, fix the first section that drifts).
- [x] **`/wirepane:flow`**: a multi-screen click-through prototype (create every artboard first, then link them with `navigate`).
- [x] **`/wirepane:review`**: critique an artboard for contrast, hierarchy, spacing and missing empty, loading and error states.
- [x] Also added in 0.2.0: `best-practices`, `diagram`, `theme`, `team`, `setup`.
- [ ] Check that skills trigger when they should, with `claude plugin eval` (not done yet: the skill wording is based on the benchmark findings in the wirepane repo, not on eval runs).
- [ ] Keep `best-practices` "Known gaps" in step with the app: remove a row when the app fixes it (trailing button icon, `update_node` data-hidden, logo tiles, checkbox color).

### 4. Distribution

- [ ] **Install from the app.** Change the app's "Add to Claude Code" button to install the plugin (`claude plugin marketplace add …` + `claude plugin install wirepane@wirepane`). This is a change in the main wirepane repo.
- [ ] **Anthropic's plugin directory.** Needs a paid claude.ai plan (submit at claude.ai/directory/manage) and a license (done). `documentationUrl`, `supportUrl` and `privacyPolicyUrl` (https://wirepane.design/privacy, since 0.4.2) are set. Ready to submit.
- [x] **Mac support (plugin side).** Done in 0.4.0: one launcher per platform inside the plugin. What's left is on the app side: a macOS build or CLI that writes `~/.wirepane/bin/wirepane`.
