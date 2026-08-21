@echo off
setlocal EnableExtensions
title ComfyUI - RTX 4090 (mode economie memoire)

:: A n'utiliser qu'en dernier recours (autre appli qui mange la VRAM,
:: workflow qui sature malgre la VRAM dynamique).
:: NOTE : --lowvram est ignore quand la VRAM dynamique est active,
:: d'ou --disable-dynamic-vram ici pour retrouver l'ancien comportement.
cd /d "%~dp0"

set CUDA_VISIBLE_DEVICES=0

.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --disable-dynamic-vram --lowvram --mmap-torch-files --preview-method auto --cache-none --reserve-vram 4 --disable-smart-memory

pause
