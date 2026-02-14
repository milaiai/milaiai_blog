+++
author = "Yubao"
title = "VINS FUSION"
date = "2025-07-01"
description = "VINS Fusion"
draft = "false"
image = "img/vins-fusion.jpg"
tags = [
    "VIO",
]
archives = ["2025/01"]

+++

# Introduction

VINS-Fusion 是继 VINS-Mono 和 VINS-Mobile（单目视觉惯导 SLAM 方案）后，香港科技大学沈劭劼老师开源的双目视觉惯导 SLAM 方案，VINS-Fusion 是一种基于优化的多传感器状态估计器，可实现自主应用（无人机，汽车和 AR / VR）的精确自定位。 VINS-Fusion 是 VINS-Mono 的扩展，支持多种视觉惯性传感器类型（单目摄像机+ IMU，双目摄像机+ IMU，甚至仅限双目摄像机）。开源项目组还展示了将 VINS 与 GPS 融合的模组示例。

# Build VINS-Fusion

- Get project
  
  ```sh
  git clone https://github.com/yubaoliu/VINS-Fusion -b dev
  ```

- Ubuntu 16

- ROS

- OpenCV 3.x
  
  ```sh
  set(OpenCV_DIR "/home/yubao/Software/install/opencv_3.3.1/share/OpenCV")
  or
  export OpenCV_DIR="/home/yubao/Software/install/opencv_3.3.1/share/OpenCV"
  ```

- compile
  
  ```sh
  cd ROS_PROJECT_DIR
  catkin_make
  ```

## Loop Closure

- pose_buf: /vins_estimator/keyframe_pose KF位姿
- point_buf: KF对应地图点

## OKVIS vs VINS

**系统级别上：**

VINS 具有自动初始化，在线外参标定，重定位，闭环检测，以及全局位姿图优化功能。OKVIS 不支持重定位，也没有闭环检测或校正方案。 VINS 相比 OKVIS 有更加完善和鲁棒的初始化以及闭环检测过程。

**CPU 使用率：**

在 OKVIS 和 VINS-MONO 之间，OKVIS 拥有更多的 CPU 使用率，主要是因为它使用 Harris 角点检测和 BRISK 特征点检测进行时间和立体匹配。

VINS 相较 OKVIS 方案搭建很快，CPU 占用率低，更适合朋友们快速上手。

## Problems

### 编译错误

修改这些变量，之前使用的是C语言版本的API，并没有包含相应的头文件，所以报措。理论上加入相应的C版本的头文件是可以通过的，但是这是API已经不再使用，建议直接改成新的。

- CV_LOAD_IMAGE_GRAYSCALE -> cv::IMREAD_GRAYSCALE
- CV_GRAY2RGB -> cv::COLOR_RGB2GRAY
- CV_FONT_HERSHEY_SIMPLEX -> cv::FONT_HERSHEY_SIMPLEX

### 运行错误

Segment fault.

```sh
[ INFO] [1650104763.260207805]: reading paramerter of camera /home/yubao/catkin_ws/src/VINS-Fusion/config/euroc/cam0_mei.yaml
double free or corruption (out)
```

调用顺序
rosNodeTest.cpp:

```cpp
estimator.setParameter();
//->
featureTracker.readIntrinsicParameter(CAM_NAMES);
//->
camodocal::CameraPtr camera = CameraFactory::instance()->generateCameraFromYamlFile(calib_file[i]);
//->
cv::FileStorage fs( filename, cv::FileStorage::READ );
```

Refer this error: https://github.com/HKUST-Aerial-Robotics/VINS-Fusion/issues/106

这个问题我最终没有解决，错误原因应该是我使用的OpenCV是3.x，但是ROS noetic使用的OpenCV是4.x, ubuntu 20系统中的OpenCV也是4.x. 很可能是因为OpenCV版本冲突。

最终，放弃本机编译，决定使用docker,一劳永逸。

# GPS Constraint

- inputGPS
  
  ```cpp
    void GlobalOptimization::inputGPS(double t, double latitude, double longitude, double altitude, double posAccuracy)
  {
    double xyz[3];
    GPS2XYZ(latitude, longitude, altitude, xyz);
    vector<double> tmp{xyz[0], xyz[1], xyz[2], posAccuracy};
    //printf("new gps: t: %f x: %f y: %f z:%f \n", t, tmp[0], tmp[1], tmp[2]);
    GPSPositionMap[t] = tmp;
    newGPS = true;
  }
  ```

- gps factor

```cpp
//gps factor
double t = iterVIO->first;
iterGPS = GPSPositionMap.find(t);
if (iterGPS != GPSPositionMap.end())
{
    ceres::CostFunction* gps_function = TError::Create(iterGPS->second[0], iterGPS->second[1], 
                                                       iterGPS->second[2], iterGPS->second[3]);
    //printf("inverse weight %f \n", iterGPS->second[3]);
    problem.AddResidualBlock(gps_function, loss_function, t_array[i]);
}
```

- GlobalOptimization

