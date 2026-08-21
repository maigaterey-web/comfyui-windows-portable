@echo off
setlocal EnableExtensions EnableDelayedExpansion
title ComfyUI - NVIDIA RTX 4090 Ultra-Optimized Launcher
color 0B

cd /d "%~dp0"

:: --- VARIABLES D'ENVIRONNEMENT ---
:: Le 5800X n'a pas d'iGPU : une seule carte visible. Garde pour un futur 2e GPU.
set CUDA_VISIBLE_DEVICES=0

:: IMPORTANT : pas de PYTORCH_CUDA_ALLOC_CONF=expandable_segments ici.
:: ComfyUI active cudaMallocAsync par defaut avec torch cu130+ et concatene
:: ",backend:cudaMallocAsync" a cette variable ; les deux backends sont
:: incompatibles. cudaMallocAsync gere deja la fragmentation VRAM.
:: (Les anciennes variables ROCm HIP_VISIBLE_DEVICES / HSA_ENABLE_SDMA /
:: MIOPEN_FIND_MODE / TORCH_ROCM_* n'ont plus aucun effet sur NVIDIA.)
:: ---------------------------------

:menu
cls
echo =====================================================================
echo    COMFYUI - NVIDIA RTX 4090 (24 Go) - LANCEUR ULTRA-OPTIMISE
echo =====================================================================
echo.
echo Materiel : RTX 4090 (23 Go utiles) + Ryzen 7 5800X + 64 Go DDR4 - Win11 Pro
echo Env.     : PyTorch CUDA 13.0+ (obligatoire sur RTX 20xx et superieur)
echo.
echo  [1] Mode Ultra-Rapide (Recommande)
echo      - SD1.5, SDXL, SD3.5, Flux GGUF, Qwen Image.
echo      - Modeles conserves a 100%% en VRAM (--highvram).
echo      - Vitesse maximale tant que le modele tient dans 24 Go.
echo.
echo  [2] Mode Modeles Lourds (Flux dev fp16, LTX/WAN video, gros upscales)
echo      - VRAM dynamique (active par defaut) : depasse les 24 Go sans planter.
echo      - Marge de securite VRAM + cache RAM plus prudent.
echo.
echo  [3] Mode Turbo (experimental)
echo      - --fast fp16_accumulation fp8_matrix_mult
echo      - Les tensor cores fp8 d'Ada accelerent nettement les modeles fp8.
echo      - Officiellement "non teste, peut degrader la qualite" : a valider
echo        sur tes propres workflows avant de l'adopter.
echo.
echo  [4] Mode Autotune (premier rendu tres long !)
echo      - --fast autotune : calibre les kernels pour ta 4090.
echo      - Le premier rendu de chaque type prend plusieurs minutes,
echo        les suivants sont plus rapides. Desactive cudaMallocAsync.
echo.
echo  [5] Mode Reseau Local (--listen 0.0.0.0)
echo      - Acces a ComfyUI depuis un autre appareil du reseau.
echo      - N'expose JAMAIS ce port directement sur Internet.
echo.
echo  [6] Diagnostic Systeme (PyTorch / CUDA / GPU)
echo.
echo  [7] Quitter
echo.
echo =====================================================================
set /p opt="Entrez votre choix (1-7) : "

if "%opt%"=="1" goto fast_mode
if "%opt%"=="2" goto heavy_mode
if "%opt%"=="3" goto turbo_mode
if "%opt%"=="4" goto autotune_mode
if "%opt%"=="5" goto lan_mode
if "%opt%"=="6" goto diag_mode
if "%opt%"=="7" goto end
goto menu

:fast_mode
echo.
echo [Lancement] Mode Ultra-Rapide (modeles residents en VRAM)...
echo.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --mmap-torch-files --preview-method auto --cache-ram 8 --reserve-vram 2
pause
goto menu

:heavy_mode
echo.
echo [Lancement] Mode Modeles Lourds (VRAM dynamique)...
echo.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --mmap-torch-files --preview-method auto --cache-ram 16 --reserve-vram 2 --fast-disk --vram-headroom 1
pause
goto menu

:turbo_mode
echo.
echo [Lancement] Mode Turbo (optimisations experimentales)...
echo.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --fast fp16_accumulation fp8_matrix_mult --mmap-torch-files --preview-method auto --cache-ram 8 --reserve-vram 2
pause
goto menu

:autotune_mode
echo.
echo [ATTENTION] Le premier rendu de chaque type sera tres long : PyTorch
echo calibre les kernels pour ta RTX 4090. Ne ferme pas la console !
echo.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --highvram --fast autotune --mmap-torch-files --preview-method auto --cache-ram 8 --reserve-vram 2
pause
goto menu

:lan_mode
echo.
echo [Lancement] Mode Reseau Local - accessible sur http://[ip-de-ce-pc]:8188
echo.
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --cuda-device 0 --listen 0.0.0.0 --highvram --mmap-torch-files --preview-method auto --cache-ram 8 --reserve-vram 2
pause
goto menu

:diag_mode
cls
echo =====================================================================
echo                DIAGNOSTIC ENVIRONNEMENT PYTORCH / CUDA
echo =====================================================================
echo.
.\python_embeded\python.exe -c "import sys, torch; print('Python      :', sys.version.split()[0]); print('PyTorch     :', torch.__version__); print('CUDA dispo  :', torch.cuda.is_available()); print('CUDA build  :', torch.version.cuda); print('ROCm/HIP    :', torch.version.hip, '(doit etre None sur NVIDIA)'); print('GPU         :', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'AUCUN GPU CUDA DETECTE'); print('VRAM        :', round(torch.cuda.get_device_properties(0).total_memory/1024**3, 1), 'Go') if torch.cuda.is_available() else None"
echo.
echo --- Pilote NVIDIA ---
where nvidia-smi >nul 2>&1 && (nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv) || echo nvidia-smi introuvable ^(pilote NVIDIA absent du PATH^)
echo.
echo Appuyez sur une touche pour revenir au menu...
pause >nul
goto menu

:end
exit /b 0
