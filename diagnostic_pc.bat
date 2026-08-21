@echo off
setlocal EnableExtensions
title Diagnostic ComfyUI - RTX 4090
color 0B
cd /d "%~dp0"

set OUT=diagnostic_pc.txt
set PY=.\python_embeded\python.exe

echo Collecte en cours, patiente quelques secondes...
echo.

>"%OUT%" echo ===== DIAGNOSTIC COMFYUI / RTX 4090 =====
>>"%OUT%" echo Date    : %DATE% %TIME%
>>"%OUT%" echo Dossier : %CD%
>>"%OUT%" echo.

>>"%OUT%" echo --- 1. Arborescence ---
call :chk "python_embeded\python.exe"
call :chk "ComfyUI\main.py"
call :chk "ComfyUI\requirements.txt"
call :chk "ComfyUI\models\checkpoints"
call :chk "ComfyUI\custom_nodes"
call :chk "ComfyUI\extra_model_paths.yaml"
call :chk "ai_studio"
>>"%OUT%" echo.

>>"%OUT%" echo --- 2. Espace disque ---
"%PY%" -c "import shutil; t,u,f = shutil.disk_usage('.'); print('%%.1f Go libres sur %%.1f Go' %% (f/1024**3, t/1024**3))" >>"%OUT%" 2>&1
>>"%OUT%" echo.

>>"%OUT%" echo --- 3. Python embarque ---
"%PY%" -c "import sys; print(sys.version)" >>"%OUT%" 2>&1
>>"%OUT%" echo.

>>"%OUT%" echo --- 4. PyTorch ---
"%PY%" -c "import torch; print('version :', torch.__version__); print('cuda    :', torch.cuda.is_available()); print('build   :', torch.version.cuda); print('hip     :', torch.version.hip); print('gpu     :', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'AUCUN')" >>"%OUT%" 2>&1
>>"%OUT%" echo.

>>"%OUT%" echo --- 5. Paquets installes (torch / rocm / comfy) ---
"%PY%" -s -m pip list --format freeze >>"%OUT%" 2>&1
>>"%OUT%" echo.

>>"%OUT%" echo --- 6. Version de ComfyUI ---
"%PY%" -c "exec(open('ComfyUI/comfyui_version.py').read()); print('version :', __version__)" >>"%OUT%" 2>&1
git -C ComfyUI log -1 --oneline >>"%OUT%" 2>&1
>>"%OUT%" echo.

>>"%OUT%" echo --- 7. Checkpoints presents ---
dir /b "ComfyUI\models\checkpoints" >>"%OUT%" 2>&1
>>"%OUT%" echo.

>>"%OUT%" echo --- 8. Custom nodes ---
dir /b "ComfyUI\custom_nodes" >>"%OUT%" 2>&1
>>"%OUT%" echo.

>>"%OUT%" echo --- 9. nvidia-smi ---
nvidia-smi >>"%OUT%" 2>&1
>>"%OUT%" echo.

>>"%OUT%" echo ===== FIN =====

cls
type "%OUT%"
echo.
echo =====================================================================
echo  Rapport ecrit dans : %CD%\%OUT%
echo  Copie son contenu et colle-le dans la conversation.
echo =====================================================================
echo.
pause
exit /b 0

:chk
set STATUS=MANQUE
if exist %1 set STATUS=OK
>>"%OUT%" echo [%STATUS%] %~1
goto :eof
