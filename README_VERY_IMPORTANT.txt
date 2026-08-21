CONFIG DE CETTE INSTALLATION : RTX 4090 (24 Go) + Ryzen 7 5800X + 64 Go DDR4
Windows 11 Pro. Plateforme AM4 / PCIe 4.0, pas d'iGPU.
(Ces scripts etaient auparavant calibres pour une AMD RX 7900 XT / ROCm.
 Voir MIGRATION_RTX4090.md pour la procedure de bascule ROCm -> CUDA.)


PREREQUIS

Pilote NVIDIA recent (Game Ready ou Studio). Celui installe (32.0.16.1088)
convient deja. PyTorch CUDA 13.0 ou superieur
est obligatoire sur les RTX 20xx et au-dela : un build cu126 ne fonctionnera
PAS sur une 4090. Si ComfyUI ne demarre pas, mets d'abord le pilote a jour.


AVANT TOUT : SI TU VIENS DE L'INSTALLATION AMD

L'environnement Python livre avec l'ancienne installation contient PyTorch ROCm,
inutilisable sur une carte NVIDIA. Tant qu'il n'est pas remplace, aucun des
lanceurs ci-dessous ne demarrera. Lance d'abord :

  migrate_to_cuda.bat

(voir MIGRATION_RTX4090.md pour le detail et la solution de repli)


EN CAS DE PROBLEME : COLLECTER UN RAPPORT

  diagnostic_pc.bat

Script en lecture seule : il ne modifie rien. Il inventorie l'arborescence,
l'espace disque, Python, PyTorch (CUDA/HIP), les paquets installes, la version
de ComfyUI, les checkpoints, les custom nodes et nvidia-smi, puis ecrit le tout
dans diagnostic_pc.txt, pret a etre colle dans une conversation.


COMMENT LANCER

Usage courant (SD1.5, SDXL, SD3.5, Flux GGUF, Qwen) :

  run_nvidia_gpu.bat

Modeles qui depassent 24 Go (Flux dev fp16, LTX/WAN video, gros upscales) :

  run_nvidia_gpu_heavy_models.bat

Workflows video lourds (LTX, clips longs, upscale video) :

  run_ltx_video.bat

Menu avec tous les modes (turbo fp8, autotune, reseau local, diagnostic) :

  run_nvidia_gpu_ultra_optimized.bat

En dernier recours si la memoire sature quand meme :

  run_nvidia_gpu_lowvram.bat

Pipeline AI Studio (shorts / reels / tiktok) :

  start.bat


A SAVOIR SUR LES OPTIONS MEMOIRE

- La VRAM dynamique est ACTIVE PAR DEFAUT. Elle est desactivee par
  --highvram, --gpu-only, --novram et --cpu.
- --lowvram n'a AUCUN effet tant que la VRAM dynamique est active :
  il faut y ajouter --disable-dynamic-vram (c'est ce que fait le script
  lowvram ci-dessus).
- --cache-ram N = garder N Go de RAM LIBRE (marge), ce n'est PAS la taille
  du cache. Une valeur plus BASSE = cache plus agressif.
- Ne definis pas PYTORCH_CUDA_ALLOC_CONF=expandable_segments : ComfyUI
  active cudaMallocAsync par defaut sur cu130+ et concatene son backend a
  cette variable, les deux sont incompatibles.


SI TU AS UNE ERREUR ROUGE DANS L'UI

Verifie qu'un modele/checkpoint est bien present dans : ComfyUI\models\checkpoints

Le SDXL de base se telecharge ici :
https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/blob/main/sd_xl_base_1.0_0.9vae.safetensors


METHODE RECOMMANDEE POUR METTRE A JOUR

Code ComfyUI seul                  : update\update_comfyui.bat
Code + PyTorch CUDA + dependances  : update\update_comfyui_and_python_dependencies.bat


PARTAGER LES MODELES AVEC UNE AUTRE UI

Dans le dossier ComfyUI se trouve le fichier : extra_model_paths.yaml.example
Renomme-le en extra_model_paths.yaml et edite-le avec ton editeur prefere.
