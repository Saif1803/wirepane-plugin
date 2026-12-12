# SessionStart check for the Wirepane plugin, run by PowerShell on Windows (sh and
# Git Bash run check-setup.sh instead).
# Prints nothing when the Wirepane app has set up its agent command, so a normal
# session pays no context for it. When the command is missing, the plugin's MCP
# server can't start, and this tells Claude why and what the user should do.

$home_ = if ($env:WIREPANE_HOME) { $env:WIREPANE_HOME } else { Join-Path $env:USERPROFILE '.wirepane' }
$command = Join-Path $home_ 'bin\wirepane.cmd'

if (Test-Path -LiteralPath $command) { exit 0 }

Write-Output ("Wirepane plugin: Wirepane's agent command ($command) is missing, so the Wirepane MCP tools won't load. " +
  "Wirepane writes it the first time the app runs on this computer. If the user asks for anything on the Wirepane canvas, " +
  "tell them to install the Wirepane app (https://github.com/Saif1803/wirepane-releases/releases/latest) and open it once, " +
  "then restart Claude Code (or reconnect wirepane in /mcp). Don't mention this otherwise.")
exit 0
