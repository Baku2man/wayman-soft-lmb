@echo off
rem Starts only the pad, without the game: another game, or a test.
rem Usage:  pad-only.cmd [level]
setlocal
set "HERE=%~dp0"
set "LEVEL=%~1"
if "%LEVEL%"=="" set "LEVEL=0.4"

call "%HERE%find-paths.cmd"
if errorlevel 1 goto end

taskkill /im wayman-soft-lmb.exe /f >nul 2>&1
echo.
echo Pad running: LMB = 100 %%, hold F7 = %LEVEL%%, F4 / F5 change it
echo Close this window or press Ctrl+C to stop
echo.
"%HERE%dist\wayman-soft-lmb.exe" --soft-right %LEVEL% --soft-key F7 "%BIND%"

:end
endlocal
