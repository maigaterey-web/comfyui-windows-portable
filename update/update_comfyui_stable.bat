@echo off
:: Se placer dans le dossier du script. Le /d est indispensable :
:: sans lui, un cd depuis un autre disque (le portable est sur H:)
:: ne change pas de lecteur et les chemins relatifs echouent.
cd /d "%~dp0"
..\python_embeded\python.exe .\update.py ..\ComfyUI\ --stable
if exist update_new.py (
  move /y update_new.py update.py
  echo Running updater again since it got updated.
  ..\python_embeded\python.exe .\update.py ..\ComfyUI\ --skip_self_update --stable
)
if "%~1"=="" pause
