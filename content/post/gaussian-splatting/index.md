---
author: "Yubao"
title: "3D gaussian splatting"
image: "img/cover.jpg"
draft: true
date: 2025-02-11
description: "3D Gausssian Splatting的安装与部署"
tags: ["3dgs"]
archives: ["2025/02"]

---

# Overview

![](index/2026-02-11-20-27-16-image.png)

# Install

## Install gaussian splatting

- Cuda 13.0

- build conda env

```sh
conda create -n gaussian_splatting python=3.10.13
conda activate gaussian_splatting

pip3 install torch torchvision torchaudio
pip3 install  plyfile tqdm  pillow
pip3 install  opencv-python joblib

pip3 install submodules/diff-gaussian-rasterization --no-build-isolation
pip3 install submodules/simple-knn --no-build-isolation
pip3 install submodules/fused-ssim --no-build-isolation

you can try "pip install --upgrade pip" if encountered some troubles
```

- torch

check torch version:

```python
python -c "import torch; print('PyTorch版本:', torch.__version__); print('CUDA是否可用:', torch.cuda.is_available()); print('CUDA版本:', torch.version.cuda if torch.cuda.is_available() else 'N/A'); print('GPU型号:', torch.cuda.get_device_name(0) if torch.cuda.is_available() else '无')"
```

```python
python - <<'EOF'
import torch
print(torch.__version__)
print(torch.cuda.is_available())
EOF
```

## Install SIBR_viewers

- Cuda issue， 11.5不支持XXX

在我电脑上发现有两个nvcc版本，系统上/usr/bin/nvcc与/usr/local/cuda/bin/nvcc版本不一致，此时，可以卸载掉系统上的nvcc

```sh
docker git:(master) ✗ nvcc --version
nvcc: NVIDIA (R) Cuda compiler driver
Copyright (c) 2005-2025 NVIDIA Corporation
Built on Wed_Aug_20_01:58:59_PM_PDT_2025
Cuda compilation tools, release 13.0, V13.0.88
Build cuda_13.0.r13.0/compiler.36424714_0
➜  docker git:(master) ✗ which nvcc
/usr/local/cuda/bin/nvcc
➜  docker git:(master) ✗ /usr/bin/nvcc --version
nvcc: NVIDIA (R) Cuda compiler driver
Copyright (c) 2005-2021 NVIDIA Corporation
Built on Thu_Nov_18_09:45:30_PST_2021
Cuda compilation tools, release 11.5, V11.5.119
Build cuda_11.5.r11.5/compiler.30672275_0
```

参考： 卸载所有相关的11.5包

```sh
sudo apt --purge remove \
 libcudart11.0 \
 nvidia-cuda-dev \
 nvidia-cuda-gdb \
 nvidia-cuda-toolkit \
 nvidia-cuda-toolkit-doc
```

- compute_70 issue

Issue: nvcc fatal : Unsupported gpu architecture 'compute_70'

Fix:  CUDA 13.0 不支持 compute_70 架构

Modify: 

``gaussian-splatting/SIBR_viewers/extlibs/CudaRasterizer/CudaRasterizer/CMakeLists.txt``

and find:

``set_target_properties(CudaRasterizer PROPERTIES CUDA_ARCHITECTURES "70;75;86")``

Just remove "70" is okay.

# How to Run

## Train

```shell
python3 train.py -s  /home/Data/3DGS/tandt_db/tandt/truck --eval
```

## View Results

```shell
./install/bin/SIBR_remoteGaussian_app
```

# Datasets

## Common datasets

- tandt_db
