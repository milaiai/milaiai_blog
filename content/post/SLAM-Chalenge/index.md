+++
categories = [
    "SLAM",
]
author = "milaiai"
title = "第五届CSIG图像图形技术挑战赛-视觉惯性SLAM竞赛"
date = "2026-01-01"
description = "ChinaSLAM 2024-VI SLAM"
tags = [
    "SLAM",
]
archives = ["2026/01"]
draft = false
image = "/post/slam-chalenge/image-20240719152425490.png"
+++

![](http://zjucvg.net/eval-vislam/img/chinaslam24/device_setup.png)

# 2024 第五届全国SLAM技术论坛-视觉惯性SLAM竞赛启动报名

- 目的与意义: 

视觉惯性SLAM是最常用的SLAM技术之一，目前基本理论已较为成熟，然而当面向实际应用时，仍面临着诸多挑战。一方面，随着应用场景不断扩大，如何在大尺度复杂场景实现精准、鲁棒的定位跟踪，仍是一个亟待解决的难题；另一方面，目前多数方法只适用于传感器质量较好的高端设备，而部署至中低端设备时表现欠佳。为此，今年我们推出一个数据集，包含不同尺度的场景，以及高、中、低端不同手机采集的视觉惯性数据。基于该数据集，我们将从跟踪精度、初始化质量、跟踪成功率、跟踪鲁棒性和计算效率方面对提交的SLAM系统的整体性能进行评价。

- 比赛网址： http://www.zjucvg.net/eval-vislam/ChinaSLAM24/overview.html

- [第五届全国SLAM技术论坛：大模型与SLAM2.0 转载](https://blog.csdn.net/Yong_Qi2015/article/details/140310580)， https://conf.csig.org.cn/6468/202406/44610.html

- [第五届CSIG图像图形技术挑战赛-视觉惯性SLAM竞赛启动报名](https://www.csig.org.cn/21/202406/51933.html)

- 初赛结果提交：2024/6/20——2024/7/5

## Baseline Selection

| Methods               | Pros                       | Cons                                                 |
| --------------------- | -------------------------- | ---------------------------------------------------- |
| ORB-SLAM3             | global map, loop closure   | initialization problem                               |
| Droid SLAM + IMU      | high accuray, can pretrain | frequency is slow, about 10hz                        |
| Vins-Mono/Vins-Fusion | high frequency             | no global map， accmulate drift error for large scean |

![](image-20240719152425490.png)

![](image-20240719111549294.png)

## Chalenges

- 数据采集：使用多个相机，内外参，相机频率，IMU频率均不相同

![image-20240719140511158](image-20240719140511158.png)

![image-20240719151216441](image-20240719151216441.png)

- 少量运动物体，人
- 灯光，反光
- 大场景, 大场景容易累积误差
- 闭环较少，且难检测, 最后一个闭环由于Drift过大无法利用, 中途的闭环由于视角差异较大，不易检测，即使检测到候选帧，也不易通过几何验证约束

![image-20240719142819947](image-20240719142819947.png)

## Parameters Optimization

- 相机内外参
- IMU noise
- Exposure time
- Time offset between camera and IMU
- Vins Mono: optimization windowsize
- Vins Mono: loop closure parames

## Loop Closure Optimization

Vins中VIO并没有实时利用Pose Graph闭环进行位姿修正。我们进行了实时位姿校正，T1为闭环线程位姿，T2为实时VIO位姿。假设vio的轨迹与闭环修正后的后的轨迹处在两个不同的世界坐标系。现计算这两个世界坐标系之间的相对位姿：

$$
\begin{align}
T_{cw2} =& T_{cw1} T_{w1 w2}  \\\
T_{w1 w2}=& T_{w1c}T_{cw2} \\\
=& \left[
 \begin{matrix}
   R_1 & t_1 \\\
   0 & 1 
  \end{matrix}
  \right] 
\left[
 \begin{matrix}
   R_2 & t_2 \\\
   0 & 1 
  \end{matrix}
  \right]^{-1} \\\
=& \left[
 \begin{matrix}
   R_1 & t_1 \\\
   0 & 1 
  \end{matrix}
  \right] 
\left[
 \begin{matrix}
   R_2^{-1} & -R_2^Tt_2 \\\
   0 & 1 
  \end{matrix}
  \right]^{-1} \\\
=& \left[
 \begin{matrix}
   R_1R_2^{-1} & -R_1R_2^Tt_2 + t_1 \\\
   0 & 1 
  \end{matrix}
  \right] 
\end{align}
$$

对VIO轨迹进行闭环修正：

$$
T_{w1c} = T_{cw2}T_{w2 w1}
$$

## Summary

- 这次参加的非常匆忙。其它队伍有的是把他们公司的产品或研究室研究的算法直接拿过来参赛，我们是匆忙开发的，这是我们的劣势. 下次如果参加的话应该要提前准备。

- 时间统计方法的差异：
  
  - Vins-mono时间统计，用此方法统计出的频率大约 >=30fps
  
  ![image-20240719113244474](image-20240719113244474.png)
  
  - 比赛时使用的统计方法，使用ros::WallTime(), 用此方法计算出的频率 <30fps, 在25fps左右
  
  ```sh
  timestamp[i] t_pose   #where  t_pose denotes the system time 
  
  771975.103414039 18375.051161231
  771975.136746382 18375.078318448
  ```

## References
