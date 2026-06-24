@echo off
echo ========================================
echo   ComfyUI ROCm - RX 7900 XT 20GB
echo ========================================
cd /d "%~dp0ComfyUI"
set PYTORCH_HIP_ALLOC_CONF=expandable_segments:True
set HSA_ENABLE_SDMA=0
..\python_embeded\python.exe main.py --fp16-vae --listen 0.0.0.0
pause