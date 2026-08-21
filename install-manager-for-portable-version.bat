:: Se placer dans le dossier du script. Le /d est indispensable :
:: sans lui, un cd depuis un autre disque (le portable est sur H:)
:: ne change pas de lecteur et les chemins relatifs echouent.
cd /d "%~dp0"

.\python_embeded\python.exe -s -m pip install gitpython
.\python_embeded\python.exe -c "import git; git.Repo.clone_from('https://github.com/ltdrdata/ComfyUI-Manager', './ComfyUI/custom_nodes/comfyui-manager')"
.\python_embeded\python.exe -m pip install -r ./ComfyUI/custom_nodes/comfyui-manager/requirements.txt