```cpp
  void GlobalOptimization::inputOdom(double t, Eigen::Vector3d OdomP, Eigen::Quaterniond OdomQ)
  {
    mPoseMap.lock();
    vector<double> localPose{OdomP.x(), OdomP.y(), OdomP.z(), 
                             OdomQ.w(), OdomQ.x(), OdomQ.y(), OdomQ.z()};
    localPoseMap[t] = localPose;
    Eigen::Quaterniond globalQ;
    globalQ = WGPS_T_WVIO.block<3, 3>(0, 0) * OdomQ;
    Eigen::Vector3d globalP = WGPS_T_WVIO.block<3, 3>(0, 0) * OdomP + WGPS_T_WVIO.block<3, 1>(0, 3);
    vector<double> globalPose{globalP.x(), globalP.y(), globalP.z(),

                              globalQ.w(), globalQ.x(), globalQ.y(), globalQ.z()};

    globalPoseMap[t] = globalPose;
    lastP = globalP;
    lastQ = globalQ;

    mPoseMap.unlock();
  }
```

- globalPose

```cpp
//mPoseMap.lock();
iter = globalPoseMap.begin();
for (int i = 0; i < length; i++, iter++)
{
vector<double> globalPose{t_array[i][0], t_array[i][1], t_array[i][2],
                          q_array[i][0], q_array[i][1], q_array[i][2], q_array[i][3]};
iter->second = globalPose;
if(i == length - 1)
{
    Eigen::Matrix4d WVIO_T_body = Eigen::Matrix4d::Identity(); 
    Eigen::Matrix4d WGPS_T_body = Eigen::Matrix4d::Identity();
    double t = iter->first;
    WVIO_T_body.block<3, 3>(0, 0) = Eigen::Quaterniond(localPoseMap[t][3], localPoseMap[t][4], 
                                                       localPoseMap[t][5], localPoseMap[t][6]).toRotationMatrix();
    WVIO_T_body.block<3, 1>(0, 3) = Eigen::Vector3d(localPoseMap[t][0], localPoseMap[t][1], localPoseMap[t][2]);
    WGPS_T_body.block<3, 3>(0, 0) = Eigen::Quaterniond(globalPose[3], globalPose[4], 
                                                        globalPose[5], globalPose[6]).toRotationMatrix();
    WGPS_T_body.block<3, 1>(0, 3) = Eigen::Vector3d(globalPose[0], globalPose[1], globalPose[2]);
    WGPS_T_WVIO = WGPS_T_body * WVIO_T_body.inverse();
}
```

- globalPoseMap

```cpp
//mPoseMap.lock();
iter = globalPoseMap.begin();
for (int i = 0; i < length; i++, iter++)
{
vector<double> globalPose{t_array[i][0], t_array[i][1], t_array[i][2],
                          q_array[i][0], q_array[i][1], q_array[i][2], q_array[i][3]};
iter->second = globalPose;
if(i == length - 1)
{
    Eigen::Matrix4d WVIO_T_body = Eigen::Matrix4d::Identity(); 
    Eigen::Matrix4d WGPS_T_body = Eigen::Matrix4d::Identity();
    double t = iter->first;
    WVIO_T_body.block<3, 3>(0, 0) = Eigen::Quaterniond(localPoseMap[t][3], localPoseMap[t][4], 
                                                       localPoseMap[t][5], localPoseMap[t][6]).toRotationMatrix();
    WVIO_T_body.block<3, 1>(0, 3) = Eigen::Vector3d(localPoseMap[t][0], localPoseMap[t][1], localPoseMap[t][2]);
    WGPS_T_body.block<3, 3>(0, 0) = Eigen::Quaterniond(globalPose[3], globalPose[4], 
                                                        globalPose[5], globalPose[6]).toRotationMatrix();
    WGPS_T_body.block<3, 1>(0, 3) = Eigen::Vector3d(globalPose[0], globalPose[1], globalPose[2]);
    WGPS_T_WVIO = WGPS_T_body * WVIO_T_body.inverse();
}
```

- GPS2XYZ

```cpp
void GlobalOptimization::GPS2XYZ(double latitude, double longitude, double altitude, double* xyz) {
    if (!initGPS) {
        // 首次调用时，以当前GPS点为原点初始化局部坐标系
        geoConverter.Reset(latitude, longitude, altitude);
        initGPS = true;  // 标记初始化完成
    }
    // 将后续GPS点转换到以第一个点为原点的局部坐标系
    geoConverter.Forward(latitude, longitude, altitude, xyz[0], xyz[1], xyz[2]);
}
```

# References

- [Vins-Fusion安装记录](https://zhuanlan.zhihu.com/p/432167383)
- [彻底搞懂视觉-惯性SLAM：vins-fusion原理精讲与源码剖析-视觉传感器部分](https://www.bilibili.com/video/BV1YY41147k2)
- [一起快速上手 VINS-Fusion](https://zhuanlan.zhihu.com/p/62988961)
- [SLAM-VINS-MONO解析——前端]()[【SLAM】VINS-MONO解析——前端_vins-mono 发布的话题-CSDN博客](https://blog.csdn.net/iwanderu/article/details/104618993)
- [从VINS入门视觉惯性SLAM-bilibili](https://www.bilibili.com/video/BV1imCLBmEo1?spm_id_from=333.788.videopod.episodes&vd_source=f6aa186edd20e449545aecf6d36f2e08&p=2)
