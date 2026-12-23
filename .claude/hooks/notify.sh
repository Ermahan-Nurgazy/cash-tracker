#!/usr/bin/env bash
# Вся логика в notify.ps1: он проверяет активное окно и открывает карточку отдельным процессом.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(dirname "$0")/notify.ps1"
