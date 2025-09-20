+++
author = "Yubao"
title = "3DGS: Gaussian Splatting"
date = "2025-01-01"
description = "3DGS,  Gaussian Splatting"
tags = [
    "3DGS",
]
categories = [
    "3DGS",
]
image = "https://pica.zhimg.com/v2-3fc3be35b111477e3cc3c0133d581250_1440w.jpg"
draft = false
+++

# Introduction

3D Gaussian Splatting是一种用一组2d图像创建3d场景的方法，你只需要一个场景的视频或者一组照片就可以获得这个场景的高质量3d表示，使你可以从任何角度渲染它。它们是一类辐射场方法（如NeRF），但同时训练速度更快（同等质量）、渲染速度更快，并达到更好或相似的质量。3D Gaussian Splatting可以实现无界且完整的场景1080p分辨率下进行高质量实时（≥ 100 fps）视图合成。 

而3D Gaussian Splatting更进一步，将点云变成3d空间中的椭球体，每个椭球体都拥有位置\大小和选择都经过优化颜色和不透明度。当混合在一起时，可以产生从任何角度渲染的完整模型的可视化效果。 

![](image-20240112113825037.png)

```sh
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/usr/local/cuda-11.6/lib64
export PATH=$PATH:/usr/local/cuda-11.6/bin:/usr/bin
export CUDA_HOME=/usr/local/cuda-11.6
```

输入一系列图像，使用COLMAP从中构建点云，然后为点云中的每个点去初始化一个3D gaussian。每个3D gaussian都包含一组可学习的参数，包括中心点位置`self._xyz`（3D gaussian的均值）、球谐系数`self._features_dc`和`self._features_rest`（用来表示颜色）、尺度`self._scaling`、旋转参数`self._rotation`、不透明度`self._opacity`。给定一个相机视角，可以根据这些参数将这些3D gaussians投影到该视角下并进行渲染，得到一幅2D图像。在渲染所得的2D图像和真实的2D图像之间进行loss的计算，从而可以优化每个3D gaussian对应的可学习参数。

为了应对欠重建和过重建，在训练期间还会每隔一定间隔，对那些均值`self._xyz`的梯度超过一定阈值且尺度`self._scaling`小于一定阈值的3D gaussian进行克隆操作，对于那些均值`self._xyz`的梯度超过一定阈值且尺度`self._scaling`大于一定阈值的3D gaussian进行分割操作，并将opacity小于一定阈值的3D gaussians进行删除。

![aaaaaaaaaaaaaaaaa](image-20240130142338359.png)

# Guassian Splatting

## Install

```sh
conda create --name gaussian_splatting python=3.8

git submodule update --init --recursive

# Latest, require python 3.8
pip3 install torch torchvision torchaudio

# CUDA 11.8
conda install pytorch==2.1.1 torchvision==0.16.1 torchaudio==2.1.1 pytorch-cuda=11.8 -c pytorch -c nvidia
# CUDA 12.1
conda install pytorch==2.1.1 torchvision==0.16.1 torchaudio==2.1.1 pytorch-cuda=12.1 -c pytorch -c nvidia
# CPU Only
conda install pytorch==2.1.1 torchvision==0.16.1 torchaudio==2.1.1 cpuonly -c pyt

pip install submodules\diff-gaussian-rasterization
pip install submodules\simple-knn
pip install plyfile
pip install tqdm
```



https://repo-sam.inria.fr/fungraph/3d-gaussian-splatting/binaries/viewers.zip

## Implementation

- ORB-SLAM3
- 3D gaussian splatting

## Train

```sh
python train.py -s <path to COLMAP or NeRF Synthetic dataset>
```



## Details

- 計算出投影出來的半徑，原本是橢圓，這裏近似成圓 （preprocessCUDA）

- 計算它覆蓋了哪些像素 （getRect）

  - 把一個圖片分割成很多個小格了(16*16, tile)，計算圓與哪些格子有交集

- 計算每個高斯的前後順序

