+++
author = "Yubao"
title = "Kalibr"
date = "2025-07-01"
description = "Kalibr"
draft = false
tags = [
    "SLAM",
    "Tools",
]
categories = [
    "SLAM",
]
image = "https://miro.medium.com/v2/resize:fit:640/format:webp/1*omcQAER9HC4j3okaAcuzEQ.png"
+++

# Calibration

- Prepare Data
  - Data Format
    ```sh
    +-- dataset-dir
        +-- cam0
        │   +-- 1385030208726607500.png
        │   +--      ...
        │   \-- 1385030212176607500.png
        +-- cam1
        │   +-- 1385030208726607500.png
        │   +--      ...
        │   \-- 1385030212176607500.png
        \-- imu0.csv
    ```

    - imu0.csv

    ```sh
    timestamp,omega_x,omega_y,omega_z,alpha_x,alpha_y,alpha_z
    1385030208736607488,0.5,-0.2,-0.1,8.1,-1.9,-3.3
     ...
    1386030208736607488,0.5,-0.1,-0.1,8.1,-1.9,-3.3
    ```

- Create bag file using [bagcreater](https://github.com/ethz-asl/kalibr/wiki/bag-format#bagcreater)

```sh
kalibr_bagcreater --folder dataset-dir/. --output-bag awsome.bag

eg.:
/catkin_ws/src/kalibr/aslam_offline_calibration/kalibr/python# python3 kalibr_bagcreater  --folder /data/calib/ --output-bag /data/awsom
e.bag


> rosbag info ./awsome.bag
path:        ./awsome.bag
version:     2.0
duration:    1:22s (82s)
start:       Jan 03 1970 12:42:24.95 (189744.95)
end:         Jan 03 1970 12:43:47.69 (189827.69)
size:        1.9 GB
messages:    89701
compression: none [2514/2514 chunks]
types:       sensor_msgs/Image [060021388200f6f0f447d0fcd9c64743]
             sensor_msgs/Imu   [6a62c6daae103f4ff57a132d6f95cec2]
topics:      /cam0/image_raw    2474 msgs    : sensor_msgs/Image
             /cam1/image_raw    2474 msgs    : sensor_msgs/Image
             /imu0             84753 msgs    : sensor_msgs/Imu
```


- Build

```
cd ~/kalibr_workspace/
catkin build -DCMAKE_BUILD_TYPE=Release -j4
```

- Camblate Steoreo

```sh
rosrun  kalibr kalibr_calibrate_cameras  --models pinhole-equi pinhole-equi --topics /cam0/image_raw /cam1/image_raw --bag  /data/calib/awsome.bag  --target /data/calib/aprilgrid.yaml
```

- Cambalte IMU

```sh
rosrun  kalibr kalibr_calibrate_imu_camera --cam /data/calib/awsome-camchain.yaml  --target /data/calib/aprilgrid.yaml  --imu /data/calib/imu.yaml --bag  /data/calib/awsome.bag   --bag-from-to 5 45
```

# Useful
- [bagextractor](https://github.com/ethz-asl/kalibr/wiki/bag-format#bagextractor)

```sh
kalibr_bagextractor --image-topics /cam0/image_raw /cam1/image_raw --imu-topics /imu0 --output-folder dataset-dir --bag awsome.bag
```

- Topics

```sh
In the example above the data would be written to the following topics:

/cam0/image_raw
/cam1/image_raw
/imu0
```

- View images

```sh
rosrun image_view image_view image:=/cam0/image_raw &
rosrun image_view image_view image:=/cam1/image_raw &
```

- aprilgrid.yaml

```sh
target_type: 'aprilgrid' #gridtype
tagCols: 6               #number of apriltags
tagRows: 6               #number of apriltags
tagSize: 0.088           #size of apriltag, edge to edge [m]
tagSpacing: 0.3          #ratio of space between tags to tagSize
                         #example: tagSize=2m, spacing=0.5m --> tagSpacing=0.25[-]
```

- imu.yaml

```sh
#Accelerometers
accelerometer_noise_density: 1.86e-03   #Noise density (continuous-time)
accelerometer_random_walk:   4.33e-04   #Bias random walk

#Gyroscopes
gyroscope_noise_density:     1.87e-04   #Noise density (continuous-time)
gyroscope_random_walk:       2.66e-05   #Bias random walk

rostopic:                    /imu0      #the IMU ROS topic
update_rate:                 1000.0      #Hz (for discretization of the values above)
```



