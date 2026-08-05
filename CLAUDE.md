# CLAUDE.md

Guidance for AI assistants (and humans) working in this repository.

## What this repository is

This is **not** the ComfyUI application source tree. It is a thin **launcher and
configuration layer** that wraps a [ComfyUI](https://github.com/comfyanonymous/ComfyUI)
*Windows portable* install, tuned specifically for an **NVIDIA GeForce RTX 4090
(24 GB, Ada) on Windows with the standalone CUDA PyTorch runtime**.

> History note: this repo previously targeted an AMD RX 7900 XT on ROCm. It was
> migrated to the RTX 4090 / CUDA. If you find lingering ROCm references
> (`HIP_*`, `HSA_*`, `repo.radeon.com`, `MIOPEN`, TunableOp), they are stale —
> remove or update them.

What is tracked here:

- Windows `.bat` launchers that start ComfyUI with different VRAM/performance profiles.
- An `update/` directory that pulls the latest ComfyUI code and (optionally) the
  CUDA PyTorch wheels.
- A one-shot installer for ComfyUI-Manager.
- Plain-text user instructions (`README_VERY_IMPORTANT.txt`) and a clean-install
  guide (`INSTALL_NVIDIA.txt`).

What is **intentionally absent** (see `.gitignore`): the ComfyUI app itself
(`ComfyUI/`), the embedded Python runtime (`python_embeded/`), all models/outputs/inputs,
and an `ai_studio/` pipeline. These exist only on the end user's machine. Do not assume
their contents are available in this repo; they are not, and CI/automation here cannot
run ComfyUI.

### Runtime layout on the target machine

On the user's PC the working directory is `C:\ComfyUI_windows_portable\` and the tree
looks like this (only the **bold** parts live in git):

```
ComfyUI_windows_portable\
├── python_embeded\          # embedded Python 3.13 + CUDA PyTorch    (gitignored)
├── ComfyUI\                 # the actual app, main.py, models\, etc. (gitignored)
├── ai_studio\               # video pipeline used by start.bat       (gitignored)
├── update\                  # **tracked** updater scripts
├── **run_nvidia_gpu*.bat**  # tracked launchers
├── **start.bat**            # tracked AI Studio menu launcher
├── **install-manager-for-portable-version.bat**
├── **README_VERY_IMPORTANT.txt**
└── **INSTALL_NVIDIA.txt**   # clean-install walkthrough
```

Paths inside the `.bat` files are relative to this portable root (e.g.
`.\python_embeded\python.exe -s ComfyUI\main.py ...`), so the launchers must remain at
the repo root to work after the user copies them into the portable folder.

The end user does a **clean install** by extracting the official
`ComfyUI_windows_portable_nvidia.7z` (from ComfyUI's GitHub releases) and copying these
tracked files on top. `INSTALL_NVIDIA.txt` is the canonical step-by-step.

## The launchers (most important convention)

Every launcher boils down to invoking the embedded Python on ComfyUI's `main.py` with a
specific set of flags. They differ only in the **memory/performance profile** and the
**environment variables** they set. When adding or editing a launcher, keep this pattern.

| File | Profile | Key flags |
|------|---------|-----------|
| `run_nvidia_gpu.bat` | Fast / default. Keep models in VRAM. | `--highvram --async-offload --mmap-torch-files --cache-ram 12 --reserve-vram 1` |
| `run_nvidia_gpu_fast_fp16_accumulation.bat` | Max speed on Ada (RTX 40). | adds `--fast fp16_accumulation` to the fast profile |
| `run_nvidia_gpu_lowvram.bat` | OOM / models exceeding 24 GB / shared GPU. | `--lowvram --cache-none --reserve-vram 2` |
| `run_nvidia_gpu_ultra_optimized.bat` | **Interactive menu**: Fast / fp16-accum / Low-VRAM / Diagnostic. | see below |
| `start.bat` | "AI Studio" menu — launches ComfyUI **and** the `ai_studio\pipeline.py` short-video pipeline. | `--fp16-vae --lowvram --listen 127.0.0.1 --port 8188` |

`run_nvidia_gpu_ultra_optimized.bat` is the most fully developed launcher and the best
reference for new work: it presents a numbered menu and sets the CUDA environment before
dispatching to a mode. Its diagnostic mode (`[4]`) prints PyTorch/CUDA versions and the
detected GPU, and is handy for debugging.

### CUDA environment variables (set in the launchers)

Keep these conventions:

- `CUDA_VISIBLE_DEVICES=0` — use only the RTX 4090; ignore any iGPU or second card.
  `--cuda-device 0` on the ComfyUI command line reinforces this.
- `PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True` — reduces VRAM fragmentation /
  out-of-memory errors.

That is deliberately the whole list — the standalone CUDA build needs no ROCm-style
tuning knobs. Do **not** re-introduce `HIP_VISIBLE_DEVICES`, `PYTORCH_HIP_ALLOC_CONF`,
`HSA_ENABLE_SDMA`, `MIOPEN_FIND_MODE`, or `PYTORCH_TUNABLEOP_ENABLED`; those were AMD/ROCm
only.

### Common ComfyUI flags used here

`--windows-standalone-build`, `--cuda-device 0`, `--highvram` / `--lowvram`,
`--fast fp16_accumulation` (Ada speed-up), `--async-offload`, `--mmap-torch-files`,
`--preview-method auto`, `--reserve-vram <GB>`, `--cache-ram <GB>` / `--cache-none`,
`--fp16-vae`, `--listen <addr> --port <port>`.

Note on `--cache-ram`: it caches models in **system RAM**, so the right value depends on
how much RAM the machine has. The launchers use `12` for the current 32 GB DDR4 target
(leaves headroom for Windows + ComfyUI); lower it on 16 GB machines, raise it on 64 GB+.

## The updater (`update/`)

- `update/update.py` — vendored copy of ComfyUI's official `.ci/update_windows/update.py`.
  It stashes local changes, creates a dated `backup_branch_…`, checks out `master`, and
  fast-forwards/merges `origin/master` of the **ComfyUI** repo (the path is passed as
  `argv[1]`, e.g. `..\ComfyUI\`). With `--stable` it checks out the latest version tag.
  It can **self-update** (copies a newer `update.py` from the app's `.ci` dir to
  `update_new.py` and re-runs) and reinstalls `requirements.txt` when it changed.
- `update/update_comfyui.bat` — normal update (calls `update.py ..\ComfyUI\`, handles the
  self-update re-run).
- `update/update_comfyui_stable.bat` — same but `--stable`.
- `update/update_comfyui_and_python_dependencies.bat` — also upgrades the **CUDA PyTorch
  stack** by pip-installing `torch torchvision torchaudio` from
  `https://download.pytorch.org/whl/cu130` (CUDA 13.0, matching the portable build) plus
  ComfyUI's requirements. This is the canonical record of the supported CUDA/PyTorch
  channel — bump the `whl/cuXXX` URL here when moving to a new CUDA build.
- `update/current_requirements.txt` — snapshot of ComfyUI's `requirements.txt` the updater
  compares against to decide whether to reinstall deps (GPU-agnostic; leave as-is unless
  syncing to a newer ComfyUI).

When changing supported versions, keep `update_comfyui_and_python_dependencies.bat` (CUDA
wheel channel), `README_VERY_IMPORTANT.txt` / `INSTALL_NVIDIA.txt` (driver + portable
download), and any version mention in the launchers in sync.

## Conventions & gotchas

- **Windows batch only.** Everything user-facing is `.bat`; there is no build system, no
  test suite, no linter. "Running" the project means running a launcher on a real Windows
  machine with the portable install present — it cannot be exercised in this repo or in
  Linux CI. Validate `.bat` edits by reading them carefully and keeping the established
  flag/env patterns; do not claim a launcher was "tested" unless it actually ran.
- **CRLF + ANSI.** These files are authored for Windows. Comments in launchers are in
  **French** (the maintainer's language). Prefer plain ASCII for new comments to avoid
  encoding breakage (avoid accented characters, which can turn into mojibake).
- **`-s` flag** (`python.exe -s`) isolates the embedded interpreter from user site-packages;
  preserve it in launchers.
- **`extra_model_paths.yaml`** — to share models with another UI, the user renames
  `ComfyUI/extra_model_paths.yaml.example`. This lives in the gitignored `ComfyUI/` tree.
- **ComfyUI-Manager** is installed via `install-manager-for-portable-version.bat` (clones
  into `ComfyUI/custom_nodes/comfyui-manager` via gitpython). This script is GPU-agnostic.

## Git workflow

- Default branch: `main`.
- Commit messages follow Conventional Commits (`fix:`, `chore:`, etc.) as seen in history.
- This repo tracks only config/launcher/update files — never commit models, outputs,
  `python_embeded/`, the `ComfyUI/` app tree, or `ai_studio/` (all gitignored). If you find
  yourself staging large binaries or a `.pyc`, stop: check `.gitignore`.