- 計算每個像素的着色 (renderCUDA)

  a-compositing

  block = tile

  thread = pixel

```sh
|a-x b| =0 
|b c-x |
```

- Inputs

g_points3D位置燈（G, 3)

g_rgb 顏色 (G, 3)

g_rotation 旋轉 (G, 4)

g_scale 軸的長度 (G, 3)

g_opacity 透明度 (G, 1)

- output
  - p_rgb顔色 (P, 3)
- backward

反向傳播回所有有參與render的gaussian

```sh
dL/dgp, dL/dgrgb, ...
(G, 3)
```

$$C = C_0 * a_0 + C_1* a_1 (1-a_0) + ... $$


$$
\frac{dL}{d_g{rgb}} = \frac{dL}{d_C} * \frac{dC}{d_g{rgb}} \\
\frac{dL}{d_go} = \frac{dL}{d_C} * \frac{dC}{d_go}
$$





## Data Structures

```py
class CameraInfo(NamedTuple):
    uid: int # frame id
    R: np.array
    T: np.array
    FovY: np.array
    FovX: np.array
    image: np.array
    image_path: str
    image_name: str
    width: int
    height: int
    
class BasicPointCloud(NamedTuple):
    points : np.array
    colors : np.array
    normals : np.array
    
def fetchPly(path):
    plydata = PlyData.read(path)
    vertices = plydata['vertex']
    positions = np.vstack([vertices['x'], vertices['y'], vertices['z']]).T
    colors = np.vstack([vertices['red'], vertices['green'], vertices['blue']]).T / 255.0
    normals = np.vstack([vertices['nx'], vertices['ny'], vertices['nz']]).T
    return BasicPointCloud(points=positions, colors=colors, normals=normals)

class SceneInfo(NamedTuple):
    point_cloud: BasicPointCloud
    train_cameras: list
    test_cameras: list
    nerf_normalization: dict
    ply_path: str

class Camera(nn.Module):
    def __init__(self, colmap_id, R, T, FoVx, FoVy, image, gt_alpha_mask,
                 image_name, uid,
                 trans=np.array([0.0, 0.0, 0.0]), scale=1.0, data_device = "cuda"
                 ):
        super(Camera, self).__init__()

        self.uid = uid
        self.colmap_id = colmap_id
        self.R = R
        self.T = T
        self.FoVx = FoVx
        self.FoVy = FoVy
        self.image_name = image_name

        try:
            self.data_device = torch.device(data_device)
        except Exception as e:
            print(e)
            print(f"[Warning] Custom device {data_device} failed, fallback to default cuda device" )
            self.data_device = torch.device("cuda")

        self.original_image = image.clamp(0.0, 1.0).to(self.data_device)
        self.image_width = self.original_image.shape[2]
        self.image_height = self.original_image.shape[1]

        if gt_alpha_mask is not None:
            self.original_image *= gt_alpha_mask.to(self.data_device)
        else:
            self.original_image *= torch.ones((1, self.image_height, self.image_width), device=self.data_device)

        self.zfar = 100.0
        self.znear = 0.01

        self.trans = trans
        self.scale = scale

        self.world_view_transform = torch.tensor(getWorld2View2(R, T, trans, scale)).transpose(0, 1).cuda()
        self.projection_matrix = getProjectionMatrix(znear=self.znear, zfar=self.zfar, fovX=self.FoVx, fovY=self.FoVy).transpose(0,1).cuda()
        self.full_proj_transform = (self.world_view_transform.unsqueeze(0).bmm(self.projection_matrix.unsqueeze(0))).squeeze(0)
        self.camera_center = self.world_view_transform.inverse()[3, :3]

```



# SplatTAm

## Install

```sh
conda create -n splatam python=3.10
```

dep:

```sh
sudo apt install xcb

pip install -i https://mirrors.aliyun.com/pypi/simple/ opencv-python

```

## Run & Results

```sh
 python scripts/splatam.py configs/tum/splatam.py

 python viz_scripts/online_recon.py configs/tum/splatam.py 
```



## Implementation

