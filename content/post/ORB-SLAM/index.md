+++
author = "Yubao"
title = "ORB_SLAM3"
date = "2024-12-10"
description = "ORB_SLAM3"
image = "https://camo.githubusercontent.com/1b85904badac830a45287a07cc68d4473141c343248512c51ee77324ad91112a/68747470733a2f2f696d672e796f75747562652e636f6d2f76692f48794c4e712d39384c526f2f302e6a7067"
tags = [
    "ORB_SLAM", "SLAM",
]
categories = [
    "SLAM",
]
archives = ["2024/12"]
draft = false
+++

# Get ORB_SLAM3

```sh
git clone https://github.com/yubaoliu/ORB_SLAM3.git
cd ORB_SLAM3
git checkout dev
```

# Deploy ORB_SLAM3

- Build OpenCV
  OpenCV will be installed when you install the ROS.

- Build thirdparties

```sh
chmod +x build.sh
./build.sh
```


# 使用Realsense运行ORB_SLAM3
- Start realsense camera node

```sh
roslaunch realsense2_camera rs_rgbd.launch
```

- Start ORB_SLAM3 node

```sh
roslaunch orb_slam3 realsense.launch 
```

## Run Datasets

```sh
#!/bin/bash

DATASET_PATH="/mnt/dataset/Modified_VECtor"
ORB_SLAM_WS="/mnt/data/Project/ORB_SLAM/ORB_SLAM3-org"

EXE="${ORB_SLAM_WS}/Examples/Stereo-Inertial/stereo_inertial_euroc"
RESULT_PATH="/mnt/share/vector-orbslam-result/result"

CURENT_DIR=`pwd`

rm $RESULT_PATH -rf
if [ ! -d ${RESULT_PATH} ]; then
    mkdir -p ${RESULT_PATH}
fi

cd $RESULT_PATH

for SCENE in  'corridors_walk1.synced.merged_euroc'  'robot_fast1.synced.merged_euroc' 'board_slow1.synced.merged_euroc' 'hdr_normal1.synced.merged_euroc' 'sofa_normal1.synced.merged_euroc' 'desk_fast1.synced.merged_euroc' 'robot_normal1.synced.merged_euroc' 'mountain_fast1.synced.merged_euroc' 'desk_normal1.synced.merged_euroc'  'school_dolly1.synced.merged_euroc'   'units_scooter1.synced.merged_euroc' 'corner_slow1.synced.merged_euroc'  'mountain_normal1.synced.merged_euroc'  'school_scooter1.synced.merged_euroc' 'corridors_dolly1.synced.merged_euroc' 'hdr_fast1.synced.merged_euroc'  'sofa_fast1.synced.merged_euroc'
do
    echo "=============================$SCENE ======================================"
    echo "${EXE} "${ORB_SLAM_WS}/Vocabulary/ORBvoc.txt" "${ORB_SLAM_WS}/Examples/Stereo-Inertial/VECtor.yaml"  ${DATASET_PATH}/${SCENE}  "${DATASET_PATH}/${SCENE}/timeStamp.txt" ${SCENE}"

    ${EXE} "${ORB_SLAM_WS}/Vocabulary/ORBvoc.txt" "${ORB_SLAM_WS}/Examples/Stereo-Inertial/VECtor.yaml"  ${DATASET_PATH}/${SCENE}  "${DATASET_PATH}/${SCENE}/timeStamp.txt" ${SCENE}

    sleep 10
done


echo "Result: ${RESULT_PATH}"
cd $CURENT_DIR
```