@echo off
rem Plays the game with the keyboard exposed as a real Xbox 360 pad, so a control
rem that needs a held partial analog pull (a trigger zone, for example) works
rem from the keyboard.
rem
rem Usage:  play-pad.cmd [level]      level default 0.4, from 0.05 to 0.95
rem
rem In the game:  LMB = 100 %, hold F7 = the set level, F4 / F5 = level -/+ 5 %.
rem The game's own trigger line is taken out of the key layout while this runs:
rem two sources of the same trigger would fight, and the game's one is always
rem 0 or 100 %. It is put back when the game ends. Paths live in settings.cmd.
setlocal
set "HERE=%~dp0"
if exist "%HERE%settings.cmd" call "%HERE%settings.cmd"
if not defined BIND (
  echo first open settings.cmd and set BIND to the game's key layout
  pause
  exit /b 1
)
if not exist "%BIND%" (
  echo no key layout at %BIND% - check settings.cmd
  pause
  exit /b 1
)
set "LEVEL=%~1"
if "%LEVEL%"=="" set "LEVEL=0.4"

if exist "%BIND%.padbak" copy /y "%BIND%.padbak" "%BIND%" >nul
copy /y "%BIND%" "%BIND%.padbak" >nul
taskkill /im cnf.exe /f >nul 2>&1
start "cnf" /min "%HERE%dist\cnf.exe" --soft-right %LEVEL% --soft-key F7 "%BIND%"
timeout /t 2 >nul
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p='%BIND%'; (Get-Content -LiteralPath $p) | Where-Object { $_ -notmatch '^\s*RT\s*=' } | Set-Content -LiteralPath $p"

if not defined LAUNCH (
  echo pad is running. Close this window when done.
  pause
  goto restore
)
call %LAUNCH%

:restore
copy /y "%BIND%.padbak" "%BIND%" >nul
del "%BIND%.padbak" >nul 2>&1
taskkill /im cnf.exe /f >nul 2>&1
endlocal
