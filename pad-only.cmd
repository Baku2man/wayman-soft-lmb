@echo off
rem Starts only the pad, without the game: another game, or a test.
rem Usage:  pad-only.cmd [level]
setlocal
set "HERE=%~dp0"
if exist "%HERE%settings.cmd" call "%HERE%settings.cmd"
if not defined BIND (
  echo open settings.cmd and set BIND first
  pause
  exit /b 1
)
set "LEVEL=%~1"
if "%LEVEL%"=="" set "LEVEL=0.4"
taskkill /im wayman-soft-lmb.exe /f >nul 2>&1
echo pad running: LMB = 100 %%, hold F7 = %LEVEL%, F4 / F5 change it
echo close this window or press Ctrl+C to stop
"%HERE%dist\wayman-soft-lmb.exe" --soft-right %LEVEL% --soft-key F7 "%BIND%"
endlocal
