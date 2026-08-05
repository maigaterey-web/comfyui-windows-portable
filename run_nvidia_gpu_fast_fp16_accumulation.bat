@echo off
setlocal EnableExtensions
title ComfyUI - RTX 4090 (rapide + fp16 accumulation)

set CUDA_VISIBLE_DEVICES=0
set PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

:: --fast fp16_accumulation : accelere les calculs fp16 sur GPU Ada (serie RTX 40).
:: Gain de vitesse notable sur la 4090, sans perte de qualite visible.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --fast fp16_accumulation --async-offload --mmap-torch-files --preview-method auto --cache-ram 12 --reserve-vram 1

pause
