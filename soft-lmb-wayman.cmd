@echo off
rem Soft left mouse button for the Wayman first mission minigame.
rem
rem In that minigame the left mouse button has to be HELD at a partial pull, and
rem a keyboard only knows pressed or not pressed: the game sees 0 % or 100 %, so
rem the needle never stays in the zone. This connects a virtual Xbox 360 pad and
rem holds the right trigger at a set level instead.
rem
rem Usage:  soft-lmb-wayman.cmd [level]      level default 0.4 (40 %)
rem
rem In the game:  LMB = 100 % (shooting, throttle, starting a car)
rem               F7 held = the set level
rem               F4 / F5 = level -/+ 5 %, applied at once
rem
rem The first run asks for the game's key layout file and remembers it in
rem config.cmd. The game's own trigger line is taken out of that file while the
rem pad runs: two sources of the same trigger would fight and the game's one is
rem always 0 or 100 %. It is put back when the game ends.
setlocal
set "HERE=%~dp0"
set "LEVEL=%~1"
if "%LEVEL%"=="" set "LEVEL=0.4"

call "%HERE%find-paths.cmd"
if errorlevel 1 goto end

if exist "%BIND%.padbak" copy /y "%BIND%.padbak" "%BIND%" >nul
copy /y "%BIND%" "%BIND%.padbak" >nul
taskkill /im wayman-soft-lmb.exe /f >nul 2>&1
start "wayman-soft-lmb" /min "%HERE%dist\wayman-soft-lmb.exe" --soft-right %LEVEL% --soft-key F7 "%BIND%"
rem 2 s: ping sleeps without needing a console (timeout refuses redirected input)
ping -n 3 127.0.0.1 >nul
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p='%BIND%'; (Get-Content -LiteralPath $p) | Where-Object { $_ -notmatch '^\s*RT\s*=' } | Set-Content -LiteralPath $p"

if not defined LAUNCH (
  echo.
  echo Pad is running: LMB = 100 %%, hold F7 = %LEVEL%%, F4 / F5 change it.
  echo Close this window when you are done with the game.
  pause
  goto restore
)
echo.
echo Starting: %LAUNCH%
echo.
call %LAUNCH%

:restore
copy /y "%BIND%.padbak" "%BIND%" >nul
del "%BIND%.padbak" >nul 2>&1
taskkill /im wayman-soft-lmb.exe /f >nul 2>&1
echo.
echo Done: the pad is stopped and the key layout is back as it was.

:end
endlocal
