@echo off
rem Edit GAME once, then run soft-lmb-wayman.cmd.
rem
rem GAME = the folder that holds the game's bin\launch.ps1 (the build folder,
rem        for example B:\Gimzzy-Larp\Gimzzy-Larp). No trailing backslash.
rem
rem BIND and LAUNCH are built from it; change them only if your build keeps
rem the files elsewhere. Leave LAUNCH empty to start the game yourself.
set "GAME=C:\Games\GIMZZY 4.0"

set "BIND=%GAME%\bin\bindings.ini"
set "LAUNCH=powershell -NoProfile -ExecutionPolicy Bypass -File "%GAME%\bin\launch.ps1" -SeriesS"

rem Other launchers of the same kind of build, if you prefer them:
rem   the menu with its own choices:
rem     set "LAUNCH=powershell -NoProfile -ExecutionPolicy Bypass -File "%GAME%\bin\menu.ps1""
rem   a series-s.cmd / play.cmd in the build folder:
rem     set "LAUNCH="%GAME%\play.cmd""
