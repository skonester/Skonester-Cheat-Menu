@echo off
setlocal
cd /d "%~dp0"

rem Rebuild automatically when backup_mods.exe is missing or older than the source,
rem so the program you run always matches backup_mods.v.
set "needs_build="
if not exist "backup_mods.exe" set "needs_build=1"
if not defined needs_build (
    powershell -NoProfile -Command "$e=(Get-Item 'backup_mods.exe').LastWriteTimeUtc; if ((Get-Item 'backup_mods.v').LastWriteTimeUtc -gt $e -or (Get-Item 'v.mod').LastWriteTimeUtc -gt $e) { exit 1 }"
    if errorlevel 1 set "needs_build=1"
)
if not defined needs_build goto run_backup

where v >nul 2>nul
if errorlevel 1 (
    echo backup_mods.exe is missing or older than backup_mods.v, and the V compiler
    echo was not found. Install V, then run this again. Nothing was backed up.
    set "backup_exit_code=2"
    goto finished
)
echo Source changed since the last build; rebuilding backup_mods.exe ...
v -prod -o "%~dp0backup_mods.exe" "%~dp0."
if errorlevel 1 (
    echo.
    echo BUILD FAILED. Nothing was backed up. Fix backup_mods.v and try again.
    set "backup_exit_code=2"
    goto finished
)
echo Build OK.
echo.

:run_backup
"%~dp0backup_mods.exe" %*
set "backup_exit_code=%errorlevel%"

:finished
echo.
if not "%backup_exit_code%"=="0" echo Backup reported a problem. Review the output above.
pause
exit /b %backup_exit_code%
