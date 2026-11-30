@echo off
set STRATA_POLY_MIRROR=1
title PolyStrata gemma4-gemma-4-26B-A4B-it-UD-Q4_K_M
cd /d "E:\tools\PolyStrata-main\terminal"
"C:\Program Files\Python312\python.exe" "E:\tools\PolyStrata-main\terminal\serve\server.py" "--engine" "strata" "--config" "E:\tools\PolyStrata-main\terminal\strata-gemma4-gemma-4-26b-a4b-it-ud-q4_k_m.json" "--port" "8082"
if errorlevel 1 pause
