@echo off
call update_comfyui.bat nopause
echo -
echo This will try to update pytorch and all python dependencies.
echo -
echo If you just want to update normally, close this and run update_comfyui.bat instead.
echo -
echo NVIDIA / RTX 4090: pytorch CUDA 13.0 or newer is REQUIRED
echo (RTX 20 series and above). Do not install a cu126 build here.
echo -
pause
..\python_embeded\python.exe -s -m pip install --upgrade torch torchvision torchaudio --extra-index-url https://download.pytorch.org/whl/cu130 -r ../ComfyUI/requirements.txt pygit2
pause
