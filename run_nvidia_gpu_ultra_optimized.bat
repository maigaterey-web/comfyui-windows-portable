@echo off
setlocal EnableExtensions EnableDelayedExpansion
title ComfyUI - NVIDIA RTX 4090 Ultra-Optimized Launcher
color 0B

:: Positionnement dans le dossier du script (racine du portable)
cd /d "%~dp0"

:menu
cls
echo =====================================================================
echo    COMFYUI - NVIDIA RTX 4090 (24GB) - LANCEUR ULTRA-OPTIMISE
echo =====================================================================
echo.
echo Materiel cible  : NVIDIA GeForce RTX 4090 (24 Go VRAM, architecture Ada)
echo Environnement   : PyTorch CUDA (build portable standalone)
echo.
echo Veuillez choisir un mode de demarrage adapte a votre workflow :
echo.
echo  [1] Mode Ultra-Rapide (Recommande)
echo      - Ideal pour SD 1.5, SDXL, SD 3.5, et Flux.1.
echo      - Conserve les modeles a 100%% en VRAM (24 Go). Offload asynchrone.
echo      - Vitesse de generation maximale.
echo.
echo  [2] Mode Rapide + fp16 accumulation (Max vitesse sur Ada)
echo      - Active --fast fp16_accumulation, specifique aux GPU serie RTX 40.
echo      - Gain de vitesse notable, sans perte de qualite visible.
echo.
echo  [3] Mode Economie VRAM (Gros modeles / GPU partage)
echo      - Pour les modeles depassant la VRAM (LTX/Wan lourds, gros upscales).
echo      - Active --lowvram et libere le cache.
echo.
echo  [4] Diagnostic Systeme (Afficher les informations de PyTorch/CUDA)
echo.
echo  [5] Quitter
echo.
echo =====================================================================
set /p opt="Entrez votre choix (1-5) : "

:: --- CONFIGURATION DES VARIABLES D'ENVIRONNEMENT CUDA ---
:: Utilise uniquement le GPU dedie (ignore un eventuel iGPU / 2e carte)
set CUDA_VISIBLE_DEVICES=0

:: Empeche la fragmentation VRAM (evite les erreurs Out of Memory)
set PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True
:: --------------------------------------------------------

if "%opt%"=="1" goto fast_mode
if "%opt%"=="2" goto fp16accum_mode
if "%opt%"=="3" goto lowvram_mode
if "%opt%"=="4" goto diag_mode
if "%opt%"=="5" goto end
goto menu

:fast_mode
echo.
echo [Lancement] Demarrage de ComfyUI en Mode Ultra-Rapide (100%% GPU)...
echo.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --async-offload --mmap-torch-files --preview-method auto --cache-ram 12 --reserve-vram 1
pause
goto menu

:fp16accum_mode
echo.
echo [Lancement] Demarrage de ComfyUI en Mode Rapide + fp16 accumulation...
echo.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --fast fp16_accumulation --async-offload --mmap-torch-files --preview-method auto --cache-ram 12 --reserve-vram 1
pause
goto menu

:lowvram_mode
echo.
echo [Lancement] Demarrage de ComfyUI en Mode Economie VRAM...
echo.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --lowvram --async-offload --mmap-torch-files --preview-method auto --cache-none --reserve-vram 2
pause
goto menu

:diag_mode
cls
echo =====================================================================
echo                   DIAGNOSTIC ENVIRONNEMENT PYTORCH / CUDA
echo =====================================================================
echo.
.\python_embeded\python.exe -c "import sys, torch; print('Version Python :', sys.version); print('Version PyTorch :', torch.__version__); print('Support CUDA :', torch.cuda.is_available()); print('Version CUDA :', torch.version.cuda); print('GPU Detecte :', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'Aucun GPU CUDA detecte')"
echo.
echo Appuyez sur une touche pour revenir au menu...
pause >nul
goto menu

:end
exit
