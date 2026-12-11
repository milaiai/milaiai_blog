+++
categories = [
    "SLAM",
]
author = "milaiai"
title = "SLAM与GPS间坐标转换与对齐"
date = "2026-01-01"
description = "SLAM与GPS间坐标转换"
draft = "false"
image = "https://www.mathworks.com/help/map/enu_system.png"
tags = [
    "SLAM",
    "Algorithm",
]
archives = ["2026/01"]
+++

# VIO坐标系转GPS NEU坐标系

## Intro

- SLAM/VIO的输出一般是基于IMU或相机坐标系的，机器人或车子在启动的时候初始化vio成功后的坐标系为vio的世界坐标系原点
- Chalenges

GPS是知道正北方向的，然而VIO是个局部坐标系，并不知道自己所处的方位，在自驾导航场景中，需要知道VIO的初始坐标系与GPS NEU坐标系之间的变换关系

- The east north up (ENU) local tangent plane
  ![alt text](image.png)

- ECEF coordinate
  
  The Earth-centered, Earth-fixed coordinate system (acronym ECEF), also known as the geocentric coordinate system, is a cartesian spatial reference system that represents locations in the vicinity of the Earth (including its surface, interior, atmosphere, and surrounding outer space) as X, Y, and Z measurements from its center of mass.
  
  ![alt text](image-1.png)

- Universal Transverse Mercator (UTM) 

## 数据准备

- SLAM 6DOF数据，我们一般使用TUM格式来存储vio 6DOF位姿
  
  ```sh
  TUM: timestamp tx ty tz qx qy qz qw
  eg: 1537.675691840 -78.198647 0.419892 -629.509399 -0.008096 -0.078117 -0.022745 0.996652
  ```
  
    每一帧都左乘第一帧的逆矩阵，把第一帧作为原点。

- 读取TUM格式数据

```matlab
vio_data_raw = importdata("tum.csv");

% 提取位置和姿态数据
vio_ts = vio_data_raw(:,1);
vio_p = vio_data_raw(:,2:4);
vio_q = vio_data_raw(:,5:8);

num_points = length(vio_ts);
slam_traj = repmat([0, 0, 0], num_points, 1); % [tx, ty, tz]

for i = 1 : length(vio_ts)
    pi = vio_p(i,:);
    qi = vio_q(i,:);
    Ri = quat2rotm(qi);
    Tvc = [Ri, pi';
            0 0 0 1];
    if i == 1
        Tvc_first = Tvc;
    end

    Tvc = Tvc_first^(-1) * Tvc;
    slam_traj(i, :) = Tvc(1:3, 4)';
end
```

- GPS的输出是经纬度等信息

```sh
Timestamp， Latitude, Longitude, Altitude, Speed, Bearing
```

- GPS经维度转NEU

```matlab
gnss_data = importdata("gnss.txt");
gps_ts = gnss_data(:, 1); % 注意：时间戳应为数值
latitude = gnss_data(:, 2);
longitude = gnss_data(:, 3);
altitude = gnss_data(:, 4);
speed = gnss_data(:, 5);
bearing = gnss_data(:, 6);

gps_traj = repmat([0, 0, 0, 0, 0 0], length(gps_ts), 1); % [timestampt, tx, ty, tz, speed, bearing]

% 将经纬高(LLA)转换为以第一个点为原点的ENU坐标系
lla0 = [latitude(1), longitude(1), altitude(1)];  % 原点LLA坐标

for i = 1:length(latitude)
    lla = [latitude(i), longitude(i), altitude(i)];
    xyzENU  = lla2enu(lla, lla0, 'ellipsoid');
    gps_traj(i, :) = [gps_ts(i)*1e-9, xyzENU, speed(i), bearing(i) ];
end
```

- 时间戳对齐

