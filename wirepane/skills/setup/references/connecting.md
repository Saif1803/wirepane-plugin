# Connecting Claude to Wirepane

## How it works

```
Claude ──stdio MCP──▶ wirepane mcp ──▶ bridge in the Wirepane app (127.0.0.1:39473) ──▶ open design (canvas tab)
```

- The Wirepane desktop app writes a stable command every time it starts: `~/.wirepane/bin/wirepane` on macOS and Linux, `%USERPROFILE%\.wirepane\bin\wirepane.cmd` on Windows. It always points at the installed app, so a config that runs it never goes stale.
- `wirepane mcp` is a stdio MCP server. Claude starts it with the session and it exits with the session.
- With the app closed, the first real tool call opens it and waits up to 20 s. Starting Claude or listing tools never opens it.
- Tool calls run inside the open design in the app. Nothing leaves the computer. The bridge listens only on loopback.
- `wirepane status` shows whether the bridge is up and which sessions are linked.

## Consent

- Every running session shows in Wirepane's agent menu (top-right) as available, named by app and project folder. It can't read or edit anything until the user clicks **Connect**.
- A call from a session that isn't connected shows a request card with **Connect** and **Not now**. The call waits up to 90 s.
- Connect is remembered per app and project folder in `~/.wirepane/connections.json` (`%USERPROFILE%\.wirepane\connections.json` on Windows). **Disconnect** forgets it and refuses that session's calls.
- Several agents sharing one session (subagents) tell Wirepane apart by the `as` argument on every tool call.

## Ways to connect

### 1. This plugin (recommended for Claude Code)

```
claude plugin marketplace add Saif1803/wirepane-releases
claude plugin install wirepane@wirepane
```

It adds the Wirepane MCP server, the `/wirepane:*` skills, the designer subagent and a setup check. The server runs the plugin's `scripts/wirepane-mcp` (`wirepane-mcp.cmd` on Windows), which starts the command the app wrote, so one plugin works on every platform. Its tools are named `mcp__plugin_wirepane_wirepane__*`.

Don't also keep option 2. Claude Code only merges servers whose commands match exactly, and the plugin's doesn't match the app's entry, so with both every tool loads twice (`mcp__wirepane__*` and `mcp__plugin_wirepane_wirepane__*`) and the session shows up twice in Wirepane's agent menu. Remove the entry with `claude mcp remove wirepane -s user`, or **Remove** next to Claude Code in Wirepane's agent setup, which says when the plugin is installed.

### 2. The app's "Add to Claude Code" button

In Wirepane: agent menu → **Add to Claude Code**. It runs:

```
claude mcp add --scope user wirepane -- cmd /c %USERPROFILE%\.wirepane\bin\wirepane.cmd mcp   # Windows
claude mcp add --scope user wirepane -- ~/.wirepane/bin/wirepane mcp                        # macOS / Linux (the app writes the full path)
```

Tools only, for every project. No skills. Use it instead of the plugin, not next to it. If the menu says Claude Code "uses an older Wirepane setup", click **Update**.

### 3. Shared with a team, in one repository

Commit a project `.mcp.json`. Each teammate needs the app installed. This entry is for Windows; on macOS and Linux the command is `${HOME}/.wirepane/bin/wirepane` with args `["mcp"]`. A team on mixed platforms is better served by the plugin, which handles both.

```json
{
  "mcpServers": {
    "wirepane": { "command": "cmd", "args": ["/c", "${USERPROFILE}\\.wirepane\\bin\\wirepane.cmd", "mcp"] }
  }
}
```

### 4. Direct HTTP (while the app is open)

```
claude mcp add --transport http --scope user wirepane http://127.0.0.1:39473/mcp
```

For clients that can't spawn a command. It can't open the app on a call, and a client that holds no listening stream is dropped from the agent menu after 2 minutes without requests.

### 5. Claude Desktop (Chat tab) and other MCP apps

The app's agent menu shows a JSON snippet with the full path. For Claude Desktop it goes in `claude_desktop_config.json` (Windows shown; on macOS the command is `/Users/<you>/.wirepane/bin/wirepane` with args `["mcp"]`):

```json
{
  "mcpServers": {
    "wirepane": { "command": "cmd", "args": ["/c", "C:\\Users\\<you>\\.wirepane\\bin\\wirepane.cmd", "mcp"] }
  }
}
```

The Claude desktop app's Code tab runs Claude Code, so options 1–4 apply there.

### 6. A development checkout of Wirepane

From the wirepane repository: `node packages/wirepane/bin/wirepane.mjs mcp` (or the older `bin/wirepane-mcp.mjs`). It links to the running app's bridge but can't open the app.

## Settings

| Variable | Default | Effect |
|---|---|---|
| `WIREPANE_PORT` | 39473 | The bridge port. Set it in both the agent's environment and Wirepane's |
| `WIREPANE_HOME` | `~/.wirepane` (`%USERPROFILE%\.wirepane` on Windows) | Where the command and `connections.json` live. The plugin's launcher and setup check follow it too |

## Platform

The plugin runs on Windows, macOS and Linux. Claude Code starts `scripts/wirepane-mcp`: a `.cmd` file on Windows, a POSIX shell script elsewhere. Both start the agent command Wirepane wrote on that computer and fail with a clear message when it's missing. The setup check runs `hooks/check-setup.sh` under sh or Git Bash, and `hooks/check-setup.ps1` under PowerShell.

The Wirepane installer is Windows-only for now, so on macOS and Linux the command exists only where Wirepane has already run.
