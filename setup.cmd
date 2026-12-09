@echo off
rem Asks again where the game's key layout is, and how the game starts.
rem Run this if the game moved, or after pointing at the wrong file.
setlocal
call "%~dp0find-paths.cmd" ask
endlocal
pause
