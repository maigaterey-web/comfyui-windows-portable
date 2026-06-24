@echo off
setlocal EnableExtensions
title ComfyUI - RX 7900 XT (mode economie VRAM)

set HIP_VISIBLE_DEVICES=0
set CUDA_VISIBLE_DEVICES=0
set PYTORCH_ALLOC_CONF=expandable_segments:True

.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --lowvram --async-offload --mmap-torch-files --use-pytorch-cross-attention --preview-method auto --cache-none --reserve-vram 4 --disable-smart-memory --force-fp16

pause
