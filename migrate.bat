@echo off
if "%~1"=="" (echo Drag your old ORACLE folder onto this file, or run: migrate.bat "path\to\old\ORACLE" & pause & exit /b 1)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0migrate.ps1" -Old "%~1"
pause
