@echo off
rem Soft left mouse button for the Wayman first mission minigame.
rem
rem In that minigame the left mouse button has to be HELD at a partial pull,
rem and a keyboard only knows pressed or not pressed: the game sees 0 % or
rem 100 %, so the needle never stays in the zone. This script connects a
rem virtual Xbox 360 pad and holds the right trigger at a set level instead.
rem
rem Usage:  soft-lmb-wayman.cmd [level]      level default 0.4 (40 %)
rem
rem In the game:  LMB = 100 % (shooting, throttle, starting a car)
rem               F7 held = the set level
rem               F4 / F5 = level -/+ 5 %, applied at once
rem
rem The game's own trigger line is taken out of the key layout for the session:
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
taskkill /im wayman-soft-lmb.exe /f >nul 2>&1
start "wayman-soft-lmb" /min "%HERE%dist\wayman-soft-lmb.exe" --soft-right %LEVEL% --soft-key F7 "%BIND%"
rem 2 s: ping sleeps without needing a console (timeout refuses redirected input)
ping -n 3 127.0.0.1 >nul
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
taskkill /im wayman-soft-lmb.exe /f >nul 2>&1
endlocal
