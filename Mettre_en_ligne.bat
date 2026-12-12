@echo off
cd /d "%~dp0"
git add -A
git commit -m "Nouvelles photos"
git push
pause
