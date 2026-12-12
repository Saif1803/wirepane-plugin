#!/bin/sh
# SessionStart check for the Wirepane plugin, run by sh on macOS and Linux and by
# Git Bash on Windows (Claude Code runs one-line hook commands there). Prints nothing
# when the Wirepane app has written its agent command, so a normal session pays
# no context for it. When the command is missing, the plugin's MCP server can't
# start, and this tells Claude why and what the user should do.
base="${WIREPANE_HOME:-$HOME/.wirepane}"
case "$(uname -s 2>/dev/null)" in
  MINGW*|MSYS*|CYGWIN*) cmd="$base/bin/wirepane.cmd"; note= ;;
  *) cmd="$base/bin/wirepane"; note=" If that release has no build for this system yet, say the macOS and Linux apps are coming and the plugin will work once one is installed." ;;
esac
[ -f "$cmd" ] && exit 0
echo "Wirepane plugin: Wirepane's agent command ($cmd) is missing, so the Wirepane MCP tools won't load. Wirepane writes it the first time the app runs on this computer. If the user asks for anything on the Wirepane canvas, tell them to install the Wirepane app (https://github.com/Saif1803/wirepane-releases/releases/latest) and open it once, then restart Claude Code (or reconnect wirepane in /mcp).$note Don't mention this otherwise."
exit 0
