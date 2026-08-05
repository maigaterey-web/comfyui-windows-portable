@echo off
setlocal EnableExtensions
title ComfyUI - RTX 4090 (mode rapide)

:: GPU dedie uniquement (ignore un eventuel iGPU / 2e carte)
set CUDA_VISIBLE_DEVICES=0

:: Evite la fragmentation VRAM / erreurs Out of Memory
set PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

:: Mode rapide: garde les modeles en VRAM (24 Go). Ideal SDXL / SD3.5 / Flux fp8.
:: --cache-ram 12 : cache modeles en RAM systeme (regle pour 32 Go DDR4).
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --async-offload --mmap-torch-files --preview-method auto --cache-ram 12 --reserve-vram 1

pause
