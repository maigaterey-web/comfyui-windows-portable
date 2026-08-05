@echo off
setlocal EnableExtensions
title ComfyUI - RTX 4090 (economie VRAM / gros modeles)

set CUDA_VISIBLE_DEVICES=0
set PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

:: Pour les modeles depassant les 24 Go (LTX/Wan lourds, Flux dev fp16, gros upscales)
:: ou si tu utilises le GPU pour autre chose en parallele.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --lowvram --async-offload --mmap-torch-files --preview-method auto --cache-none --reserve-vram 2

pause
