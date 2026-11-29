@echo off
set STRATA_POLY_MIRROR=1
title PolyStrata Qwen3.6 conversation-cache
cd /d "E:\tools\PolyStrata-main\terminal"
"C:\Program Files\Python312\python.exe" "E:\tools\PolyStrata-main\terminal\serve\server.py" --engine strata "--config" "E:\tools\PolyStrata-main\terminal\strata-qwen36-qwen3.6-35b-a3b-uncensored-heretic-native-mtp-preserved-q4_k_m.json" --port 8080 --host 0.0.0.0 >> "E:\tools\poly8080.log" 2>&1
