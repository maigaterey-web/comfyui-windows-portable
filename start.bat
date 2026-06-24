@echo off
title AI Studio
color 0A

set COMFYUI=C:\ComfyUI_windows_portable\ComfyUI
set PYTHON=C:\ComfyUI_windows_portable\python_embeded\python.exe
set STUDIO=C:\ComfyUI_windows_portable\ai_studio

set PYTORCH_HIP_ALLOC_CONF=expandable_segments:True
set HSA_ENABLE_SDMA=0
set HIP_VISIBLE_DEVICES=0

echo.
echo AI STUDIO - RX 7900 XT
echo Python  : %PYTHON%
echo ComfyUI : %COMFYUI%
echo Studio  : %STUDIO%
echo.

if not exist "%PYTHON%" (
    echo [ERREUR] Python introuvable : %PYTHON%
    pause
    exit /b 1
)

if not exist "%COMFYUI%\main.py" (
    echo [ERREUR] ComfyUI introuvable : %COMFYUI%\main.py
    pause
    exit /b 1
)

echo [OK] Python et ComfyUI trouves
echo.

if not exist "%STUDIO%\output\shorts"   mkdir "%STUDIO%\output\shorts"
if not exist "%STUDIO%\output\reels"    mkdir "%STUDIO%\output\reels"
if not exist "%STUDIO%\output\tiktok"   mkdir "%STUDIO%\output\tiktok"
if not exist "%STUDIO%\output\metadata" mkdir "%STUDIO%\output\metadata"
if not exist "%STUDIO%\logs"            mkdir "%STUDIO%\logs"
if not exist "%STUDIO%\temp"            mkdir "%STUDIO%\temp"
echo [OK] Dossiers verifies
echo.

:MENU
echo --------------------------------
echo  [1]  Creer un short
echo  [2]  Batch topics_batch.txt
echo  [3]  Post-traiter une video
echo  [4]  Metadonnees seulement
echo  [5]  ComfyUI seul
echo  [6]  Ouvrir dossier output
echo  [7]  Quitter
echo --------------------------------
set /p CHOIX="Ton choix : "
if "%CHOIX%"=="1" goto SINGLE
if "%CHOIX%"=="2" goto BATCH
if "%CHOIX%"=="3" goto POSTPROCESS
if "%CHOIX%"=="4" goto METADATA_ONLY
if "%CHOIX%"=="5" goto COMFYUI_ONLY
if "%CHOIX%"=="6" goto OPEN_OUTPUT
if "%CHOIX%"=="7" exit /b 0
goto MENU

:SINGLE
set /p TOPIC="Sujet de la video : "
start "ComfyUI" /min "%PYTHON%" "%COMFYUI%\main.py" --fp16-vae --lowvram --listen 127.0.0.1 --port 8188
timeout /t 15 /nobreak > nul
cd /d "%STUDIO%"
set PYTHONPATH=%STUDIO%
"%PYTHON%" "%STUDIO%\pipeline.py" --topic "%TOPIC%"
pause
goto MENU

:BATCH
start "ComfyUI" /min "%PYTHON%" "%COMFYUI%\main.py" --fp16-vae --lowvram --listen 127.0.0.1 --port 8188
timeout /t 15 /nobreak > nul
cd /d "%STUDIO%"
set PYTHONPATH=%STUDIO%
"%PYTHON%" "%STUDIO%\pipeline.py" --batch "%STUDIO%\input\scripts\topics_batch.txt"
pause
goto MENU

:POSTPROCESS
set /p VIDEO_PATH="Chemin video source : "
set /p TOPIC2="Sujet : "
cd /d "%STUDIO%"
set PYTHONPATH=%STUDIO%
"%PYTHON%" "%STUDIO%\pipeline.py" --topic "%TOPIC2%" --video "%VIDEO_PATH%" --no-gen
pause
goto MENU

:METADATA_ONLY
set /p TOPIC3="Sujet : "
cd /d "%STUDIO%"
set PYTHONPATH=%STUDIO%
"%PYTHON%" -c "import sys; sys.path.insert(0,'%STUDIO%'); import metadata_generator as m; p=m.save_metadata(m.generate_metadata('%TOPIC3%'),'meta'); print('Sauvegarde :',p)"
pause
goto MENU

:COMFYUI_ONLY
start "ComfyUI" "%PYTHON%" "%COMFYUI%\main.py" --fp16-vae --lowvram --listen 127.0.0.1 --port 8188
timeout /t 5 /nobreak > nul
start "" "http://127.0.0.1:8188"
pause > nul
goto MENU

:OPEN_OUTPUT
start "" "%STUDIO%\output"
goto MENU
