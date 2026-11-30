@echo off
set STRATA_POLY_MIRROR=1
title PolyStrata groot-Q4_K_M
cd /d "E:\tools\PolyStrata-main\terminal"
"C:\Program Files\Python312\python.exe" "E:\tools\PolyStrata-main\terminal\serve\server.py" "--engine" "strata" "--config" "E:\tools\PolyStrata-main\terminal\strata-groot-q4_k_m.json" "--port" "8083"
if errorlevel 1 pause
