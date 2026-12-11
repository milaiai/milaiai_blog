+++
categories = [
    "AI",
]
author = "milaiai"
title = "Dataset"
date = "2024-05-06"
description = "Dataset"
image = "/post/dataset/image-20240830144340168.png"
tags = [
    "Deep Learning",
    "Computer Vision",
    "SLAM",
]
archives = ["2024/05"]
draft = false
+++

# Overview



| Datasets                      | GPS | LIdar | Lane | Environment | Link                                            |
| ----------------------------- | --- | ----- | ---- | ----------- | ----------------------------------------------- |
| nuscenes                      | Y   | Y     | Y    | outdoor     | https://www.nuscenes.org/                       |
| waymo                         | Y   | Y     | Y    | outdoor     | https://waymo.com/open/                         |
| apolloscape                   | Y   | Y     | Y    | outdoor     | https://apolloscape.auto/                       |
| Oxford robotcar               | Y   | Y     | Y    | outdoor     | https://robotcar-dataset.robots.ox.ac.uk/       |
| Kitti                         | Y   | Y     | Y    | outdoor     | https://www.cvlibs.net/datasets/kitti/index.php |
| long-term visual localization | Y   | Y     | Y    | outdoor     | https://www.visuallocalization.net/             |





# 网上找到的国内下载地址

Refer: https://blog.csdn.net/qq_36170626/article/details/94902166

- KITTI

链接：https://pan.baidu.com/s/1htFmXDE 密码：uu20

- KITTI gt

链接:https://pan.baidu.com/s/1lX6VEhl2pPpU_3Wcp3VYdg 提取码:5ux2

- DSO

链接：https://pan.baidu.com/s/1eSRmeZK 密码：6x5b

- Mono

链接：https://pan.baidu.com/s/1jKaNB3C 密码：u57r

- EuRoC

链接：https://pan.baidu.com/s/1miXf40o 密码：xm59

KITTI raw data:https://pan.baidu.com/s/1TyXbifoTHubu3zt4jZ90Wg 提取码: n9ys



- [NYU RGB-D Dataset](http://cs.nyu.edu/~silberman/datasets/): Indoor dataset captured with a Microsoft Kinect that provides semantic labels.
- [TUM RGB-D Dataset](http://cvpr.in.tum.de/data/datasets/rgbd-dataset): Indoor dataset captured with Microsoft Kinect and high-accuracy motion capturing.
- [New College Dataset](http://www.robots.ox.ac.uk/NewCollegeData/): 30 GB of data for 6 D.O.F. navigation and mapping (metric or topological) using vision and/or laser.
- [The Rawseeds Project](http://www.rawseeds.org/): Indoor and outdoor datasets with GPS, odometry, stereo, omnicam and laser measurements for visual, laser-based, omnidirectional, sonar and multi-sensor SLAM evaluation.
- [Victoria Park Sequence](http://www-personal.acfr.usyd.edu.au/nebot/victoria_park.htm): Widely used sequence for evaluating laser-based SLAM. Trees serve as landmarks, detection code is included.
- [Malaga Dataset 2009](http://www.mrpt.org/Paper:Malaga_Dataset_2009) and [Malaga Dataset 2013](http://www.mrpt.org/MalagaUrbanDataset): Dataset with GPS, Cameras and 3D laser information, recorded in the city of Malaga, Spain.
- [Ford Campus Vision and Lidar Dataset](http://robots.engin.umich.edu/SoftwareData/Ford): Dataset collected by a Ford F-250 pickup, equipped with IMU, Velodyne and Ladybug.

# Kitti

http://datasets.lids.mit.edu/sparse-to-dense/data/kitti.tar.gz

- odometry-color

https://s3.eu-central-1.amazonaws.com/avg-kitti/data_odometry_color.ziphttps://s3.eu-central-1.amazonaws.com/avg-kitti/data_odometry_color.zip

- odometry-gray

https://s3.eu-central-1.amazonaws.com/avg-kitti/data_odometry_gray.zip

# EuRoC

[EuRoC_download](https://projects.asl.ethz.ch/datasets/doku.php?id=kmavvisualinertialdatasets)

```sh
# Machine Hall
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/machine_hall/MH_01_easy/MH_01_easy.zip
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/machine_hall/MH_02_easy/MH_02_easy.zip
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/machine_hall/MH_03_medium/MH_03_medium.zip
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/machine_hall/MH_04_difficult/MH_04_difficult.zip
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/machine_hall/MH_05_difficult/MH_05_difficult.zip

http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/machine_hall/MH_01_easy/MH_01_easy.bag
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/machine_hall/MH_02_easy/MH_02_easy.bag
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/machine_hall/MH_03_medium/MH_03_medium.bag
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/machine_hall/MH_04_difficult/MH_04_difficult.bag
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/machine_hall/MH_05_difficult/MH_05_difficult.bag

# Vicon Room 1
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/vicon_room1/V1_01_easy/V1_01_easy.zip
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/vicon_room1/V1_02_medium/V1_02_medium.zip
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/vicon_room1/V1_03_difficult/V1_03_difficult.zip

# Vicon Room 2
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/vicon_room2/V2_01_easy/V2_01_easy.zip
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/vicon_room2/V2_02_medium/V2_02_medium.zip
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/vicon_room2/V2_03_difficult/V2_03_difficult.zip

# Calibration Dataset
http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/calibration_datasets/
```

# Loop closure

- New College and City Centre https://www.robots.ox.ac.uk/~mobile/IJRR_2008_Dataset/data.html

# Papers

## DexCap

[1] C. Wang, H. Shi, W. Wang, R. Zhang, L. Fei-Fei, and C. K. Liu,  DexCap: Scalable and Portable Mocap Data Collection System for Dexterous Manipulation,  Jul. 04, 2024, *arXiv*: arXiv:2403.07788. 

![](image-20240830144340168.png)

## Universal Manipulation Interface

[1] C. Chi *et al.*,  Universal Manipulation Interface: In-The-Wild Robot Teaching Without In-The-Wild Robots,  Mar. 05, 2024, *arXiv*: arXiv:2402.10329. 

![](image-20240830144235703.png)

## **HIRO Hand**

- https://sites.google.com/view/hiro-hand/%E9%A6%96%E9%A1%B5

![](https://lh3.googleusercontent.com/xkw2JLC6wZH98qVg1qZEL06N1tzpJC-rHutPgFPlzUTPfuruWdd-s32W0FIgYAbKAZSpZ8mzJHkw0ziWSQfpLVyS6aC7QXkS_lqU0688ub3LlmWDAFM6-gVKmfIhgOcy=w1280)

# Others

- Omni6DPose
- FAB-MAP: https://www.robots.ox.ac.uk/~mobile/IJRR_2008_Dataset/

# Resources

- [youngguncho](https://github.com/youngguncho)/**[awesome-slam-datasets](https://github.com/youngguncho/awesome-slam-datasets)**
