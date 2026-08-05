This portable install is configured for an NVIDIA GeForce RTX 4090 (24 GB).

Make sure your NVIDIA drivers are up to date (Game Ready or Studio):
https://www.nvidia.com/download/index.aspx
The portable build ships its own PyTorch CUDA runtime, so you do NOT need to
install CUDA Toolkit separately - just keep the GPU driver recent.

HOW TO RUN:

Normal / fastest use:

run_nvidia_gpu.bat

For maximum speed on the RTX 40 series (Ada), try fp16 accumulation:

run_nvidia_gpu_fast_fp16_accumulation.bat

If you get out-of-memory errors (very large models, GPU shared with other apps):

run_nvidia_gpu_lowvram.bat

Or use the interactive menu (Fast / fp16 accumulation / Low VRAM / Diagnostic):

run_nvidia_gpu_ultra_optimized.bat

IF YOU GET A RED ERROR IN THE UI MAKE SURE YOU HAVE A MODEL/CHECKPOINT IN: ComfyUI\models\checkpoints

You can download the stable diffusion XL one from: https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/blob/main/sd_xl_base_1.0_0.9vae.safetensors


RECOMMENDED WAY TO UPDATE:
To update the ComfyUI code: update\update_comfyui.bat
To also upgrade PyTorch CUDA + all deps: update\update_comfyui_and_python_dependencies.bat


TO SHARE MODELS BETWEEN COMFYUI AND ANOTHER UI:
In the ComfyUI directory you will find a file: extra_model_paths.yaml.example
Rename this file to: extra_model_paths.yaml and edit it with your favorite text editor.
