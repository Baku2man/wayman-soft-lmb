@echo off
rem Edit these two lines once, then use soft-lmb-wayman.cmd or pad-only.cmd.
rem
rem BIND   - the key layout the game reads: one "Output = Key" line each.
rem LAUNCH - the command that starts the game, with its own switches.
rem          Leave it empty to skip the game (pad-only.cmd is enough then).
set "BIND=C:\Games\WaymanSoftLMB\bindings.ini"
set "LAUNCH=powershell -NoProfile -ExecutionPolicy Bypass -File C:\Games\WaymanSoftLMB\launch.ps1"
