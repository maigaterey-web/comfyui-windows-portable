@echo off
setlocal EnableExtensions
title ComfyUI - LTX Video (RX 7900 XT Low VRAM Optimized)

:: === Flags recommand?s pour workflows LTX lourds (upscale + long clips) ===
set HIP_VISIBLE_DEVICES=0
set CUDA_VISIBLE_DEVICES=0
set PYTORCH_HIP_ALLOC_CONF=expandable_segments:True
set HSA_ENABLE_SDMA=0

:: Lancement avec lowvram + reserve + disable smart mem + fp16
..\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --lowvram --reserve-vram 4 --disable-smart-memory --force-fp16 --disable-pinned-memory --cache-none --preview-method auto --async-offload --mmap-torch-files --use-pytorch-cross-attention

pause
