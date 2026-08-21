@echo off
setlocal EnableExtensions
title ComfyUI - LTX Video (RTX 4090)

:: Workflows video lourds (LTX, WAN, upscale + clips longs).
:: cd indispensable : les chemins ci-dessous sont relatifs a la racine
:: du portable (l'ancienne version utilisait ..\python_embeded et plantait).
cd /d "%~dp0"

set CUDA_VISIBLE_DEVICES=0

:: VRAM dynamique (defaut) + cache desactive pour liberer un maximum de RAM.
:: Pas de --force-fp16 : sur Ada, bf16/fp8 sont meilleurs et geres automatiquement.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --mmap-torch-files --preview-method auto --cache-none --reserve-vram 2 --fast-disk --vram-headroom 2 --disable-smart-memory

pause
