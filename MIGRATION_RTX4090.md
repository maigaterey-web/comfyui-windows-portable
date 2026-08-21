# Migration RX 7900 XT (ROCm) -> RTX 4090 (CUDA)

Config cible : **NVIDIA RTX 4090 (24 Go VRAM) + 64 Go DDR4**, Windows.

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
2. L'extraire dans un nouveau dossier, par exemple `C:\ComfyUI_windows_portable\`.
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

Plus rapide, mais plus fragile (le `python_embeded` actuel est en Python 3.12
et garde des traces du SDK ROCm).

```bat
cd C:\ComfyUI_windows_portable\update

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

## 2. Reglages Windows / pilote

- **Pilote NVIDIA recent** obligatoire pour CUDA 13. Si ComfyUI refuse de
  demarrer, c'est le premier truc a mettre a jour.
- **Panneau de configuration NVIDIA → Gerer les parametres 3D → CUDA - Sysmem
  Fallback Policy → "Prefer No Sysmem Fallback"** (au moins pour `python.exe`).
  Sinon, des qu'un workflow depasse les 24 Go, le pilote deverse silencieusement
  en RAM systeme et la generation devient 5 a 10x plus lente au lieu de laisser
  ComfyUI gerer lui-meme l'offload.

## 3. Ce qui a change dans les scripts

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

## 4. Pistes de gain supplementaires

- **Mode Turbo** (`--fast fp16_accumulation fp8_matrix_mult`, entree [3] du
  menu) : les tensor cores fp8 d'Ada accelerent nettement les modeles fp8.
  Upstream le classe "non teste, peut degrader la qualite" — a valider sur tes
  workflows.
- **Sage Attention** : une fois `sageattention` installe dans `python_embeded`,
  ajouter `--use-sage-attention` donne un gain net sur les modeles video.
- **`--fast-disk`** : a ajouter dans `run_nvidia_gpu_heavy_models.bat` si le
  portable est sur un SSD NVMe rapide (offload disque plutot que RAM non pinnee).
