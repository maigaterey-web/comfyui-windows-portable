@echo off
setlocal EnableExtensions
title ComfyUI - NVIDIA RTX (mode economie VRAM)

set CUDA_VISIBLE_DEVICES=0
set PYTORCH_ALLOC_CONF=expandable_segments:True

:: Pour cartes 8 Go et moins : dechargement agressif vers la RAM
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --lowvram --use-pytorch-cross-attention --preview-method auto --cache-none --reserve-vram 2 --disable-smart-memory --bf16-vae

pause