```matlab
function [matched_a, matched_b] = alignAndMatchTrajectories(traj_a, traj_b, time_tol)
    % 通用时间戳匹配函数
    % 输入:
    %   traj_a - 第一个轨迹数据，第一列为时间戳，其余列为任意数据
    %   traj_b - 第二个轨迹数据，第一列为时间戳，其余列为任意数据
    %   time_tol - 时间戳匹配容差
    % 输出:
    %   matched_a - 匹配后的第一个轨迹
    %   matched_b - 匹配后的第二个轨迹

    % 确保输入是矩阵
    if ~ismatrix(traj_a) || ~ismatrix(traj_b)
        error('输入轨迹必须是矩阵形式');
    end

    % 提取时间戳列
    timestamps_a = traj_a(:,1);
    timestamps_b = traj_b(:,1);

    % 找到两个轨迹的时间戳公共部分
    min_time = max(min(timestamps_a), min(timestamps_b));
    max_time = min(max(timestamps_a), max(timestamps_b));

    % 提取公共时间段的轨迹
    idx_a = find(timestamps_a >= min_time & timestamps_a <= max_time);
    idx_b = find(timestamps_b >= min_time & timestamps_b <= max_time);

    aligned_traj_a = traj_a(idx_a, :);
    aligned_traj_b = traj_b(idx_b, :);

    % 匹配时间戳
    matched_idx_a = [];
    matched_idx_b = [];

    aligned_timestamps_a = aligned_traj_a(:,1);
    aligned_timestamps_b = aligned_traj_b(:,1);

    for i = 1:length(aligned_timestamps_a)
        [min_diff, closest_idx] = min(abs(aligned_timestamps_b - aligned_timestamps_a(i)));
        % disp(min_diff);
        if min_diff < time_tol
            matched_idx_a = [matched_idx_a; i];
            matched_idx_b = [matched_idx_b; closest_idx];
        end
    end

    % 提取匹配后的轨迹
    matched_a = aligned_traj_a(matched_idx_a, :);
    matched_b = aligned_traj_b(matched_idx_b, :);
end
```

- 轨迹对齐

```matlab
%% 调用对齐函数
% [R_est, t_est] = umeyama_alignment(gps_traj, slam_traj);
[R_est, t_est, scale] = umeyama_alignment_fixed(gps_traj, slam_traj);
disp(R_est);
disp(t_est);
% 将SLAM轨迹转换到GPS坐标系
slam_aligned = (R_est * slam_traj' + t_est)';

function [R, t, s] = umeyama_alignment_fixed(p, q, estimate_scale)
    % p: GPS轨迹 (Nx3), q: SLAM轨迹 (Nx3)
    % estimate_scale: 是否估计尺度 (单目SLAM需要)
    if nargin < 3
        estimate_scale = false; % 默认不估计尺度
    end

    % 中心化
    p_mean = mean(p, 1);
    q_mean = mean(q, 1);
    p_centered = p - p_mean;
    q_centered = q - q_mean;

    % 计算协方差矩阵
    H = q_centered' * p_centered;

    % SVD分解
    [U, ~, V] = svd(H);

    % 计算旋转矩阵 (确保 det(R)=1)
    R = V * U';
    if det(R) < 0
        V(:, 3) = -V(:, 3); % 反射修正
        R = V * U';
    end

    % 估计尺度 (类似 procrustes 的缩放)
    if estimate_scale
        s = trace(p_centered' * (R * q_centered)') / trace(q_centered' * q_centered);
    else
        s = 1;
    end

    % 计算平移
    t = p_mean' - s * R * q_mean';
end
```

- 可视化对齐效果

