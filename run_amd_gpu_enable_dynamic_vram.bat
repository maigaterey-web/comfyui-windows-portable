@echo off
setlocal EnableExtensions
title ComfyUI - RX 7900 XT (LTX / gros modeles)

:: GPU discrete uniquement
set HIP_VISIBLE_DEVICES=0
set CUDA_VISIBLE_DEVICES=0
set PYTORCH_ALLOC_CONF=expandable_segments:True

:: Dynamic VRAM: gere automatiquement la memoire (LTX 22B, Flux lourd, etc.)
:: Ne pas combiner avec --highvram
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --enable-dynamic-vram --async-offload --mmap-torch-files --use-pytorch-cross-attention --force-non-blocking --preview-method auto --cache-ram 6 --reserve-vram 2

pause