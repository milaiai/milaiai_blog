+++
author = "milaiai"
title = "Tools"
date = "2024-08-01"
description = "VirtualBox"
tags = [
    "Tools",
    "GPU",
]
categories = [
    "Tools",
]
series = ["series_tool"]
aliases = ["aliases_tool"]
draft = true
+++

# Overview

# Setting

- ubuntu 22.04

- Virtual Box 7.0 高版本的可能会有兼容问题

## Install Windows

- Input win 10 product key: **8KGVN-PYBYG-RR3DV-HYJ8F-W8F9G**

## 激活

```text
irm https://get.activated.win | iex
```

## Android Studio

- Device manager

```sh
Android SDK is up to date.
Running Android Emulator hypervisor driver installer
Unable to run Android Emulator hypervisor driver installer: Cannot start a process, the working directory 'C:\Users\vboxuser\AppData\Local\Android\Sdk\extras\google\Android_Emulator_Hypervisor_Driver' does not exist
Done
```

# 3D Acceleration

## config

- 显存大小：拉到最大 128MB 或 256MB
- 启用 3D 加速（必须勾选
- CPU 数量：建议设为 4 - 6 核
- 执行上限：保持 100% 即可
- 保持勾选 Enable PAE/NX
- 芯片组：保持 PIIX3 或改为 ICH9
- TPM：保持 None
- 保持勾选 I/O APIC
- 配置改好后开机，必须重装 VirtualBox 增强功能
- WebGL： 
  https://get.webgl.org/

## Chrome 强制解锁（绕过系统禁用）

重启后如果打开 chrome://gpu 还是红色禁用，做这最后一步：
右键点击 Chrome 快捷方式 → 属性。
在 “目标” 一栏的最后面添加参数（注意前面有空格）：
--ignore-gpu-blocklist --enable-webgl
重启 Chrome。

- 验证成功标准

再次访问 `chrome://gpu`，以下项目必须变为 **Enabled**：

**OpenGL**

**WebGL**

**Canvas**

**Compositing**
