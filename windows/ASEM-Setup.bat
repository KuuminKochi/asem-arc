@echo off
rem Double-click me. Installs everything for the ASEM bot and downloads the latest S-version.
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/KuuminKochi/asem-arc/main/windows/setup.ps1 | iex"
echo.
pause
