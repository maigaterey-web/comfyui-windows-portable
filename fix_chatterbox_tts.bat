@echo off
title Reparation Chatterbox TTS Server
color 0A

rem Chemin du serveur Chatterbox (modifiable, ou passe en 1er argument)
set CHATTERBOX=C:\Users\maiga\Chatterbox-TTS-Server
if not "%~1"=="" set CHATTERBOX=%~1

set VENV_PY=%CHATTERBOX%\.venv\Scripts\python.exe

echo.
echo REPARATION CHATTERBOX TTS - RTX 4090 (CUDA 12.4)
echo Dossier : %CHATTERBOX%
echo Python  : %VENV_PY%
echo.

if not exist "%VENV_PY%" (
    echo [ERREUR] Venv introuvable : %VENV_PY%
    echo Lance ce script avec le bon chemin en argument :
    echo    fix_chatterbox_tts.bat "C:\chemin\vers\Chatterbox-TTS-Server"
    pause
    exit /b 1
)

if not exist "%CHATTERBOX%\requirements.txt" (
    echo [ERREUR] requirements.txt introuvable dans %CHATTERBOX%
    pause
    exit /b 1
)

echo [OK] Venv et requirements.txt trouves
echo.

echo [1/4] Installation des dependances (requirements.txt)...
"%VENV_PY%" -m pip install -r "%CHATTERBOX%\requirements.txt"
if errorlevel 1 (
    echo [ATTENTION] Echec sur requirements.txt - tentative d'installation directe de chatterbox-tts...
    "%VENV_PY%" -m pip install chatterbox-tts
)
echo.

echo [2/4] Verification de l'import chatterbox...
"%VENV_PY%" -c "from chatterbox.tts import ChatterboxTTS" 2>nul
if errorlevel 1 (
    echo [ERREUR] Le module chatterbox ne s'importe toujours pas.
    echo Verifie la version de Python du venv (3.10 a 3.12 requis) :
    "%VENV_PY%" --version
    pause
    exit /b 1
)
echo [OK] Module chatterbox installe
echo.

echo [3/4] Verification de torch CUDA...
"%VENV_PY%" -c "import torch, sys; sys.exit(0 if torch.cuda.is_available() else 1)" 2>nul
if errorlevel 1 (
    echo [ATTENTION] torch a ete remplace par une version CPU - reinstallation de torch cu124...
    "%VENV_PY%" -m pip install --force-reinstall torch==2.5.1 torchaudio==2.5.1 --index-url https://download.pytorch.org/whl/cu124
)
"%VENV_PY%" -c "import torch; print('torch', torch.__version__, '- CUDA :', torch.cuda.is_available())"
echo.

echo [4/4] Reparation terminee.
echo.
set /p LANCER="Lancer le serveur maintenant ? (O/N) : "
if /i not "%LANCER%"=="O" exit /b 0

cd /d "%CHATTERBOX%"
"%VENV_PY%" server.py
pause
