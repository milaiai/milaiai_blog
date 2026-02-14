---
author: "Yubao"
title: "Colmap"
image: "https://demuc.de/colmap/sparse-reconstruction.png"
draft: false
date: 2024-01-19
description: "Colmap"
tags: ["colmap"]
archives: ["2024/01"]

---

# Overview

![](index/2026-02-12-17-17-56-image.png)

![Incremental Structure-from-Motion pipeline](https://colmap.github.io/_images/incremental-sfm.png)

# Install

- Get repo
  
  ```sh
  git clone https://github.com/colmap/colmap
  ```

- https://colmap.github.io/install.html

- install dependencies

```sh
sudo apt-get install x11-apps

sudo apt-get install \
    git \
    cmake \
    ninja-build \
    build-essential \
    libboost-program-options-dev \
    libboost-filesystem-dev \
    libboost-graph-dev \
    libboost-system-dev \
    libeigen3-dev \
    libflann-dev \
    libfreeimage-dev \
    libmetis-dev \
    libgoogle-glog-dev \
    libgtest-dev \
    libsqlite3-dev \
    libglew-dev \
    qtbase5-dev \
    libqt5opengl5-dev \
    libcgal-dev \
    libceres-dev
```

- ``vim CMakeLists.txt``
  
  ```sh
  set(CMAKE_CUDA_ARCHITECTURES 75 86)
  ```

- build
  
  ```sh
  git clone https://github.com/colmap/colmap.git
  cd colmap
  mkdir build
  cd build
  cmake .. -GNinja
  ninja
  sudo ninja install
  ```

# COLMAP 格式

- Refer: [Output Format &mdash; COLMAP 3.14.0.dev0 | 868aff92 (2026-02-09) documentation](https://colmap.github.io/format.html)

- sparse example:

```shell
sparse/                  # 或任意文件夹，包含以下三个文件
├── cameras.txt/.bin    # 相机内参（单行/相机）
├── images.txt/.bin     # 相机外参 + 关键点（两行/图像）  
└── points3D.txt/.bin   # 3D点云 + 颜色 + 轨迹
```

- dense example

```shell
├── images/              # 去畸变后的图像
├── sparse/              # 上述文件（已去畸变版本）
├── stereo/
│   ├── depth_maps/      # 深度图（.bin 格式，头+float32）
│   └── normal_maps/     # 法向图（同上，通道=3）
└── fused.ply            # 稠密点云
```

- 字段含义（文本格式):

| 文件           | 核心字段                                                                                    | 示例                                                                                   | 关键说明                                  |
| ------------ | --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ | ------------------------------------- |
| cameras.txt  | CAMERA_ID, MODEL, WIDTH, HEIGHT, PARAMS[]                                               | `1 PINHOLE 1920 1080 1500 1500 960 540`                                              | `PARAMS` 长度依模型而定                      |
| images.txt   | **行1**: `ID, QW,QX,QY,QZ, TX,TY,TZ, CAMERA_ID, NAME`<br>**行2**: `X, Y, POINT3D_ID` (重复) | `1 0.85 0.02 0.50 -0.14 -0.73 1.02 3.74 1 frame_0001.jpg`<br>`2362.39 248.498 58396` | 四元数+平移；`-1`表示未关联3D点                   |
| points3D.txt | `ID, X,Y,Z, R,G,B, ERROR, TRACK[]`                                                      | `63390 1.67 0.29 0.60 115 121 122 1.33 16 6542 15 7345`                              | `TRACK` 为 `(IMAGE_ID, POINT2D_IDX)` 对 |

# Datasets

- [South Building](https://github.com/colmap/colmap/releases/download/3.11.1/south-building.zip)

- [Gerrard Hall](https://github.com/colmap/colmap/releases/download/3.11.1/gerrard-hall.zip)

- Person Hall
  
  - [Part 1](https://github.com/colmap/colmap/releases/download/3.11.1/person-hall.zip)
  - [Part 2](https://github.com/colmap/colmap/releases/download/3.11.1/person-hall.z01)

- Graham Hall
  
  - [Part 1](https://github.com/colmap/colmap/releases/download/3.11.1/graham-hall.zip)
  - [Part 2](https://github.com/colmap/colmap/releases/download/3.11.1/graham-hall.z01)
  - [Part 3](https://github.com/colmap/colmap/releases/download/3.11.1/graham-hall.z02)
  - [Part 4](https://github.com/colmap/colmap/releases/download/3.11.1/graham-hall.z03)
  - [Part 5](https://github.com/colmap/colmap/releases/download/3.11.1/graham-hall.z04)
  - [Part 6](https://github.com/colmap/colmap/releases/download/3.11.1/graham-hall.z05)

# Possible Errors

## CUDA

error:

```sh
- Disabling interprocedural optimization
CMake Error at CMakeLists.txt:261 (message):
  You must set CMAKE_CUDA_ARCHITECTURES to e.g.  'native', 'all-major', '70',
  etc.  More information at
  https://cmake.org/cmake/help/latest/prop_tgt/CUDA_ARCHITECTURES.html
```

```sh
In the CMakeFile.txt, I add these lines:


set(CMAKE_CUDA_COMPILER "/usr/local/cuda/bin/nvcc")
set(CMAKE_CUDA_ARCHITECTURES 52 60 61 75 86)
set(Ceres_DIR "/mnt/data/Software/ceres-solver/lib/cmake/Ceres")

Upgrade cmake to version 3.26.1
cmake .. -GNinja
ninja
sudo ninja install
```

- Check the Cuda architectures

```sh
instead find what your GPU compute capability is using the command below
$ nvidia-smi --query-gpu=compute_cap --format=csv
```

- [COLMAP3.8在Ubuntu20.04 下的配置](https://zhuanlan.zhihu.com/p/611023946)

- [COLMAP-linux上跑通COLMAP](https://zhuanlan.zhihu.com/p/526135749)

# References

- [Linux 编译安装colmap](https://blog.csdn.net/Sakuya__/article/details/134766215)
- [colmap配置与使用](https://blog.csdn.net/zhingzt/article/details/127960418)
