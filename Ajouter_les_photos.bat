@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ajouter.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0videos.ps1"
start "" "%~dp0index.html"
pause
