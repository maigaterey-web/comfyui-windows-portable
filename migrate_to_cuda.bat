@echo off
setlocal EnableExtensions
title Migration ROCm -^> CUDA (RTX 4090)
color 0E
cd /d "%~dp0"

set PY=.\python_embeded\python.exe

echo =====================================================================
echo    MIGRATION DE L'ENVIRONNEMENT PYTHON : ROCm (AMD) -^> CUDA (NVIDIA)
echo =====================================================================
echo.

if not exist "%PY%" (
    echo [ERREUR] Python introuvable : %PY%
    echo Lance ce script depuis la RACINE du dossier portable ComfyUI,
    echo a cote des dossiers python_embeded\ et ComfyUI\.
    echo.
    pause
    exit /b 1
)

if not exist "ComfyUI\requirements.txt" (
    echo [ERREUR] ComfyUI\requirements.txt introuvable.
    echo Le dossier ComfyUI\ doit etre a cote de ce script.
    echo.
    pause
    exit /b 1
)

echo [1/6] Etat actuel de l'environnement
echo ---------------------------------------------------------------------
"%PY%" -c "import sys; print('Python  :', sys.version.split()[0])"
"%PY%" -c "import torch; print('PyTorch :', torch.__version__); print('CUDA    :', torch.cuda.is_available()); print('HIP     :', torch.version.hip)" 2>nul || echo PyTorch : non installe ou illisible
echo.
echo Paquets contenant "rocm" :
"%PY%" -s -m pip list --format freeze 2>nul | findstr /i "rocm" || echo   (aucun)
echo.

echo [2/6] Ce que ce script va faire
echo ---------------------------------------------------------------------
echo   - sauvegarder la liste des paquets dans packages_avant_migration.txt
echo   - desinstaller torch/torchvision/torchaudio et le SDK ROCm
echo   - installer PyTorch CUDA 13.0 (~3 Go de telechargement)
echo   - reinstaller les dependances de ComfyUI
echo   - verifier que la RTX 4090 est bien detectee
echo.
echo [!] Operation longue et non triviale. En cas d'echec, la solution de
echo [!] repli est le portable NVIDIA officiel (section 1 de MIGRATION_RTX4090.md).
echo.
set /p CONFIRM="Tape OUI puis Entree pour continuer (autre chose = annuler) : "
if /i not "%CONFIRM%"=="OUI" (
    echo.
    echo Annule. Aucune modification effectuee.
    pause
    exit /b 0
)
echo.

echo [3/6] Sauvegarde de la liste des paquets
echo ---------------------------------------------------------------------
"%PY%" -s -m pip freeze > packages_avant_migration.txt
if errorlevel 1 (
    echo [ERREUR] Impossible d'ecrire la sauvegarde. Arret.
    pause
    exit /b 1
)
echo   -^> packages_avant_migration.txt
echo.

echo [4/6] Desinstallation de la pile ROCm
echo ---------------------------------------------------------------------
for /f "tokens=1 delims==" %%p in ('%PY% -s -m pip list --format freeze 2^>nul ^| findstr /i "rocm"') do (
    echo   Suppression de %%p
    "%PY%" -s -m pip uninstall -y %%p
)
echo   Suppression de torch / torchvision / torchaudio
"%PY%" -s -m pip uninstall -y torch torchvision torchaudio
echo.

echo [5/6] Installation de PyTorch CUDA 13.0 + dependances ComfyUI
echo ---------------------------------------------------------------------
echo   Patiente, le telechargement est volumineux.
echo.
"%PY%" -s -m pip install --upgrade torch torchvision torchaudio --extra-index-url https://download.pytorch.org/whl/cu130 -r ComfyUI\requirements.txt
if errorlevel 1 (
    echo.
    echo [ERREUR] L'installation a echoue.
    echo Causes frequentes : coupure reseau, ou aucune roue cu130 compatible
    echo avec cette version de Python. Verifie la version affichee en [1/6].
    echo Repli : portable NVIDIA officiel, section 1 de MIGRATION_RTX4090.md.
    echo.
    pause
    exit /b 1
)
echo.

echo [6/6] Verification
echo ---------------------------------------------------------------------
"%PY%" -c "import sys, torch; ok = torch.cuda.is_available(); print('PyTorch :', torch.__version__); print('CUDA    :', torch.version.cuda); print('HIP     :', torch.version.hip, '(doit etre None)'); print('GPU     :', torch.cuda.get_device_name(0) if ok else 'AUCUN'); print('VRAM    :', round(torch.cuda.get_device_properties(0).total_memory/1024**3, 1), 'Go') if ok else None; sys.exit(0 if ok else 1)"
if errorlevel 1 (
    echo.
    echo [ECHEC] La carte n'est pas detectee par PyTorch.
    echo Verifie que HIP est bien None ci-dessus : s'il affiche encore une
    echo version, une trace de ROCm subsiste dans python_embeded.
    echo.
    pause
    exit /b 1
)

echo.
echo =====================================================================
echo   MIGRATION TERMINEE. Tu peux lancer run_nvidia_gpu.bat
echo =====================================================================
echo.
pause
exit /b 0
