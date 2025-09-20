
+++
author = "Yubao"
title = "Nerf"
date = "2025-06-05"
description = "Nerf"
tags = [
    "Nerf",
]
categories = [
    "Nerf",
]
draft = false
image = "https://github.com/bmild/nerf/raw/master/imgs/pipeline.jpg"
+++

# Nerf

key points

- Volume Rendering
- MLP
- Positional Encoding
- Hierarchical sampling

Neural Radiance Field: 2D->3D

Volume Rendering: 3D->2D

# Nerf

https://github.com/bmild/nerf

## Install

```sh
 $ conda create --name nerf python=3.7

 pip install protobuf==3.20.1  \
 imageio \
 imageio-ffmpeg \
 configargparse
 
```

# F2NeRF

Forward Facing场景，相机朝向前方拍摄，相机所感知到的区域可以用一个视锥体来表示。现实世界是unbounted, 没有边界的。原始Nerf是用一个有限的空间来存储一个无边界的场景。因此我们需要对无边界的场景进行压缩表示。近处的场景，我们想保存的更细致一些。对于远处的场景，进行更大的压缩表示。
这里有个名词，叫作warp. 在Forward Facing 场景中，我们先根据near与far阈值，去除离相机特别近的，以及距离相机特别远的场景，然后通过NDC warp操作, warp到一个立方体之中。

---

另一种常见的拍摄形式是，相机绕目标进行360度进行拍摄。目标物体我们想要精细的表达出来，其它背景区域进行压缩。
Mip-NeRF 360，提出了Inverse sphere warp方法，对目标物体区域画一个圆，该区域不进行warp,将无边界的背景，warp 到外圆之中。Mip-NeRF 360用这种方式来表示无边界的场景。

如图所示，半径小于1的区域无影响，半径大于1的区域进行了压缩。

---

Forward Facing 与 360度 object centric 情景都是何用一个warp算法，将无边界的空间warp到一个有界存储间进行渲染与重建。
那么，对于自由轨迹的情形，我们应该如何操作。很难设定一个范围，用立方体把所有的视角都容纳进去。对于空的区域或较远的背景区域，我们不需要分配过多存储空间。
这是一个空和非空区域的体素分配问题，也是一个前景和背景的全素分配问题。
稠密的这个空间网格应该分配给前景景物，从而保留形状细节。
粗糙的网格应该放到背景空间里。

---

今天给大家分享的F2 NeRF，可适用于任何相机轨迹的输入。
现有的快速grid-based NeRF 训练网络，比如Instant NGP， Plenoxels， DVGO 或者TensoRF
主要是用来处理有边界的场景，它们依靠space warping来处理无边界的场景。
现在广泛应用的space-warping方法适用于forward facing 轨迹与360度以目标物体为中心的轨迹。
本文提出了Perspective warping方法来处理任意相机轨迹。

---

这篇文章的核心在于如何设计pwrspective warping函数。
当前在欧氏空间里划分的网格，并不能很好的契合实际的按照透视规律分布的菱形网格。

我们先看一个2D的例子。
F(x)是一个2D到2D的映射，一个二维空间的点，对对应到 （c1(x), c2(x)), C1(x) 是2D点在C1相机的投影，以此类推。灰色区域的点所投影到相机的点是一样的，其RGB值都是一样的。

3维的warp函数是通过2D的warp函数类比过来的。
定义1 在3D欧式空间中给定一个区域S，以及能看到该空间的一个相机集合。3维空间的warp 函数F是一个3D到3D的映射。对于S区域内任意给定的两个点x1与x2，这两个边在warp空间中的距离表示为它们在所有可视相机中投影的距离之和。

---

下面介绍3D perspective warping。
给定区域S与可视相机集合，我们首先来构建y，y=G(x) 是把当前点(x, y, z)在所有相机上的投影拼接起来构成的一个向量。显然这个向量是2nc维的，我们F(x)是一个3D到3D的映射，因此，我们需要将2nc维进行降维，降到3维。这个过程是一个PCA，主成份分解的过程，通过矩阵M，将向量y=G(x)降维到3维。

---

问题1 讲解了变换矩阵M是如何构建出来的。我们先从原始欧式空间中均匀采样$n_p$个点，这些点向$n_c$个相机上进行投影，得到一个投影矩阵，然后对过PCA分解，得到3*2nc维的M矩阵。
通过矩阵M左乘$y_i$，就得到$z_j$,$z_j$是3维的。至此，我们的3D pwerspective warping函数就构建出来的。

---

图4 是2D的warp后的结果示例。两个相机的夹角为$\theta$. 当 $\theta = 30$ 时，越远的点压缩比例越大。

---

下面介绍如何进行采样。我们需要计算出在原始空间中的采样步长$\delta$. 当前采样点$x_i$与下一个采样点$x_{i+1}$之间要满足这个约束,即它们在warp空间中的距离要小于L。 L控制着采样密度。公式（5）通过线性近似，可以计算出步长$\delta$.

---

Loss Function的设计：

误差共有三项，第一项为颜色重建误差，后两项为归一化误差。
第二项为disparity loss. 第三项为total varation loss. 它用来促使两个相邻八叉树节点间具有相似的density 与 color.

---

F2NeRF将整体空间划分成很多个子空间，使用八叉树进行管理，每个八叉树节点都有自己独立的hash函数。
不同子空间中的点，通过不同的warp函数，映射到一个归一化的空间网格之中。然后通过三线性插值得到位置编码，之后通过不同的hash表查到特征。最后indexed feature与视角方向，通过一个MLP后，渲染得到颜色与体密度。

---

