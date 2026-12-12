---
name: setup
description: Use when Wirepane tools are missing or failing, such as "The Wirepane app isn't open", "No Wirepane canvas is open", "hasn't connected you", "disconnected", "Port … is in use", "doesn't know this agent session" or a timeout, or when the user asks how to install Wirepane or connect Claude to it.
argument-hint: "[the error, or blank to check everything]"
allowed-tools: Bash, PowerShell, Read, mcp__wirepane, mcp__plugin_wirepane_wirepane
---

Check and fix the connection between Claude and Wirepane: $ARGUMENTS

How the pieces fit, and every supported way to connect, is in [references/connecting.md](references/connecting.md). Read it when the user asks how to connect a different client or wants to change their setup.

## Errors and what to do

| The call says | Cause | Do |
|---|---|---|
| No `wirepane` tools at all | The server didn't start, or the app was never installed | Run the checks below |
| "The Wirepane app isn't open." | The app is closed and the command can't open it | Ask the user to open Wirepane, then retry |
| "didn't open within 20 seconds" | The app is starting slowly, or failed to start | Ask the user to open it by hand, then retry |
| "No Wirepane canvas is open. … sign in" | The app is open but no design is showing, or the user isn't signed in | Ask the user to sign in and open a design, then retry |
| "hasn't connected you to the Wirepane canvas" | First call from this app in this folder | Ask the user to click **Connect** on the request card (or next to this session in the agent menu, top-right), then retry |
| "disconnected … (or turned down its request)" | The user clicked Disconnect or Not now | Stop calling Wirepane tools. Continue only when the user says they reconnected |
| "Port … is in use by something other than Wirepane" | Another program holds 39473 | Tell the user; they can set `WIREPANE_PORT` to a free port in their environment and restart both Wirepane and Claude Code |
| "doesn't know this agent session" | The app restarted under a running session | Reconnect the server: `/mcp`, select wirepane, Reconnect. Then retry |
| "The Wirepane tab closed before the tool finished" / "timed out" | The design was closed, or the canvas was busy | Retry once; if it repeats, ask the user to check the app |

Retry a failed call at most once after the user says they fixed it. Don't loop.

## Checks (when tools are missing or the cause is unclear)

Run these and report each result in one line. Use PowerShell on Windows, a POSIX shell on macOS and Linux (if `WIREPANE_HOME` is set, use it in place of `~/.wirepane`):

1. **App installed and opened once:** Windows `Test-Path "$env:USERPROFILE\.wirepane\bin\wirepane.cmd"`, macOS and Linux `test -x ~/.wirepane/bin/wirepane && echo yes`. Missing means Wirepane has never run on this computer: send the user to https://github.com/Saif1803/wirepane-releases/releases/latest (Windows now; the macOS and Linux apps are coming, so on those say it isn't out yet), then ask them to open the app once.
2. **Bridge up:** Windows `& "$env:USERPROFILE\.wirepane\bin\wirepane.cmd" status`, macOS and Linux `~/.wirepane/bin/wirepane status`. It says whether the app is open and which sessions are linked.
3. **Claude's servers:** `claude mcp list`. Look for `wirepane` and `plugin:wirepane:wirepane`. Both listed means two copies are running, so every tool loads twice and the session shows twice in Wirepane: tell the user to remove the user-scope one (`claude mcp remove wirepane -s user`, or **Remove** next to Claude Code in Wirepane's agent setup), which leaves the plugin's.
4. If the server shows as failed, ask the user to run `/mcp` in Claude Code and reconnect `wirepane` (or restart Claude Code after installing the app).

Then make one cheap call, `get_basic_info`, to confirm. Report: connected (with the open file's name and artboard count), or the one thing the user still has to do.
