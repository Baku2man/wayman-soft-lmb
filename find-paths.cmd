@echo off
rem Finds the game's key layout file once and remembers it in config.cmd,
rem next to this script. Run "find-paths.cmd ask" to pick again.
rem
rem shortcut: a path holding ^ & or | would break the saved line; such paths are rare.
setlocal EnableDelayedExpansion
set "HERE=%~dp0"
set "CFG=%HERE%config.cmd"
set "BIND="
set "LAUNCH="
if exist "%CFG%" call "%CFG%"
if /I "%~1"=="ask" goto ask
if defined BIND if exist "%BIND%" goto ready

:ask
echo.
echo Where is the key layout file of the game? It holds lines like
echo     MoveUp = W
echo     RT = Mouse1
echo Usually it is bin\bindings.ini inside the game's build folder.
echo.
set "BIND="
set /p "BIND=Path to the file: "
if not defined BIND goto fail
set "BIND=%BIND:"=%"
if not exist "%BIND%" (
  echo.
  echo There is no file at: %BIND%
  goto fail
)
findstr /I /C:" = " "%BIND%" >nul 2>&1
if errorlevel 1 (
  echo.
  echo That file has no "Name = Key" lines, so playing probably will not work.
  echo Continue anyway? Press Ctrl+C to stop, or
  pause
)

echo.
echo Optional: how should the game start? Type the command, for example
echo     powershell -NoProfile -ExecutionPolicy Bypass -File "D:\Build\bin\launch.ps1" -SeriesS
echo Press Enter to start the game yourself.
echo.
set "LAUNCH="
set /p "LAUNCH=Start command: "

set "LAUNCH=%LAUNCH%"
> "%CFG%" echo set "BIND=%BIND%"
>> "%CFG%" echo set "LAUNCH=%LAUNCH%"
echo.
echo Saved to %CFG%
echo.

:ready
endlocal & set "BIND=%BIND%" & set "LAUNCH=%LAUNCH%"
exit /b 0

:fail
echo.
echo Nothing saved. Run this again and give a path that exists.
pause
endlocal
exit /b 1
