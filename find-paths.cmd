@echo off
rem Finds the game's key layout file once and remembers it in config.cmd,
rem next to this script. Run "find-paths.cmd ask" to pick again.
rem
rem A folder can be given instead of a file: the usual names inside it are tried.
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
echo The name and the place differ between builds: bin\bindings.ini,
echo controls.ini, sometimes the build folder itself.
echo A folder also works: the usual names inside it are tried.
echo.
set "BIND="
set /p "BIND=Path to the file or the build folder: "
if not defined BIND goto fail
set "BIND=%BIND:"=%"

if exist "%BIND%\" call :in_folder
if not defined BIND goto fail
if not exist "%BIND%" (
  echo.
  echo There is no file at: %BIND%
  if defined TRIED echo Tried in that folder: %TRIED%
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

:in_folder
rem %BIND% is a folder: try the names builds use, take the first with mappings.
set "DIR=%BIND%"
if "%DIR:~-1%"=="\" set "DIR=%DIR:~0,-1%"
set "FOUND="
set "TRIED="
for %%c in ("bin\bindings.ini" "bindings.ini" "bin\controls.ini" "controls.ini" "controls\bindings.ini") do (
  set "TRIED=!TRIED! %%~c"
  if not defined FOUND if exist "%DIR%\%%~c" (
    findstr /I /C:" = " "%DIR%\%%~c" >nul 2>&1
    if not errorlevel 1 set "FOUND=%DIR%\%%~c"
  )
)
if defined FOUND (
  set "BIND=!FOUND!"
  echo Found: !FOUND!
) else (
  echo.
  echo No key layout in: %DIR%
  echo Tried:!TRIED!
  set "BIND="
)
exit /b 0
