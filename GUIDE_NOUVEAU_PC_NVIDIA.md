# Guide d'installation — ComfyUI portable sur nouveau PC (GPU NVIDIA RTX)

Ce guide couvre l'installation complète de ComfyUI en version portable sur un PC Windows
équipé d'une carte **NVIDIA RTX**, ainsi que les réglages de performance selon la VRAM.

> **Important** : l'ancienne installation était configurée pour une AMD RX 7900 XT (ROCm).
> Les scripts `run_amd_gpu*.bat` ne fonctionneront **pas** sur un GPU NVIDIA.
> Utilisez les nouveaux scripts `run_nvidia_gpu*.bat` fournis dans ce dépôt.

---

## 1. Prérequis

1. **Windows 10/11 64 bits** à jour.
2. **Pilote NVIDIA récent** (Game Ready ou Studio) :
   https://www.nvidia.com/fr-fr/drivers/
   - Après installation, vérifiez avec `nvidia-smi` dans un terminal (cmd) :
     la carte et la version du pilote doivent s'afficher.
3. **7-Zip** pour décompresser l'archive : https://www.7-zip.org/
4. Au moins **30 Go d'espace disque libre** (ComfyUI + Python + quelques modèles),
   idéalement sur un **SSD NVMe** (le chargement des modèles est beaucoup plus rapide).

Pas besoin d'installer Python ni CUDA séparément : la version portable embarque tout.

---

## 2. Télécharger et installer ComfyUI portable (version NVIDIA)

1. Allez sur la page des releases officielles :
   https://github.com/comfyanonymous/ComfyUI/releases
2. Téléchargez **`ComfyUI_windows_portable_nvidia.7z`** (la variante NVIDIA, avec PyTorch CUDA inclus).
3. Décompressez l'archive avec 7-Zip, par exemple vers :
   ```
   C:\ComfyUI_windows_portable
   ```
   (même chemin que sur l'ancien PC — les scripts de ce dépôt s'y attendent).
4. Copiez les fichiers de ce dépôt (les `.bat`, le dossier `update\`) à la racine de
   `C:\ComfyUI_windows_portable`.

---

## 3. Récupérer vos modèles de l'ancien PC

Copiez le contenu de l'ancien dossier `ComfyUI\models\` vers le même emplacement sur
le nouveau PC :

| Type de fichier | Dossier de destination |
|---|---|
| Checkpoints (SDXL, Flux, etc.) | `ComfyUI\models\checkpoints\` |
| LoRA | `ComfyUI\models\loras\` |
| VAE | `ComfyUI\models\vae\` |
| ControlNet | `ComfyUI\models\controlnet\` |
| Upscalers | `ComfyUI\models\upscale_models\` |
| CLIP / text encoders | `ComfyUI\models\clip\` ou `ComfyUI\models\text_encoders\` |

Vos **workflows** se trouvent dans `ComfyUI\user\default\workflows\` — copiez-les aussi.

> Astuce : si vous partagez les modèles avec une autre interface, renommez
> `ComfyUI\extra_model_paths.yaml.example` en `extra_model_paths.yaml` et éditez les chemins.

---

## 4. Premier lancement

1. Double-cliquez sur **`run_nvidia_gpu.bat`** (fourni dans ce dépôt).
2. Attendez que la console affiche `To see the GUI go to: http://127.0.0.1:8188`.
3. Ouvrez http://127.0.0.1:8188 dans votre navigateur.
4. Si un nœud s'affiche en rouge : il manque un modèle dans `ComfyUI\models\checkpoints\`.
   Vous pouvez télécharger SDXL base ici :
   https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/blob/main/sd_xl_base_1.0_0.9vae.safetensors

### ComfyUI Manager (recommandé)

Pour installer facilement des custom nodes, lancez une fois
`install-manager-for-portable-version.bat`, puis redémarrez ComfyUI.

---

## 5. Optimisation des performances selon votre carte

Choisissez le script selon la VRAM de votre RTX (visible dans `nvidia-smi` ou le
Gestionnaire des tâches → Performance → GPU) :

| VRAM | Script conseillé | Réglages clés |
|---|---|---|
| **16 Go et +** (4080/4090, 5080/5090...) | `run_nvidia_gpu.bat` | `--highvram` : les modèles restent en VRAM, itérations plus rapides |
| **10–12 Go** (3080, 4070, 5070...) | `run_nvidia_gpu.bat` **sans** `--highvram` (retirez l'option) | Gestion mémoire automatique (normalvram) |
| **8 Go et moins** (3060 Ti, 4060...) | `run_nvidia_gpu_lowvram.bat` | `--lowvram` : déchargement agressif vers la RAM |

### Options utiles à connaître

- `--fast` : active des optimisations spécifiques RTX 40xx/50xx (fp16 accumulation, etc.).
  Déjà présent dans `run_nvidia_gpu.bat` ; retirez-la si vous avez une RTX 20xx/30xx et
  constatez des artefacts.
- `--reserve-vram N` : réserve N Go de VRAM pour Windows et les autres applications.
  Augmentez (ex. `2`) si vous avez des écrans haute résolution ou OBS en parallèle.
- `--cache-ram N` : cache jusqu'à N Go de modèles en RAM pour éviter les rechargements
  disque. Réglez selon votre RAM : 8 pour 32 Go de RAM, 16+ pour 64 Go.
- `--bf16-vae` : évite les images noires avec certains VAE, sans coût sur RTX 30xx et +.
- `--disable-smart-memory` : à essayer en dernier recours si vous avez des erreurs
  "out of memory" à répétition.

### Conseils généraux

- **RAM système** : 32 Go minimum conseillé pour SDXL/Flux ; 64 Go pour la vidéo (LTX, Wan).
- **Fichier d'échange Windows** : laissez-le géré automatiquement, sur le SSD.
- Fermez les applications gourmandes en VRAM (jeux, navigateur avec accélération GPU)
  pendant les générations.
- Mettez à jour ComfyUI régulièrement : `update\update_comfyui.bat`.

---

## 6. Dépannage rapide

| Symptôme | Solution |
|---|---|
| `torch.cuda.is_available() = False` / "no CUDA device" | Réinstallez le pilote NVIDIA, vérifiez `nvidia-smi` |
| Erreur "out of memory" | Passez au script lowvram, augmentez `--reserve-vram`, baissez la résolution |
| Images noires | Ajoutez `--bf16-vae` (ou `--fp16-vae`) |
| Lenteur extrême au chargement des modèles | Modèles sur SSD, augmentez `--cache-ram` |
| Le navigateur ne s'ouvre pas | Allez manuellement sur http://127.0.0.1:8188 |
