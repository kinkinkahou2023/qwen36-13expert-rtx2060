@echo off
set STRATA_POLY_MIRROR=1
title PolyStrata tiel-UD-IQ3_XXS
cd /d "E:\tools\PolyStrata-main\terminal"
"C:\Program Files\Python312\python.exe" "E:\tools\PolyStrata-main\terminal\serve\server.py" "--engine" "strata" "--config" "E:\tools\PolyStrata-main\terminal\strata-tiel-ud-iq3_xxs.json" "--port" "8084"
if errorlevel 1 pause

