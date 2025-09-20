---
author: "Yubao"
title: "Colmap"
image: "img/cover.jpg"
draft: true
date: 2024-01-19
description: "Colmap"
tags: ["colmap"]
archives: ["2024/01"]
---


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
