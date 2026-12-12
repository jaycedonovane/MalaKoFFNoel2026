@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ajouter.ps1"
start "" "%~dp0index.html"
pause