F2NeRF在三个数据集上进行了实验，分别是Free dataset, LLFF dataset 与 NeRF-360 dataset。
LPIPS(Learned Perceptual Image Patch Similarity）是学习感知图像块相似度，
SSIM (Structural SIMilarity) 是结构相似性，
PSNR (Peak Signal-to-Noise Ratio) 是峰值信噪比。
本方训练时间相对较短，13m左右，并且各项指标表现比 Plenoxels，DVGO， 或TensoRF要好。

---

本方使用不同的warp函数与采样方法组合进行了试验，perspective warping 与pwrspective sample的组合取得了最好的效果。

---

总结：
在无边界场景的NVS任务中，之前的NeRF方法主要依赖NCC warping 或者是inverse sphere warping来处理forward-facing 相机轨迹或360度以物体为中心的相机轨迹。
本文提出了Perspective warping方法，该方法可适用于任意相机轨迹。
本文比较好的解决了近景与远景，空与非空区域的空间分配问题。为大场景的SLAM应用提供了一个比较好的思路。


---

# Githubs

- https://github.com/MatrixBrain/awesome-NeRF

# Videoes

- bilibili-早上好悬崖 [Nerf](https://www.bilibili.com/video/BV1c34y1B7Hx/?spm_id_from=333.788&vd_source=f6aa186edd20e449545aecf6d36f2e08)
- [bilibili-一分钟论文 NeRFuser 基于多个NeRF配准融合的场景表示](https://www.bilibili.com/video/BV1Gz4y1e7DM/?spm_id_from=333.337.search-card.all.click&vd_source=f6aa186edd20e449545aecf6d36f2e08)
- [意の茗](https://space.bilibili.com/355024665)

# Resources
- https://vincentqin.tech/
- [Ray-Tracing: Generating Camera Rays](https://www.scratchapixel.com/lessons/3d-basic-rendering/ray-tracing-generating-camera-rays/generating-camera-rays.html)



## Errors

- Error

```sh
TypeError: Descriptors cannot not be created directly.
If this call came from a _pb2.py file, your generated code is out of date and must be regenerated with protoc >= 3.19.0.
If you cannot immediately regenerate your protos, some other possible workarounds are:
 1. Downgrade the protobuf package to 3.20.x or lower.
 2. Set PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION=python (but this will use pure-Python parsing and will be much slower).
```

Solution

```sh
pip3 install protobuf==3.20.1  
```

- Error 

  https://github.com/bmild/nerf/issues/190

```sh
TypeError: read() got an unexpected keyword argument 'ignoregamma'
```

Solution 1:

load_llff.py

```sh
return imageio.imread(f, format="PNG-PIL", ignoregamma=True)
```

Solution 2:

```sh
Based on the imageio doc imageio.plugins.pillow.PillowPlugin.read it seems to have change it to apply_gamma .
in load_llff.py line 110 change ignoregamma=True to apply_gamma=False worked for me.
```

## References

- [NERF-SUPERVISION 生成新数据集](https://blog.csdn.net/zenglongjian/article/details/131022939)

# Instant NGP

- git clone --recursive https://github.com/NVlabs/instant-ngp.git

  一定别忘这个recursive

- build

```sh
➜  instant-ngp git:(master) cmake . -B build

CMake Error at dependencies/tiny-cuda-nn/CMakeLists.txt:202 (message):
  CUDA version too low.  tiny-cuda-nn require CUDA 10.2 or higher.

-- Configuring incomplete, errors occurred!
```

CUDA版本太低,检查本机CUDA版本：

```sh
➜ nvidia-smi
Fri Oct 20 18:47:39 2023
+-----------------------------------------------------------------------------+
| NVIDIA-SMI 525.125.06   Driver Version: 525.125.06   CUDA Version: 12.0     |
|-------------------------------+----------------------+----------------------+
| GPU  Name        Persistence-M| Bus-Id        Disp.A | Volatile Uncorr. ECC |
| Fan  Temp  Perf  Pwr:Usage/Cap|         Memory-Usage | GPU-Util  Compute M. |
|                               |                      |               MIG M. |
|===============================+======================+======================|
|   0  NVIDIA GeForce ...  Off  | 00000000:01:00.0  On |                  N/A |
| 18%   41C    P8    17W / 250W |   1012MiB / 11264MiB |      2%      Default |
|                               |                      |                  N/A |
+-------------------------------+----------------------+----------------------+

➜ nvcc --version
nvcc: NVIDIA (R) Cuda compiler driver
Copyright (c) 2005-2019 NVIDIA Corporation
Built on Sun_Jul_28_19:07:16_PDT_2019
Cuda compilation tools, release 10.1, V10.1.243
```

Check https://github.com/NVlabs/tiny-cuda-nn/blob/master/CMakeLists.txt:

```sh
if (CUDA_VERSION VERSION_LESS 10.2)
	message(FATAL_ERROR "CUDA version too low. tiny-cuda-nn require CUDA 10.2 or higher.")
endif()
```

Error Reason: Cuda version 10.1 is less than 10.2.

Install CUDA:

```sh
wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2004/x86_64/cuda-ubuntu2004.pin
sudo mv cuda-ubuntu2004.pin /etc/apt/preferences.d/cuda-repository-pin-600
wget https://developer.download.nvidia.com/compute/cuda/12.3.0/local_installers/cuda-repo-ubuntu2004-12-3-local_12.3.0-545.23.06-1_amd64.deb
sudo dpkg -i cuda-repo-ubuntu2004-12-3-local_12.3.0-545.23.06-1_amd64.deb
sudo cp /var/cuda-repo-ubuntu2004-12-3-local/cuda-*-keyring.gpg /usr/share/keyrings/
sudo apt-get update
sudo apt-get -y install cuda-toolkit-12-3
```

