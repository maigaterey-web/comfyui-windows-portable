@echo off
setlocal EnableExtensions
title ComfyUI - NVIDIA RTX (mode rapide)

:: GPU discrete uniquement
set CUDA_VISIBLE_DEVICES=0
set PYTORCH_ALLOC_CONF=expandable_segments:True

:: Mode rapide pour 16 Go de VRAM et plus.
:: Carte 10-12 Go : retirez --highvram
:: RTX 20xx/30xx : retirez --fast si vous voyez des artefacts
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --fast --use-pytorch-cross-attention --preview-method auto --cache-ram 8 --reserve-vram 1.5 --bf16-vae

pause
