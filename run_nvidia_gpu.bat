@echo off
setlocal EnableExtensions
title ComfyUI - RTX 4090 (mode rapide)
cd /d "%~dp0"

:: Le 5800X n'a pas d'iGPU : une seule carte visible. Garde pour un futur 2e GPU.
set CUDA_VISIBLE_DEVICES=0

:: NE PAS definir PYTORCH_CUDA_ALLOC_CONF=expandable_segments ici.
:: ComfyUI active cudaMallocAsync par defaut sur torch cu130+ et ajoute
:: ",backend:cudaMallocAsync" a la variable : les deux sont incompatibles.
:: Si tu veux vraiment expandable_segments, ajoute aussi --disable-cuda-malloc.

:: VRAM reelle mesuree par nvidia-smi : 23028 Mio au total (WDDM en
:: reserve une partie), dont ~1320 Mio deja pris au repos par le bureau
:: (Firefox, Edge, Electron, overlay NVIDIA...). D'ou --reserve-vram 2.
:: Monte a 3 si tu generes avec beaucoup d'onglets ouverts.
:: Mode rapide : les modeles restent en VRAM (~21 Go utiles). Ideal SD1.5 / SDXL /
:: SD3.5 / Flux GGUF / Qwen. Desactive la VRAM dynamique (voulu ici).
:: --cache-ram 8 = garder 8 Go de RAM LIBRE (headroom), pas 8 Go de cache.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --mmap-torch-files --preview-method auto --cache-ram 8 --reserve-vram 2

pause
