+++
author = "Yubao"
title = "Hxagon"
date = "2025-07-01"
description = "Hxagon"
tags = [
    "Hxagon", "Arm",
]
categories = [
    "Arm",
]
image = "https://pic1.zhimg.com/v2-34824d7d3d54a2070d77d3e38a4d8138_1440w.jpg"
+++

# Introduction
CPU和DSP之间的通信是通过中断共享内存完成的。由于CPU和DSP不共享缓存，因此需要对它们之间处理的所有缓冲区执行维护操作。这些过程至少需要几百微秒。根据系统时钟设置和启用的CPU睡眠模式，每次调用DSP的开销可能会延长到几毫秒。因此，最好将大型任务卸载到DSP上，而不是调用它来处理小型的琐碎任务。

与主机CPU相比，DSP通常以较低的时钟速度运行，但在指令级别提供了更多的并行机会。这使得DSP在功耗方面优于CPU。因此，最好将尽可能多的大型计算密集型任务移植到DSP上，以降低设备的整体功耗。

Hexagon DSP架构
优点：低功耗(功耗优于CPU)、高性能、并行能力强
缺点：开发难度高、教程资源有限、高通闭源资源可用命令有限

Stub files are for the application processor, while skel files are for the Hexagon processor.

#  Setup

## Install SDK

https://developer.qualcomm.com/software/hexagon-dsp-sdk/getting-started

```sh
qpm-cli --install HexagonSDK5.x  --config installConfig.json
qpm-cli --install HexagonSDK5x_Eclipse --config installConfig.json
```

installConfig.json:

```sh
Example 1:
{
"CustomInstallPath" : "/myTools/SDK/Hexagon",
"Addons" : ["HexagonSDK5x_FullNDK", "HexagonSDK5x_Eclipse"]
}
Example 2:
{
"CustomInstallPath" : "/myTools/SDK/Hexagon”
}
```



## Environment

Set environment variables to point to the SDK installation locations:
- HEXAGON_TOOLS_ROOT
- ANDROID_ROOT_DIR
```sh
export SDK_ROOT=/location/of/SDK
export  HEXAGON_TOOLS_ROOT=$HEXAGON_SDK_ROOT/tools/HEXAGON_Tools/8.3.07
export HEXAGON_SDK_ROOT=$SDK_ROOT/Hexagon_SDK/<sdk_rev>
export HL_HEXAGON_TOOLS=$HEXAGON_SDK_ROOT/tools/HEXAGON_Tools/<tools_rev>/
Tools
export HALIDE_ROOT=/location/of/HALIDE_Tools/<halide_rev>/Halide
HL_HEXAGON_TOOLS should point to the Tools directory of the Hexagon LLVM too
```


## Usage

source setup_sdk_env.source



The following configurations will be used:

- DSP used for offloading: cDSP

- HLOS exe destination: `/vendor/bin`

- HLOS lib destination: `/vendor/lib`

- cDSP lib destination: /vendor/lib/rfsa/dsp/sdk

  

# Dowload

- [Hexagon DSP SDK](https://developer.qualcomm.com/software/hexagon-dsp-sdk)
- [hexagon_sdk_lnx_3_5_installer_00006_1.zip](https://developer.qualcomm.com/qfile/68755/hexagon_sdk_lnx_3_5_installer_00006_1.zip)

- download: https://qualcomm.csdn.net/m/zone/qualcomm2016/resource

EMCV全称为EmbeddedComputer Vision Libra

# cDSP软件架构

![](image-20230203185522153.png)

# RPC
![](image-20230203185331817.png)

![](image-20230203190302522.png)


![](image-20230203190838335.png)

# abre

- DSP(Digital Signal Processing)就是数字信号处理芯片

- aDSP (application DSP), cDSP (compute DSP), mDSP (modem DSP) and

- SLPI (Sensors Low Power Island) 

- AMP(Asummetric Multiprocessing System) 异构多处理系统

- IPC(Inter Process Communication) 跨进程通信

- RPC(Remote Procedure Call) 远程过程调用
  PRC的工作方式就是“Client-Server”，比如CPU(客户端)去调用DSP(服务端)中的函数

- FastRPC: FastRPC框架允许用户透明地在应用程序和DSP处理器之间进行远程方法调用

- IDL(接口描述语言) 

  The Hexagon IDE supports library projects that use Interface Definition Language (IDL) to define their component interfaces.

- Hexagon是高通公司数字信号处理器(DSP)产品系列的品牌名称

- REST（Representational State Transfer) 表示层状态转移

- Qualcomm Hexagon Libraries (QHL) 

- QuRT is Qualcomm Real Time OS for Hexagon DSP processo

- TCM (tightly coupled memory) 

- Android Binary Interface(ABI)

- Linux Embedded [LE] devices

- QEMU (A generic and open source machine emulator and virtualizer)


# Resources
- [Hexagon DSP SDK简介与HVX扩展（1）介绍](https://blog.csdn.net/qq_41696458/article/details/112802584)
- [Hexagon DSP SDK简介与HVX扩展（2）编译](https://blog.csdn.net/qq_41696458/article/details/112831819#:~:text=%E4%B8%8B%E8%BD%BDhexagon%20dsp,sdk%EF%BC%88%E6%9C%89Linux%E5%92%8Cwindows%EF%BC%89%20%28ubuntu%E4%B8%8A%29%E4%B8%8B%E8%BD%BD%E4%B9%8B%E5%90%8E%E8%A7%A3%E5%8E%8B%E5%B0%B1%E6%98%AF%E4%B8%80%E4%B8%AA.bin%E6%89%A7%E8%A1%8C%E6%96%87%E4%BB%B6%EF%BC%8C%E6%89%A7%E8%A1%8C.%2Fqualcomm_hexagon_sdk_3_5_2_eval.bin%20%E8%BF%9B%E8%A1%8C%E5%AE%89%E8%A3%85%E3%80%82)
- [Qualcomm Hexagon SDK入门到精通（4)](http://ec.eepw.com.cn/center/shownews/userid/42326/id/161552)
- [Hexagon DSP FastRPC简介](https://blog.csdn.net/weixin_42112050/article/details/126102800)
- [Ubantu18.04系统安装Hexagon SDK教程](https://blog.csdn.net/weixin_42112050/article/details/126401802?spm=1001.2014.3001.5502)
- [Hexagon SDK安装过程指导  windows](https://blog.csdn.net/awangqm/article/details/50329501)
- [Qualcomm Hexagon DSP开发笔记 0x00](https://zhuanlan.zhihu.com/p/23476056)
- [Qualcomm Hexagon DSP开发笔记 0x02](https://zhuanlan.zhihu.com/p/23528059)
- [Windows 10下配置高通hexagon sdk环境](https://blog.csdn.net/u010658879/article/details/108003488)
- [Ubantu18.04系统安装Hexagon SDK教程](https://blog.csdn.net/weixin_42112050/article/details/126401802?spm=1001.2014.3001.5502)
- [编译Qualcomm的Hexagon exampls错误](https://www.cnblogs.com/willhua/p/12346972.html)
- [高通cDSP简单编程例子（实现查询高通cDSP使用率、签名），RK3588 npu使用率查询](https://www.cnblogs.com/Iflyinsky/p/16537756.html)
- [高通cDSP介绍汇总-CSDN](https://blog.csdn.net/u011086209/article/details/126946472)
- https://spaces.qualcomm.com/download-sdk/?lang=en
- https://docs.spaces.qualcomm.com/unity/setup/SetupGuideUnity.html