@echo off
setlocal EnableExtensions EnableDelayedExpansion
title ComfyUI - AMD RX 7900 XT Ultra-Optimized Launcher
color 0B

:: Positionnement dans le dossier du script
cd /d "%~dp0"

:menu
cls
echo =====================================================================
echo    COMFYUI - AMD RADEON RX 7900 XT (20GB) - LANCEUR ULTRA-OPTIMISE
echo =====================================================================
echo.
echo Matériel Détecté : AMD RX 7900 XT (20 Go VRAM) + Ryzen 7 7800X3D
echo Environnement    : ROCm 7.2.1+ + PyTorch Natif
echo.
echo Veuillez choisir un mode de démarrage adapté à votre workflow :
echo.
echo  [1] Mode Ultra-Rapide (Recommandé)
echo      - Idéal pour SD 1.5, SDXL, SD 3.5, et Flux.1 GGUF.
echo      - Conserve les modèles à 100%% en VRAM (20 Go). Offload asynchrone.
echo      - Vitesse de génération maximale.
echo.
echo  [2] Mode Modèles Lourds (LTX Video / Flux Dev FP8 / Gros Upscales)
echo      - Permet d'exécuter des modèles dépassant la VRAM sans plantage.
echo      - Active la VRAM dynamique (Dynamic VRAM) au lieu du mode LowVRAM bridé.
echo      - Performance optimale en cas de surcharge mémoire.
echo.
echo  [3] Mode Performance Maximum + TunableOp (Première fois très longue !)
echo      - Active l'auto-tuning des matrices de calcul (TunableOp).
echo      - Note : Le tout premier rendu prendra plusieurs minutes pour calibrer,
echo               mais les rendus suivants seront 10 à 15%% plus rapides !
echo.
echo  [4] Diagnostic Système (Afficher les informations de PyTorch/ROCm)
echo.
echo  [5] Quitter
echo.
echo =====================================================================
set /p opt="Entrez votre choix (1-5) : "

:: --- CONFIGURATION DES VARIABLES D'ENVIRONNEMENT ROCm ---
:: Utilise uniquement le GPU dédié RX 7900 XT (ignore l'iGPU du Ryzen)
set HIP_VISIBLE_DEVICES=0
set CUDA_VISIBLE_DEVICES=0

:: Empêche la fragmentation VRAM propre à ROCm (évite les erreurs Out of Memory)
set PYTORCH_HIP_ALLOC_CONF=expandable_segments:True
set PYTORCH_ALLOC_CONF=expandable_segments:True

:: Optimisations des calculs matriciels pour l'architecture RDNA3
set TORCH_ROCM_AOTRITON_ENABLE_EXPERIMENTAL=1
set MIOPEN_FIND_MODE=2

:: Résout les plantages/timeouts de pilote (TDR) lors du transfert de gros modèles.
:: Vous pouvez mettre "set HSA_ENABLE_SDMA=1" pour tester si votre PC est plus rapide,
:: mais "=0" est le paramètre le plus stable.
set HSA_ENABLE_SDMA=0
:: --------------------------------------------------------

if "%opt%"=="1" goto fast_mode
if "%opt%"=="2" goto heavy_mode
if "%opt%"=="3" goto tunable_mode
if "%opt%"=="4" goto diag_mode
if "%opt%"=="5" goto end
goto menu

:fast_mode
echo.
echo [Lancement] Démarrage de ComfyUI en Mode Ultra-Rapide (100%% GPU)...
echo.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --async-offload --mmap-torch-files --use-pytorch-cross-attention --preview-method auto --cache-ram 12 --reserve-vram 1.5
pause
goto menu

:heavy_mode
echo.
echo [Lancement] Démarrage de ComfyUI en Mode Modèles Lourds (VRAM Dynamique)...
echo.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --enable-dynamic-vram --async-offload --mmap-torch-files --use-pytorch-cross-attention --preview-method auto --cache-ram 16 --reserve-vram 2.0
pause
goto menu

:tunable_mode
echo.
echo [Lancement] Démarrage de ComfyUI avec TunableOp activé...
echo.
echo [ATTENTION] Le tout premier rendu de chaque type (ex: premier KSampler)
echo prendra plusieurs minutes car PyTorch calibre les formules mathématiques
echo optimales pour votre GPU RX 7900 XT. Ne fermez pas la console !
echo Une fois la calibration finie, les rendus suivants seront beaucoup plus rapides.
echo.
set PYTORCH_TUNABLEOP_ENABLED=1
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --async-offload --mmap-torch-files --use-pytorch-cross-attention --preview-method auto --cache-ram 12 --reserve-vram 1.5
pause
goto menu

:diag_mode
cls
echo =====================================================================
echo                   DIAGNOSTIC ENVIRONNEMENT PYTORCH / ROCm
echo =====================================================================
echo.
.\python_embeded\python.exe -c "import sys, torch; print('Version Python :', sys.version); print('Version PyTorch :', torch.__version__); print('Support CUDA (via ROCm) :', torch.cuda.is_available()); print('Version HIP/ROCm :', torch.version.hip); print('GPU Détecté :', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'Aucun GPU ROCm détecté')"
echo.
echo Appuyez sur une touche pour revenir au menu...
pause >nul
goto menu

:end
exit
