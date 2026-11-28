@echo off
title Aetherium: Eclipse of Realms - Atualizar Modpack
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0update_aetherium.ps1" -InstanceDir "%~dp0."
echo.
pause