```matlab
%% 3. 可视化对齐结果
figure;
hold on;
grid on;
axis equal;
xlabel('East (m)');
ylabel('North (m)');
zlabel('Up (m)');
title('Trajectory Alignment: GPS vs SLAM');

% 绘制GPS轨迹（蓝色）
plot3(gps_traj(:, 1), gps_traj(:, 2), gps_traj(:, 3), 'b-', 'LineWidth', 2, 'DisplayName', 'GPS (WG)');

% 绘制原始SLAM轨迹（红色）
plot3(slam_traj(:, 1), slam_traj(:, 2), slam_traj(:, 3), 'r-', 'LineWidth', 2, 'DisplayName', 'SLAM (WS)');

% 绘制对齐后的SLAM轨迹（绿色）
plot3(slam_aligned(:, 1), slam_aligned(:, 2), slam_aligned(:, 3), 'g--', 'LineWidth', 2, 'DisplayName', 'SLAM Aligned');

% view(0, 0, -1);
legend('show');
view(3);
```

![alt text](image-4.png)

- 计算对齐误差

```matlab
error = sqrt(sum((gps_traj - slam_aligned).^2, 2));
mean_error = mean(error);
fprintf('Mean Alignment Error: %.4f m\n', mean_error);
```

---

## CPP算法描述

- 使用Cmake工程，使用Eigen库,使用C++11，Cmake中开启GDB调试
- 新建一个类gps_vio，类的数据成员有
  
  ```cpp
  Tvf; // TUM轨迹第一帧的6DOF pose: T = [R, t]
  Tgv; // VIO到GPS ENU间的变换矩阵
  Tvc; // 当前VIO输出的6DOF
  Tgc; // 在GPS ENU坐标系下的位姿
  gps_first; //存储第一条GPS数据
  ```
- 数据预处理

```cpp
// read vio and gps data
vio_data_raw = read_vio_tum_csv(slam_tum_csv); //读取csv文件 slam_tum_csv: timestamp tx ty tz qx qy qz qw
vio_data_raw = read_vio_tum_array(Tvc[]); // 实时的VIO数据会保存在Tvc[]数组中 Tvc = [Rvc, tvc]， Tvc是当前VIO的6DOF

vio_data = init_vio_traj(vio_data_raw); // 每一帧都乘以第一帧Tvf的逆

gps_data_raw = read_gps_txt(gps_traj_txt); //gps_traj_txt: Timestamp， Latitude, Longitude, Altitude, Speed, Bearing

// 将GPS经纬度转为ENU坐标
gps_data = gps2enu(gps_data_frame);  // 将一帧GPS数据转为ENU
gps_data = gps2enu_batch(gps_data_raw) // output:  [timestampt, tx, ty, tz, speed, bearing]，第一帧GPS数据作为参考点

// 时间戳对齐
（matched_vio_data, matched_gps_data） = align_timestampt(vio_data, gps_data, time_diff = 1e-2， min_num = 100); // 与上面的alignAndMatchTrajectories相似，以gps数据的频率来从vio数据中找相似的时间戳,找到min_num个就返回匹配的轨迹

// 用csv格式保存匹配后的轨迹,用作输出调试
void save_matched_gps_csv(matched_gps_data, gps_csv_file);
void save_vio_tum_csv(matched_vio_data, vio_csv_file);
```

- 轨迹匹配
  
  ```cpp
  gps_traj = matched_gps_data.position; // x, y,z
  slam_traj = matched_vio_data.position; // x, y, z
  (R, t, s) = umeyama_alignment(gps_traj, slam_traj); // umeyama_alignment_fixed
  ```

// 计算align后的SLAM轨迹
slam_traj_aligned = calculate_vio_aligned_traj(slam_traj, Rgv, tgv ,s ); //slam_traj_aligned = Rgv * slam_traj + tgv;
void vio_2_gps_transform(Rgv, tgv, s, Tgv); //构建VIO与GPS间的变换矩阵Tgv

//把VIO的每一帧的原始数据都变换到ENU坐标系
void vio_2_gps(Tvc, Tgv, Tgc);

```
- main.cpp测试
```

读取VIO csv文件，对VIO数据进行预处理
读取GPS txt文件
将GPS转成ENU
时间戳匹配
轨迹对齐，计算变化矩阵
保存变换后的vio轨迹与gps ENU轨迹进行比较

```

```
