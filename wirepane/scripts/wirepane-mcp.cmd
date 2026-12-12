@echo off
rem Starts the Wirepane MCP server for Claude Code on Windows: it runs the agent
rem command the Wirepane app writes (%USERPROFILE%\.wirepane\bin\wirepane.cmd), which
rem links to the app and can open it. macOS and Linux run wirepane-mcp next to this file.
setlocal
set "WP_HOME=%WIREPANE_HOME%"
if not defined WP_HOME set "WP_HOME=%USERPROFILE%\.wirepane"
if exist "%WP_HOME%\bin\wirepane.cmd" goto run
>&2 echo Wirepane isn't set up on this computer: %WP_HOME%\bin\wirepane.cmd is missing. Open the Wirepane app once so it writes its agent command, then reconnect wirepane in /mcp.
exit /b 1
:run
call "%WP_HOME%\bin\wirepane.cmd" %*
exit /b %errorlevel%
