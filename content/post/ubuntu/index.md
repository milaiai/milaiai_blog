---
categories: ["Tools"]
author: "milaiai"
title: "Ubuntu"
image: "/img/cover.jpg"
draft: true
date: 2024-01-28
description: "ubuntu"
tags: ["Linux"]
archives: ["2024/01"]
---

# Locate package

```sh
sudo updatedb
locate eigen3
```

# Source list

## Ubuntu 20.04

- 阿里云镜像源
  
  ```sh
  deb http://mirrors.aliyun.com/ubuntu/ focal main restricted universe multiverse
  deb-src http://mirrors.aliyun.com/ubuntu/ focal main restricted universe multiverse
  deb http://mirrors.aliyun.com/ubuntu/ focal-security main restricted universe multiverse
  deb-src http://mirrors.aliyun.com/ubuntu/ focal-security main restricted universe multiverse
  deb http://mirrors.aliyun.com/ubuntu/ focal-updates main restricted universe multiverse
  deb-src http://mirrors.aliyun.com/ubuntu/ focal-updates main restricted universe multiverse
  deb http://mirrors.aliyun.com/ubuntu/ focal-proposed main restricted universe multiverse
  deb-src http://mirrors.aliyun.com/ubuntu/ focal-proposed main restricted universe multiverse
  deb http://mirrors.aliyun.com/ubuntu/ focal-backports main restricted universe multiverse
  deb-src http://mirrors.aliyun.com/ubuntu/ focal-backports main restricted universe multiverse
  ```

- 清华大学镜像源
  
  ```sh
  deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ focal main restricted universe multiverse
  # deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ focal main restricted universe multiverse
  deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ focal-updates main restricted universe multiverse
  # deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ focal-updates main restricted universe multiverse
  deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ focal-backports main restricted universe multiverse
  # deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ focal-backports main restricted universe multiverse
  deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ focal-security main restricted universe multiverse
  # deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ focal-security main restricted universe multiverse
  # deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ focal-proposed main restricted universe multiverse
  # deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ focal-proposed main restricted universe multiverse
  ```

- 网易镜像源
  
  ```sh
  deb http://mirrors.163.com/ubuntu/ focal main restricted universe multiverse
  deb http://mirrors.163.com/ubuntu/ focal-security main restricted universe multiverse
  deb http://mirrors.163.com/ubuntu/ focal-updates main restricted universe multiverse
  deb http://mirrors.163.com/ubuntu/ focal-proposed main restricted universe multiverse
  deb http://mirrors.163.com/ubuntu/ focal-backports main restricted universe multiverse
  deb-src http://mirrors.163.com/ubuntu/ focal main restricted universe multiverse
  deb-src http://mirrors.163.com/ubuntu/ focal-security main restricted universe multiverse
  deb-src http://mirrors.163.com/ubuntu/ focal-updates main restricted universe multiverse
  deb-src http://mirrors.163.com/ubuntu/ focal-proposed main restricted universe multiverse
  deb-src http://mirrors.163.com/ubuntu/ focal-backports main restricted universe multiverse
  ```

- 中科大镜像源
  
  ```sh
  deb https://mirrors.ustc.edu.cn/ubuntu/ focal main restricted universe multiverse
  deb-src https://mirrors.ustc.edu.cn/ubuntu/ focal main restricted universe multiverse
  deb https://mirrors.ustc.edu.cn/ubuntu/ focal-updates main restricted universe multiverse
  deb-src https://mirrors.ustc.edu.cn/ubuntu/ focal-updates main restricted universe multiverse
  deb https://mirrors.ustc.edu.cn/ubuntu/ focal-backports main restricted universe multiverse
  deb-src https://mirrors.ustc.edu.cn/ubuntu/ focal-backports main restricted universe multiverse
  deb https://mirrors.ustc.edu.cn/ubuntu/ focal-security main restricted universe multiverse
  deb-src https://mirrors.ustc.edu.cn/ubuntu/ focal-security main restricted universe multiverse
  deb https://mirrors.ustc.edu.cn/ubuntu/ focal-proposed main restricted universe multiverse
  deb-src https://mirrors.ustc.edu.cn/ubuntu/ focal-proposed main restricted universe multiverse
  ```

# Xterm

## Copy and Paste

XTerm 内复制贴上
用鼠标选取想复制的内文，按 shift + insert (Ins) 即可在 XTerm 的里面贴上想复制的文字。

XTerm 外复制
如果要把 XTerm 内的文字复制出来就有点麻烦了。

先打开 ~/.Xresources ( 或是建立一个 )，内文输入如下

```sh
XTerm*selectToClipboard: true
```

接着打开 terminal 执行以下指令

```sh
xrdb -merge ~/.Xresources
```

再重新打开 XTerm 即可使用 ctrl + c 复制文字到外面了

# Issue

## 触摸版驱动问题

- 临时措施

```shell
# 卸载 ELAN 触摸板驱动模块
sudo modprobe -r elan_i2c
# 等待 2 秒
sleep 2
# 重新加载
sudo modprobe elan_i2c
```

- 永久方案

创建 systemd 服务（推荐）

创建一个 systemd 服务，在系统启动完成后自动重新加载 `elan_i2c` 驱动。

创建服务文件：
   
   ```sh
   sudo nano /etc/systemd/system/elan-touchpad-fix.service
   ```

   
 ```
   [Unit]
   Description=Reload ELAN I2C touchpad driver
   After=multi-user.target
   [Service]
   Type=oneshot
   ExecStart=/sbin/modprobe -r elan_i2c
   ExecStartPost=/bin/sleep 2
   ExecStartPost=/sbin/modprobe elan_i2c
   RemainAfterExit=yes
   [Install]
   WantedBy=multi-user.target
   ```
 
```sh
sudo systemctl daemon-reload
sudo systemctl enable elan-touchpad-fix.service
sudo systemctl start elan-touchpad-fix.service
```