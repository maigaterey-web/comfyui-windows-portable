@echo off
setlocal EnableExtensions
title ComfyUI - RX 7900 XT (mode rapide)

:: GPU discrete uniquement (pas le iGPU)
set HIP_VISIBLE_DEVICES=0
set CUDA_VISIBLE_DEVICES=0
set PYTORCH_ALLOC_CONF=expandable_segments:True

:: Mode rapide: garde les modeles en VRAM (~20 Go)
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --async-offload --mmap-torch-files --use-pytorch-cross-attention --force-non-blocking --preview-method auto --cache-ram 8 --reserve-vram 1.5

pause