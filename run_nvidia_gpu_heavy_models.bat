@echo off
setlocal EnableExtensions
title ComfyUI - RTX 4090 (modeles lourds)
cd /d "%~dp0"

set CUDA_VISIBLE_DEVICES=0

:: Modeles qui depassent les 24 Go : Flux dev fp16, LTX/WAN video, Qwen Image,
:: gros upscales. La VRAM dynamique est ACTIVE PAR DEFAUT (ne pas mettre
:: --highvram, qui la desactive). --vram-headroom garde de la marge libre.
:: --fast-disk : offload sur disque plutot que sur RAM non pinnee. Pertinent
:: ici, le portable est sur un NVMe (H:) et la DDR4 plafonne a ~50 Go/s.
:: Retire-le si tu ne constates pas de gain sur tes workflows.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --mmap-torch-files --preview-method auto --cache-ram 16 --reserve-vram 2 --fast-disk --vram-headroom 1

pause