- [Grad SLAM](https://github.com/gradslam/gradslam/tree/main)



## Code Explaination

- 打印配置信息。
- 创建输出目录。
- 初始化WandB（可选）。
- 加载设备和数据集。
- 迭代处理RGB-D帧，进行跟踪（Tracking）和建图（Mapping）。
- 保存关键帧信息和参数。
- 最后，评估最终的SLAM参数。





## Issues

### Could not load the Qt platform plugin "xcb" 

- Problem

```sh
qt.qpa.plugin: Could not load the Qt platform plugin "xcb" in "/mnt/data/Software/anaconda3/envs/splatam/lib/python3.10/site-packages/cv2/qt/plugins" even though it was found.
```

- Solution

```sh
export QT_QPA_PLATFORM=offscreen 
```



# gaussian-splatting-cuda



https://github.com/MrNeRF/gaussian-splatting-cuda/tree/master



# Questions

- 重建時只用到單目圖像
- 特徵點的分佈與渲染質量有無關係
- getNerfppNorm 在Online输入时，应该如何修改
- 可视化Render结果

# PCD

## Visualize ply

```pthong
import open3d as o3d
# visualization of point clouds.
pcd = o3d.io.read_point_cloud('test.ply')
o3d.visualization.draw_geometries([pcd])
```

- https://blog.csdn.net/weixin_43486780/article/details/108578048
- [ply格式点云读取及可视化](https://blog.csdn.net/A_L_A_N/article/details/114988028)
- [Point-Clouds-Visualization](https://github.com/HuangCongQing/Point-Clouds-Visualization)

# Error List

## CUDA version

```sh
  RuntimeError:
      The detected CUDA version (12.3) mismatches the version that was used to compile
      PyTorch (11.3). Please make sure to use the same CUDA versions.
```

Solution:

```sh
an you try;

conda activate gaussian_splatting
pip list
to see what version of torch is installed?

then you could try;

pip3 install --upgrade pip setuptools
pip uninstall torch torchvision torchaudio

next;

pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121

then again
pip list

to check that torch-2.1.0+cu121 installed?

looking here I cant see torch-2.0.0 with cuda 12.0
https://download.pytorch.org/whl/torch/#:~:text=torch%2D2.1.0%2Bcu121.with.pypi.cudnn%2Dcp38%2Dcp38%2Dlinux_x86_64.whl
```

## Proxy

```sh
ProxyError: Conda cannot proceed due to an error in your proxy configuration.
Check for typos and other configuration errors in any '.netrc' file in your home directory,
any environment variables ending in '_PROXY', and any other system-wide proxy
configuration settings.
```

https://docs.anaconda.com/free/anaconda/configurations/proxy/

## opencv-python

```sh
opencv-python==4.1.0.25 is not available for anaconda environment on Ubuntu. the version opencv-python==4.3.0.36 and above pyqt version 5.9.2 works fine! solved the issue for me!
```

## No CMAKE_CUDA_COMPILER could be found

```sh
SET(CMAKE_CUDA_COMPILER /usr/local/cuda/bin/nvcc)

CUDACXX=/usr/local/cuda-11.7/bin/nvcc cmake -S 


export CUDA_HOME=/usr/local/cuda
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/usr/local/cuda/lib64:/usr/local/cuda/extras/CUPTI/lib64
export PATH=$PATH:$CUDA_HOME/bin
```


# Resources

- https://gsplat.tech/
- https://github.com/graphdeco-inria/gaussian-splatting.git
- https://github.com/aras-p/UnityGaussianSplatting
- [3D Gaussian Spaltting代码复现全流程与代码结构解读](https://blog.csdn.net/weixin_71780622/article/details/135484407)

- [3D Gaussian Splatting 代码解读](https://zhuanlan.zhihu.com/p/673703478)

- [3D Gaussian Splatting笔记](https://zhuanlan.zhihu.com/p/655325345)

- [Awesome 3D Gaussian Splatting Resources](https://github.com/MrNeRF/awesome-3D-gaussian-splatting)

