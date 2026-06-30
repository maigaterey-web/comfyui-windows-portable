# CLAUDE.md

Guidance for AI assistants (and humans) working in this repository.

## What this repository is

This is **not** the ComfyUI application source tree. It is a thin **launcher and
configuration layer** that wraps a [ComfyUI](https://github.com/comfyanonymous/ComfyUI)
*Windows portable* install, tuned specifically for an **AMD Radeon RX 7900 XT (20 GB)
on ROCm + native PyTorch (Windows)**.

What is tracked here:

- Windows `.bat` launchers that start ComfyUI with different VRAM/performance profiles.
- An `update/` directory that pulls the latest ComfyUI code and (optionally) the
  ROCm-flavored PyTorch wheels.
- A one-shot installer for ComfyUI-Manager.
- Plain-text user instructions (`README_VERY_IMPORTANT.txt`).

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
├── python_embeded\          # embedded Python 3.12 + ROCm PyTorch  (gitignored)
├── ComfyUI\                 # the actual app, main.py, models\, etc. (gitignored)
├── ai_studio\               # video pipeline used by start.bat       (gitignored)
├── update\                  # **tracked** updater scripts
├── **run_*.bat**            # tracked launchers
├── **start.bat**            # tracked AI Studio menu launcher
├── **install-manager-for-portable-version.bat**
└── **README_VERY_IMPORTANT.txt**
```

Paths inside the `.bat` files are relative to this portable root (e.g.
`.\python_embeded\python.exe -s ComfyUI\main.py ...`), so the launchers must remain at
the repo root to work after the user copies them into the portable folder.

## The launchers (most important convention)

Every launcher boils down to invoking the embedded Python on ComfyUI's `main.py` with a
specific set of flags. They differ only in the **memory/performance profile** and the
**environment variables** they set. When adding or editing a launcher, keep this pattern.

| File | Profile | Key flags |
|------|---------|-----------|
| `run_amd_gpu.bat` | Fast / default. Keep models in VRAM. | `--highvram --async-offload --cache-ram 8 --reserve-vram 1.5` |
| `run_amd_gpu_lowvram.bat` | Memory-saving for OOM situations. | `--lowvram --disable-smart-memory --force-fp16 --cache-none --reserve-vram 4` |
| `run_amd_gpu_enable_dynamic_vram.bat` | Models larger than VRAM (LTX 22B, heavy Flux). | `--enable-dynamic-vram` (never combine with `--highvram`) |
| `run_ltx_lowvram.bat` | LTX-Video low-VRAM (upscale + long clips). | `--lowvram --disable-pinned-memory --cache-none ...` |
| `run_amd_gpu_ultra_optimized.bat` | **Interactive menu** with Fast / Heavy / TunableOp / Diagnostic modes. | see below |
| `run_amd_gpu_optimized.bat` | Older simple launcher (`cd` into `ComfyUI\`, runs `main.py` directly). | `--lowvram --disable-smart-memory ...` |
| `start.bat` | "AI Studio" menu — launches ComfyUI **and** the `ai_studio\pipeline.py` short-video pipeline. | `--fp16-vae --lowvram --listen 127.0.0.1 --port 8188` |

`run_amd_gpu_ultra_optimized.bat` is the most fully developed launcher and the best
reference for new work: it presents a numbered menu and sets the full ROCm environment
before dispatching to a mode. Its diagnostic mode (`[4]`) prints PyTorch/ROCm/HIP versions
and is handy for debugging.

### ROCm environment variables (set in the launchers)

These are the conventions to preserve. They make ROCm stable on RDNA3 / the RX 7900 XT:

- `HIP_VISIBLE_DEVICES=0` / `CUDA_VISIBLE_DEVICES=0` — use only the discrete GPU, ignore
  the Ryzen iGPU.
- `PYTORCH_HIP_ALLOC_CONF=expandable_segments:True` (and/or `PYTORCH_ALLOC_CONF=...`) —
  prevents VRAM fragmentation / out-of-memory errors.
- `HSA_ENABLE_SDMA=0` — avoids driver TDR timeouts when moving large models; `=1` may be
  faster but less stable.
- `TORCH_ROCM_AOTRITON_ENABLE_EXPERIMENTAL=1`, `MIOPEN_FIND_MODE=2` — RDNA3 matmul tuning
  (ultra-optimized launcher).
- `PYTORCH_TUNABLEOP_ENABLED=1` — only in the TunableOp menu mode; the first render of
  each op type is slow (calibration) but subsequent renders are ~10–15% faster.

### Common ComfyUI flags used here

`--windows-standalone-build`, `--cuda-device 0`, `--use-pytorch-cross-attention`,
`--mmap-torch-files`, `--async-offload`, `--preview-method auto`, plus VRAM knobs
`--highvram` / `--lowvram` / `--enable-dynamic-vram`, `--reserve-vram <GB>`,
`--cache-ram <GB>` / `--cache-none`, `--disable-smart-memory`, `--force-fp16`,
`--fp16-vae`, `--listen <addr> --port <port>`.

Note: ComfyUI accepts the CUDA-style flags (`--cuda-device`, `CUDA_VISIBLE_DEVICES`) even
on ROCm, because ROCm's PyTorch exposes the HIP backend through the CUDA API.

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
- `update/update_comfyui_and_python_dependencies.bat` — also upgrades the **ROCm 7.2.1
  PyTorch stack** by pip-installing pinned wheels from `repo.radeon.com` (torch 2.9.1,
  torchvision 0.24.1, torchaudio 0.24/2.9.1, rocm_sdk 7.2.1) plus ComfyUI's requirements.
  This is the canonical record of the supported ROCm/PyTorch versions — update these URLs
  together when bumping the ROCm release.
- `update/current_requirements.txt` — snapshot of ComfyUI's `requirements.txt` the updater
  compares against to decide whether to reinstall deps.

When changing supported versions, keep `update_comfyui_and_python_dependencies.bat` (wheel
URLs), `README_VERY_IMPORTANT.txt` (driver link), and any version mention in the launchers
in sync.

## Conventions & gotchas

- **Windows batch only.** Everything user-facing is `.bat`; there is no build system, no
  test suite, no linter. "Running" the project means running a launcher on a real Windows
  machine with the portable install present — it cannot be exercised in this repo or in
  Linux CI. Validate `.bat` edits by reading them carefully and keeping the established
  flag/env patterns; do not claim a launcher was "tested" unless it actually ran.
- **CRLF + ANSI.** These files are authored for Windows. Comments in launchers are in
  **French** (the maintainer's language) and some non-ultra files contain mojibake from
  accented characters (e.g. `recommand?s`). Match the existing language/style of the file
  you are editing; prefer plain ASCII for new comments to avoid encoding breakage.
- **`run_amd_gpu_optimized.bat.txt`** is a `.txt` variant of a launcher (a no-env-prefix
  fallback that calls `python main.py` directly after `cd`-ing into `ComfyUI`). Keep the
  `.txt` extension as-is unless asked otherwise — it is intentionally not executable.
- **`-s` flag** (`python.exe -s`) isolates the embedded interpreter from user site-packages;
  preserve it in launchers.
- **`extra_model_paths.yaml`** — to share models with another UI, the user renames
  `ComfyUI/extra_model_paths.yaml.example`. This lives in the gitignored `ComfyUI/` tree.
- **ComfyUI-Manager** is installed via `install-manager-for-portable-version.bat` (clones
  into `ComfyUI/custom_nodes/comfyui-manager` via gitpython).

## Git workflow

- Default branch: `main`.
- Commit messages follow Conventional Commits (`fix:`, `chore:`, etc.) as seen in history.
- This repo tracks only config/launcher/update files — never commit models, outputs,
  `python_embeded/`, the `ComfyUI/` app tree, or `ai_studio/` (all gitignored). If you find
  yourself staging large binaries or a `.pyc`, stop: check `.gitignore`.
