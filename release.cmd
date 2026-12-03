@echo off
rem Double-click or run from a terminal. Passes any arguments on to release.ps1.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0release.ps1" %*
if errorlevel 1 pause
