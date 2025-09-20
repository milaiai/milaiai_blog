+++
author = "Yubao"
title = "ROS"
date = "2024-12-10"
description = "ROS Installation"
image = "img/cover.jpg"
tags = [
    "ROS",
]
archives = ["2024/12"]
draft = true
+++

# Installation

- http://wiki.ros.org/noetic/Installation/Ubuntu

```sh
sudo sh -c 'echo "deb http://packages.ros.org/ros/ubuntu $(lsb_release -sc) main" > /etc/apt/sources.list.d/ros-latest.list'

curl -O https://raw.githubusercontent.com/ros/rosdistro/master/ros.asc

sudo apt-key add ros.asc

sudo apt update
sudo apt install ros-noetic-desktop-full



source /opt/ros/noetic/setup.zsh
echo "source /opt/ros/noetic/setup.zsh" >> ~/.zshrc
source ~/.zshrc


sudo apt install python3-rosdep python3-rosinstall python3-rosinstall-generator python3-wstool build-essential

sudo apt install python3-rosdep

sudo rosdep init
rosdep update
```

# VSCode

- Compile

```sh
catkin_make -DCMAKE_EXPORT_COMPILE_COMMANDS=YES
```

- CMakeLists.txt

```sh
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
```

- c_cpp_properties.json

```yaml
{
  "configurations": [
    {
      "name": "linux-gcc-x64",
      "includePath": [
        "${workspaceFolder}/**",
        "/opt/ros/noetic/include"
      ],
      "compilerPath": "/usr/bin/gcc",
      "cStandard": "${default}",
      "cppStandard": "${default}",
      "intelliSenseMode": "linux-gcc-x64",
      "compileCommands": "${workspaceFolder}/build/compile_commands.json",
      "compilerArgs": [
        ""
      ]
    }
  ],
  "version": 4
}
```

- json

```json
{
    "version": "0.2.0",
    "configurations": [
      {
          "name": "ROS: Launch my file",
          "request": "launch",
          "target": "<full path to your launch.py or launch file>",
          "launch": ["rviz", "gz", "gzserver", "gzclient"],
          "type": "ros"
      }
    ]
}  
```

- https://marketplace.visualstudio.com/items?itemName=ms-iot.vscode-ros

# Args & params

```xml
<launch>
  <node pkg="my_package" type="my_node" name="node_instance" args="-arg1 -arg2" />
</launch>

<launch>
   <arg name="my_args"/>
   <node pkg="my_package" type="my_node" name="node_instance" args="$(arg my_args)"/>
</launch>

> roslaunch my_launch.launch my_args:="-arg1 -arg2"

<rosparam file="$(find 2dnav_pr2)/config/costmap_common_params.yaml" command="load" ns="local_costmap" />
```

# Remap

```xml
<remap from="/turtlebot/cmd_vel" to="/cmd_vel"/>
```

# References

- [vscode使用compile_commands.json配置includePath环境](https://blog.csdn.net/qq_37868450/article/details/105013325)

# Error

##  ros-noetic-desktop-full

```sh
$ sudo apt  install ros-noetic-desktop-full
Reading package lists... Done
Building dependency tree
Reading state information... Done
Some packages could not be installed. This may mean that you have
requested an impossible situation or if you are using the unstable
distribution that some required packages have not yet been created
or been moved out of Incoming.
The following information may help to resolve the situation:

The following packages have unmet dependencies:
 ros-noetic-desktop-full : Depends: ros-noetic-simulators but it is not going to be installed
                           Depends: ros-noetic-urdf-sim-tutorial but it is not going to be installed
E: Unable to correct problems, you have held broken packages.
```

- rosdep init

```sh
>sudo rosdep init
[proxychains] config file found: /etc/proxychains.conf
[proxychains] preloading /usr/lib/x86_64-linux-gnu/libproxychains.so.4
ERROR: cannot download default sources list from:
https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/sources.list.d/20-default.list
Website may be down.
```
- rosdep update

# Common Questions

- usb_cam

Q:

```shell
WARNING: package "usb_cam" should not depend on metapackage "image_transport_plugins" but on its packages instead
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~  traversing 3 packages in topological order:
-- ~~  - test_pkg
-- ~~  - learning_topic
-- ~~  - usb_cam (plain cmake)
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
CMake Error at /opt/ros/melodic/share/catkin/cmake/catkin_workspace.cmake:100 (message):
  This workspace contains non-catkin packages in it, and catkin cannot build
  a non-homogeneous workspace without isolation.  Try the
  'catkin_make_isolated' command instead.
Call Stack (most recent call first):
  CMakeLists.txt:67 (catkin_workspace)


-- Configuring incomplete, errors occurred!
Makefile:534: recipe for target 'cmake_check_build_system' failed
make: *** [cmake_check_build_system] Error 1
Invoking "make cmake_check_build_system" failed
```

A:

删除usb_cam文件下的**package.xml**

- rosdep update

Error Message:

```sh
Warning: running 'rosdep update' as root is not recommended.
  You should run 'sudo rosdep fix-permissions' and invoke 'rosdep update' again without sudo.
  ERROR: error loading sources list:
          ('The read operation timed out',)
          reading in sources list data from /etc/ros/rosdep/sources.list.d
          Hit https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/osx-homebrew.yaml
          Hit https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/base.yaml
          Hit https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/python.yaml
          Hit https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/ruby.yaml
          Hit https://raw.githubusercontent.com/ros/rosdistro/master/releases/fuerte.yaml
          Query rosdistro index https://raw.githubusercontent.com/ros/rosdistro/master/index-v4.yaml
          Skip end-of-life distro "ardent"
          Skip end-of-life distro "bouncy"
          Skip end-of-life distro "crystal"
          Skip end-of-life distro "dashing"
          Skip end-of-life distro "eloquent"
          Add distro "foxy"
          ERROR: Service 'rdsslam' failed to build: The command '/bin/sh -c rosdep update' returned a non-zero code: 1
```
Proxy problem

# References

- [rosdep update 超时失败2021最新解决方法](https://blog.csdn.net/Kenny_GuanHua/article/details/116845781)

