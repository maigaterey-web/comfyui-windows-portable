# Migration RX 7900 XT (ROCm) -> RTX 4090 (CUDA)

Config cible : **NVIDIA RTX 4090 (24 Go VRAM) + AMD Ryzen 7 5800X (8C/16T, AM4)
+ 64 Go DDR4**, Windows 11 Pro (build 26200), pilote NVIDIA 32.0.16.1088.

## 1. Le point bloquant

Le dossier `python_embeded/` de l'ancienne installation contient **PyTorch ROCm**
(`torch-2.9.1+rocm7.2.1`) et le SDK ROCm d'AMD. Rien de tout cela ne fonctionne
sur une carte NVIDIA : au lancement, `torch.cuda.is_available()` renverra `False`
ou ComfyUI plantera au chargement du modele.

Les `.bat` de ce depot ont ete reecrits pour CUDA, mais **il faut aussi refaire
l'environnement Python**. Deux voies :

### Option A — Repartir du portable NVIDIA officiel (recommande)

1. Telecharger
   [`ComfyUI_windows_portable_nvidia.7z`](https://github.com/comfyanonymous/ComfyUI/releases/latest/download/ComfyUI_windows_portable_nvidia.7z)
   (Python 3.13 + PyTorch CUDA 13.0, prevu pour les RTX 20xx et superieures).
   Ne prends **pas** la variante `_cu126` : elle est reservee aux GTX 10xx et
   plus anciennes.
2. L'extraire dans un nouveau dossier sur le disque H, par exemple
   `H:\ComfyUI_windows_portable\`.
3. Recuperer depuis l'ancienne installation :
   - `ComfyUI\models\` (checkpoints, LoRA, VAE, upscalers…)
   - `ComfyUI\user\` (workflows sauvegardes et parametres de l'UI)
   - `ComfyUI\input\` et `ComfyUI\output\`
   - `ComfyUI\extra_model_paths.yaml` s'il existe
   - le dossier `ai_studio\` (pipeline des shorts)
4. **Ne pas** recopier `custom_nodes\` tel quel : les nodes qui embarquent des
   binaires compiles pour ROCm doivent etre reinstalles. Reinstalle-les via le
   Manager (`install-manager-for-portable-version.bat`).
5. Copier les `.bat` de ce depot a la racine du nouveau portable.

### Option B — Convertir l'installation existante sur place

**Le plus simple : double-clique `migrate_to_cuda.bat` a la racine du portable.**
Il affiche l'etat courant, demande confirmation (il faut taper `OUI`), sauvegarde
la liste des paquets dans `packages_avant_migration.txt`, desinstalle tout ce qui
contient `rocm` ainsi que torch/torchvision/torchaudio, reinstalle PyTorch cu130
avec les dependances de ComfyUI, puis verifie que la 4090 repond. Il s'arrete
avec un message clair a la premiere etape qui echoue.

Le detail des commandes, si tu preferes les passer a la main :

Plus rapide, mais plus fragile (le `python_embeded` actuel est en Python 3.12
et garde des traces du SDK ROCm).

```bat
cd /d H:\ComfyUI_windows_portable\update

:: verifier ce qui est installe cote AMD
..\python_embeded\python.exe -s -m pip list | findstr /i "rocm torch"

:: desinstaller la pile ROCm (adapter les noms a la sortie ci-dessus)
..\python_embeded\python.exe -s -m pip uninstall -y torch torchvision torchaudio rocm-sdk-core rocm-sdk-libraries-custom rocm

:: reinstaller PyTorch CUDA 13.0
..\python_embeded\python.exe -s -m pip install --upgrade torch torchvision torchaudio --extra-index-url https://download.pytorch.org/whl/cu130
```

Ensuite, verifier avec l'option **[6] Diagnostic Systeme** de
`run_nvidia_gpu_ultra_optimized.bat` : `CUDA dispo` doit etre `True`,
`ROCm/HIP` doit etre `None`.

## 2. Ce que la plateforme AM4 / DDR4 implique

Le PC precedent etait un Ryzen 7 7800X3D (AM5, DDR5). Le 5800X est en AM4 avec
de la DDR4 : la bande passante RAM est nettement plus basse (~50 Go/s en dual
channel contre ~80-90 Go/s en DDR5). Le GPU n'y perd rien (la 4090 est une carte
PCIe 4.0 x16, pleinement alimentee par l'AM4), mais **tout aller-retour
VRAM <-> RAM coute plus cher qu'avant**. Consequences pratiques :

- Privilegier `run_nvidia_gpu.bat` (`--highvram`, modeles residents en VRAM)
  chaque fois que le modele tient dans les 24 Go. C'est le mode qui evite
  justement les transferts.
- Sur les modeles qui debordent, `--fast-disk` (offload disque plutot que RAM
  non pinnee) est **active par defaut** dans `run_nvidia_gpu_heavy_models.bat`,
  `run_ltx_video.bat` et le mode [2] du menu : le portable est sur un NVMe (H:),
  et face a de la DDR4 la RAM non pinnee n'a plus l'avance qu'elle avait sur la
  machine precedente. Upstream le documente comme un "peut etre plus rapide" :
  si tu ne constates pas de gain, retire simplement le flag.
- A noter : les poids des modeles et l'offload disque partagent le meme NVMe.
  Un NVMe encaisse tres bien les I/O concurrentes, mais c'est la premiere chose
  a soupconner si les temps de chargement se degradent en mode lourd.
- Le 5800X n'ayant pas d'iGPU, `CUDA_VISIBLE_DEVICES=0` ne sert plus a exclure
  quoi que ce soit ; la variable est conservee au cas ou tu ajouterais un
  second GPU.

### Note sur le disque H:

Le portable n'est pas sur `C:`. Tous les lanceurs de ce depot commencent par
`cd /d "%~dp0"` : le `/d` est ce qui autorise le changement de lecteur, sans lui
un `cd` depuis une invite ouverte sur `C:` ne bouge pas et tous les chemins
relatifs (`.\python_embeded\...`) partent sur le mauvais disque. Meme piege
quand tu tapes toi-meme la commande : `cd H:\...` depuis `C:` ne fait
visiblement rien, il faut `cd /d H:\...` (ou taper `H:` puis `cd`).

## 3. Reglages Windows / pilote

- **Pilote NVIDIA** : `nvidia-smi` confirme la branche **610.88**, exposant
  **CUDA 13.3**. Les wheels cu130 passent sans probleme (compatibilite des
  versions mineures de CUDA), et le nightly cu132 serait meme utilisable.
  Rien a mettre a jour de ce cote.
- **VRAM reellement disponible : 23028 Mio**, pas 24576 : le modele WDDM en
  reserve une partie, et l'ecran est branche sur la 4090 (`Disp.A: On`).
- **Le bureau consomme deja ~1320 Mio au repos** (Firefox, Edge, WebView2,
  applications Electron, overlay NVIDIA, widgets). C'est pour cela que les
  lanceurs reservent `--reserve-vram 2` et non 1. Budget effectif pour les
  modeles : **~21 Go**. Ferme les navigateurs avant une grosse generation, ou
  monte la reserve a 3.
- **Panneau de configuration NVIDIA → Gerer les parametres 3D → CUDA - Sysmem
  Fallback Policy → "Prefer No Sysmem Fallback"** (au moins pour `python.exe`).
  Sinon, des qu'un workflow depasse les 24 Go, le pilote deverse silencieusement
  en RAM systeme et la generation devient 5 a 10x plus lente au lieu de laisser
  ComfyUI gerer lui-meme l'offload.

## 4. Ce qui a change dans les scripts

| Avant (ROCm)                           | Maintenant (CUDA)                     |
|----------------------------------------|---------------------------------------|
| `run_amd_gpu.bat`                       | `run_nvidia_gpu.bat`                  |
| `run_amd_gpu_lowvram.bat`               | `run_nvidia_gpu_lowvram.bat`          |
| `run_amd_gpu_enable_dynamic_vram.bat`   | `run_nvidia_gpu_heavy_models.bat`     |
| `run_amd_gpu_ultra_optimized.bat`       | `run_nvidia_gpu_ultra_optimized.bat`  |
| `run_ltx_lowvram.bat`                   | `run_ltx_video.bat`                   |
| `run_amd_gpu_optimized.bat` (+ doublon `.bat.txt`) | supprime — remplace par le mode [5] Reseau local du menu |

Variables d'environnement **supprimees** (sans aucun effet sur NVIDIA) :
`HIP_VISIBLE_DEVICES`, `PYTORCH_HIP_ALLOC_CONF`, `HSA_ENABLE_SDMA`,
`MIOPEN_FIND_MODE`, `TORCH_ROCM_AOTRITON_ENABLE_EXPERIMENTAL`,
`PYTORCH_TUNABLEOP_ENABLED`.

Flags ComfyUI retires :

- `--use-pytorch-cross-attention` : c'etait un contournement ROCm. Sur NVIDIA,
  ComfyUI choisit deja le meilleur backend disponible.
- `--force-non-blocking` : documente comme utile sur les systemes **non**-NVIDIA.
- `--async-offload` : deja actif par defaut sur NVIDIA.
- `--force-fp16` / `--fp16-vae` : sur Ada, bf16 et fp8 sont mieux geres
  automatiquement ; `--fp16-vae` peut produire des images noires.
- `--enable-dynamic-vram` : la VRAM dynamique est active par defaut.

Correction au passage : `run_ltx_lowvram.bat` appelait
`..\python_embeded\python.exe` avec `ComfyUI\main.py` en chemin relatif et sans
`cd` — il ne pouvait pas fonctionner depuis la racine du portable.

## 5. Pistes de gain supplementaires

- **Mode Turbo** (`--fast fp16_accumulation fp8_matrix_mult`, entree [3] du
  menu) : les tensor cores fp8 d'Ada accelerent nettement les modeles fp8.
  Upstream le classe "non teste, peut degrader la qualite" — a valider sur tes
  workflows.
- **Sage Attention** : une fois `sageattention` installe dans `python_embeded`,
  ajouter `--use-sage-attention` donne un gain net sur les modeles video.
- **`--fast-disk`** : deja actif dans les lanceurs concernes (voir section 2).
