
+++
author = "Yubao"
title = "cDSP Development"
date = "2025-07-01"
description = "cDSP Development"
draft = false
tags = [
    "Hardware",
    "Tools",
    "Linux",
    "SLAM",
    "Computer Vision",
]
categories = [
    "Hardware",
]
image = "https://cdn.lantronix.com/wp-content/uploads/img/Open-Q-865-dev-kit-AI-logo.jpg"
archives = ["2025/07"]
+++


# Overview

Deploy SLAM 6DOF onto XR Android device

## Open-Q™ 865XR SOM

- https://www.lantronix.com/products/open-q-865-development-kit/
- Qualcomm Spectra™ ISP, Qualcomm® Adreno™ GPU, and Qualcomm® Hexagon™ DSP
- SXR2130(p) is Kona platform, so you can take SXR2130 equal to SM8250 (80-pk882-38)
- Hexagon V66
- Unsigned protection domain (PD)
- Android 10

## C2130
turbox-sdkmanager-user-guide: https://docs.thundercomm.com/turbox_doc/documents/common/tools/turbox-sdkmanager-user-guide

# Development Platform and Tools

## Android Studio

- JDK
- Android SDK and NDK

![](image-20230221145401442.png)

- OpenCV4Android SDK

  -  https://docs.opencv.org/2.4/doc/tutorials/introduction/android_binary_package/O4A_SDK.html
  -  https://sourceforge.net/projects/opencvlibrary/files/opencv-android/2.4.11/OpenCV-2.4.11-android-sdk.zip
  -  https://github.com/opencv/opencv/releases/download/4.7.0/opencv-4.7.0-android-sdk.zip

- Eigen for Android: https://github.com/kneth/EigenDemo

- librealsense: https://github.com/IntelRealSense/librealsense

- Glog: https://github.com/jefby/build-glog-for-android

- ORB_SLAM2_Android, https://github.com/FangGet/ORB_SLAM2_Android

  - [ORB_SLAM2在Android上的移植过程 (Android Studio 2.2+OpenCV 3.2+Cmake)](https://blog.csdn.net/martin20150405/article/details/54692386)

  - [AS上利用NDK——CMake方法移植ORB SLAM算法到Android](https://blog.csdn.net/u010677365/article/details/78487923)

## Hexagon IDE

-  https://developer.qualcomm.com/software/hexagon-dsp-sdk
- Snapdragon Spaces™ Augmented Reality SDK

## Eclipse

- ADT: not yet updating,  sdk.buildtools=25.0.2 or bellow
- CDT
- NDK
- JDK 1.8 or below


# Hexagon SDK (DSP)
## Setup
- Support Windows and Linux
- Qualcomm® Package Manager

Qualcomm® Hexagon™ SDK version 4.0.0 and above are all installed through [Qualcomm® Package Manager (QPM)](https://developer.qualcomm.com/software/hexagon-dsp-sdk/tools). 

Bellow 4.x: https://developer.qualcomm.com/software/hexagon-dsp-sdk/tools

![](image-20230207164329921.png)

## Hexagan SDK Dependences

### WINDOWS

- CMake : https://www.intrinsyc.com/hexagonsdk/windows/cmake-3.22.2-windows-x86_64.zip
- Devcon : https://www.intrinsyc.com/hexagonsdk/windows/devcon.exe
- Eclipse : https://www.intrinsyc.com/hexagonsdk/windows/eclipse-cpp-photon-R-win32-x86_64.zip
- Full Android NDK : https://www.intrinsyc.com/hexagonsdk/windows/android-ndk-r19c-windows-x86_64.zip
- GoW : https://www.intrinsyc.com/hexagonsdk/windows/gow-0.8.0.zip
- Minimal Android NDK : https://www.intrinsyc.com/hexagonsdk/windows/minimal_android-ndk-r19c-windows-x86_64.zip
- Python : https://www.intrinsyc.com/hexagonsdk/windows/python-3.7.8-amd64.exe
- 7Zip : https://www.intrinsyc.com/hexagonsdk/windows/7z1900.msi

### LINUX

- CMake : https://www.intrinsyc.com/hexagonsdk/linux/cmake-3.22.2-linux-x86_64.tar.gz
- Eclipse : https://www.intrinsyc.com/hexagonsdk/linux/eclipse-cpp-photon-R-linux-gtk-x86_64.tar.gz
- Full Android NDK : https://www.intrinsyc.com/hexagonsdk/linux/android-ndk-r19c-linux-x86_64.zip
- Libusb : https://www.intrinsyc.com/hexagonsdk/linux/libusb-1.0.so
- Minimal Android NDK : https://www.intrinsyc.com/hexagonsdk/linux/minimal_android-ndk-r19c-linux-x86_64.zip

## Directory Structure

The Hexagon SDK tree structure is as follows:

`/docs` Hexagon SDK documentation

`/examples` [Code examples](examples/index.html)

`/utils` Helper scripts to automate tasks commonly performed by developers

`/inc` Public header files needed to access [system-level software libraries](software/system_libraries/index.html)

`/libs` [System-level software libraries](software/system_libraries/index.html) and [Hexagon libraries](software/hexagon_libraries/index.html)

`/ipc` Inter-processor communication libraries providing [FastRPC](software/ipc/rpc.html) support

`/rtos` [Real-time DSP OS](pdf/80-VB419-178_B_QuRT_User_Guide.pdf)

`/tools` Development tools (see ***Tools\*** tab)

`/add-ons` SDK add-ons (see ***Add-ons\*** tab)

## HEXAGON_Tools

SDK5.2: 5.2.0.0/tools/HEXAGON_Tools/8.6.05

![sdk5_supported_processors](sdk5_supported_processors.png)

## IDE (eclipse) for Hexagon SDK

![](image-20230208104537161.png)

![](image-20230208104547634.png)

select V66 for sxr2130

## C++ Support

By default, hexagon-clang++ uses the C++03 standard and selects the libstdc++ library for compilation and linkage. If the more recent standards are specified, such as C++11 (std=c++11), C++14 (std=c++14), etc., hexagon-clang++ will select the libc++ library for compilation and linkage.

You can use the stdlib=libc++ or stdlib=libstdc++ arguments with hexagon-clang++ to select the appropriate standard library.

- std::this_thread::sleep
- try_lock_for(), wait_for()

## googletest

```sh
set(QURT_supported_libs "atomic" "test_util" "qprintf" "worker_pool" "worker_pool_static" "rtld" "rpcmem" "qhl" "qhl_hvx" "qhl_hmx" "googletest" "getopt_custom" "asyncdspq_skel" "image_dspq_skel" "synx")
```

# Build and Run

- The first step is to set up the build environment:

  - Windows: Run `setup_sdk_env.cmd` at the Windows command prompt
	- Linux: Run `source setup_sdk_env.source` at the Linux command prompt
	
- Command line
- hexagon IDE

The example can be built either using make.d commands or cmake commands.

- Run the following commands at the command prompt to build using make.d: 
  - make android HLOS_ARCH=aarch64 
  - make hexagon
- Run the following commands at the command prompt to build using cmake: 
  - build_cmake android HLOS_ARCH=aarch64 
  - build_cmake hexagon DSP_ARCH=v66

Support Makefile and Cmake

```sh
set(prj_sources factorial.cpp)
set(HEXAGON_EXEC_CMD_OPTIONS ${HEXAGON_EXEC_CMD_OPTIONS} 5)
runHexagonSim(factorial_q)
```

- Build run_main_on_hexagon

```sh
cd %HEXAGON_SDK_ROOT%\libs\run_main_on_hexagon
make hexagon DSP_ARCH=v65 BUILD=Debug
```

- Build using makefile

```sh
make android BUILD=Debug
make hexagon BUILD=Debug DSP_ARCH=v66
```

- Build using CMake

```sh
build_cmake hexagon BUILD=Debug
build_cmake android BUILD=Debug
```

- Debug

launch-lldb.py

```sh
export LLDB_HEXAGON_BOOTER_PATH=$HEXAGON_SDK_ROOT/rtos/qurt/computev65/sdksim_bin/runelf.pbn
> Note. Once LLDB_HEXAGON_BOOTER_PATH is defined, we should not pass runelf.pbn as simulator argument.

$DEFAULT_HEXAGON_TOOLS_ROOT/Tools/bin/hexagon-lldb $HEXAGON_SDK_ROOT/libs/run_main_on_hexagon/hexagon_Debug_toolv86_v65/run_main_on_hexagon_sim  -o "image search-paths add . hexagon_Debug_toolv86_v65" -- -mv65 --simulated_returnval --usefs hexagon_Debug_toolv86_v65 --pmu_statsfile hexagon_Debug_toolv86_v65/pmu_stats.txt --dsp_clock 1000 --ahb:lowaddr 0xc0000000 --ahb:highaddr 0xc0ffffff --cosim_file hexagon_Debug_toolv86_v65/q6ss.cfg --l2tcm_base 0xd800 --rtos hexagon_Debug_toolv86_v65/osam.cfg -- -- ./hexagon_Debug_toolv86_v65/libmultithreading_q.so
```

## Simulator

-  `hexagon.min`

As part of building the Hexagon variant, modify the following lines in `hexagon.min` to select different options for the test run on the simulator:

```sh
QEXE_SIM_OPTIONS +=--l2tcm_base 0xd800 --dsp_clock 1000
QEXE_CMD_OPTIONS +=-f epsilon -w 256 -h 64 -r -k 0
```

- Run on simulator

Example  (libcalculator_plus_q):

```sh
$HEXAGON_TOOLS_ROOT/Tools/bin/hexagon-sim -mv65 --simulated_returnval --usefs hexagon_Debug_toolv86_v65 --pmu_statsfile hexagon_Debug_toolv86_v65/pmu_stats.txt --dsp_clock 1000 --ahb:lowaddr 0xc0000000 --ahb:highaddr 0xc0ffffff --cosim_file hexagon_Debug_toolv86_v65/q6ss.cfg --l2tcm_base 0xd800 --rtos hexagon_Debug_toolv86_v65/osam.cfg $HEXAGON_SDK_ROOT/rtos/qurt//computev65/sdksim_bin/runelf.pbn -- $HEXAGON_SDK_ROOT/libs/run_main_on_hexagon/ship/hexagon_toolv86_v65/run_main_on_hexagon_sim -- libcalculator_plus_q.so 
```

Example (benchmark_q):

```sh
$HEXAGON_TOOLS_ROOT/Tools/bin/hexagon-sim -mv66g_1024 --simulated_returnval --usefs hexagon_ReleaseG_toolv86_v66 --pmu_statsfile hexagon_ReleaseG_toolv86_v66/pmu_stats.txt --cosim_file hexagon_ReleaseG_toolv86_v66/q6ss.cfg --l2tcm_base 0xd800 --rtos hexagon_ReleaseG_toolv86_v66/osam.cfg  $HEXAGON_TOOLS_ROOT/rtos/qurt//computev66/sdksim_bin/runelf.pbn -- $HEXAGON_TOOLS_ROOT/libs/run_main_on_hexagon/ship/hexagon_ReleaseG_toolv86_v66/run_main_on_hexagon_sim  -- benchmark_q.so  -f epsilon -w 256 -h 64 -r
```

- Options

--dsp_clock option configures the number of clock ticks that should occur on simulator per microsecond of simulated wall time (i.e. number of MHz clock rate to simulate). 

--l2tcm_base option configures the L2 TCM base address value that is stored in the configuration table referenced by the Hexagon system-level register CFGBASE. If this option is not used, the simulator assigns the L2 TCM base address a default value that is internally determined. This option is supported only for the Hexagon tools 7.x and later releases.

# Deploy

- Q865 device info:

375aa1207202100117     device usb:1-9 product:kona model:Kona_for_arm64 device:kona transport_id:1

Bus 001 Device 013: ID 05c6:901d Qualcomm, Inc. KONA-HDK _SN:15A1F991

- Deploy on simulator:

```sh
$DEFAULT_HEXAGON_TOOLS_ROOT/Tools/bin/hexagon-sim -mv66 --simulated_returnval --usefs hexagon_Debug_toolv86_v65 --pmu_statsfile hexagon_Debug_toolv86_v65/pmu_stats.txt hexagon_Debug_toolv86_v65/calculator_q --
```

- Deploy on device:

```sh
>python <calculator>_walkthrough.py -D 3 -n 100 -T v73
```

***Note:\*** An untrusted APK offloaded to an unsigned PD has access to the directory `/vendor/lib/rfsa/dsp` by default.

# DSP programming

## Calculator

- run example on CPU of Open TM 865

```sh
> adb shell "export LD_LIBRARY_PATH=/vendor/lib64/ DSP_LIBRARY_PATH=/vendor/lib/rfsa/dsp/sdk; /vendor/bin//calculator -r 1 -n 1000"

-------------------main begin ----------------

Starting calculator test

Allocate 4000 bytes from ION heap
Creating sequence of numbers from 0 to 999
Compute sum locally
===============     DSP: local sum result 499500 ===============
Find max locally
===============     DSP: local max result 999 ===============
Success
```

- run example on cDSP

```sh
> adb shell "export LD_LIBRARY_PATH=/vendor/lib64/ DSP_LIBRARY_PATH=/vendor/lib/rfsa/dsp/sdk; /vendor/bin//calculator -r 0 -d 3 -n 1000 -U 0"

-------------------main  ----------------
Starting calculator test
Attempting to run on signed PD on domain 3

Allocate 4000 bytes from ION heap
Creating sequence of numbers from 0 to 999
Compute sum on domain 3

is_status_notification_supported failed with Error 0x71

Call calculator_sum on the DSP
Sum = 499500

Call calculator_max on the DSP
Max value = 999
Success
```

## Calculator C++ APK example

This example illustrates how to build an end-to-end Android APK that uses C++ APIs in the Android application layer and offloads computation to the DSP.

We first create a new Android Studio project that uses Java as the Android app development language and the Java Native Interface (JNI) for enabling native C/C++ support and thus interfacing the DSP.

## Asynchronous DSP packet queue example: 

The `dspqueue` example illustrates using the Asynchronous DSP packet queue for communication between the host CPU and the cDSP.

The packet queue API is only supported on target, so the example cannot be run on the simulator. 

## Use APK to call cDSP Using Android Studio

Android Studio Project:

- config compile option

```sh
 externalNativeBuild {
            cmake {
                cppFlags "-std=c++17"
                arguments "-DANDROID_STL=c++_shared"
            }
        }
        ndk {
            moduleName "calculator"
            abiFilters 'arm64-v8a'
            ldLibs "log"
        }
}
```

- Hexagon header file

```cpp
#include "rpcmem.h"
#include "remote.h"
#include "os_defines.h"
```

- IDL

```cpp
#include "AEEStdDef.idl"
#include "remote.idl"

interface calculator : remote_handle64{
   long sum(in sequence<long> vec, rout long long res);
};
```

- CMake file example

```sh
# For more information about using CMake with Android Studio, read the
# documentation: https://d.android.com/studio/projects/add-native-code.html

# Sets the minimum version of CMake required to build the native library.
cmake_minimum_required(VERSION 3.14.3)

# Declares and names the project.
project("calculator")

# Set HEXAGON_SDK_ROOT and HEXAGON_CMAKE_ROOT
set(HEXAGON_SDK_ROOT "/mnt/data/Software/Qualcomm/Hexagon_SDK/5.2.0.0")
set(ENV{HEXAGON_SDK_ROOT} ${HEXAGON_SDK_ROOT})
set(HEXAGON_CMAKE_ROOT "${HEXAGON_SDK_ROOT}/build/cmake")
set(PREBUILT_LIB_DIR "android_aarch64")

# Use the file `hexagon_helper.cmake` as helper to CMakeLists.txt.
# It contains the definition of functions `build_idl` to build the IDL.
include(${HEXAGON_CMAKE_ROOT}/hexagon_fun.cmake)

# Add necessary includes for the project
set(common_incs
        ${CMAKE_CURRENT_BINARY_DIR}/
        ${HEXAGON_SDK_ROOT}/incs/
        ${HEXAGON_SDK_ROOT}/incs/stddef/
        ${HEXAGON_SDK_ROOT}/ipc/fastrpc/rpcmem/inc/
        ${HEXAGON_SDK_ROOT}/utils/examples
        )

# Add include directories to the build
include_directories(${common_incs})

# Create calculator library as SHARED to be packaged with the APK.
add_library(calculator SHARED
            ${CMAKE_CURRENT_SOURCE_DIR}/calculator-jni.cpp
            ${CMAKE_CURRENT_BINARY_DIR}/calculator_stub.c
            )

# Build interface files using user IDL
build_idl(inc/calculator.idl calculator)

# Prepare and link with remote library
target_link_directories(calculator PUBLIC "${HEXAGON_SDK_ROOT}/ipc/fastrpc/remote/ship/${PREBUILT_LIB_DIR}")
target_link_libraries(calculator cdsprpc)

# Prepare and link with rpcmem library
link_custom_library(calculator rpcmem)

# Prepare and link with log library
find_library(log-lib log)
target_link_libraries(calculator ${log-lib})
```

DSP Project:

Deploy dsp so lib into device.

## others

```cpp
 *  Supported RPCMEM heap IDs.
 *
 * If you are not using any of the RPCMEM-defined heap IDs,
 * you are responsible for ensuring that you are passing
 * a valid ION heap ID.
 */
enum rpc_heap_ids {
/**
 *  Memory for secure use cases only.
 */
       RPCMEM_HEAP_ID_SECURE   = 9,
/**
 *  Contiguous physical memory:
 *  * Very limited memory is available (< 8 MB)
 *  * Recommended for subsystems without SMMU (sDSP and mDSP)
 */
       RPCMEM_HEAP_ID_CONTIG   = 22,
/**
 *  Non-contiguous system physical memory.
 *  * Recommended for all use cases that do not require using a specific heap
 *  * Used with subsystems with SMMU (cDSP and aDSP)
 */
       RPCMEM_HEAP_ID_SYSTEM   = 25,
 };
```

![](image-20230203190838335.png)

## Fast CV

The FastCV library offers a mobile-optimized computer vision (CV) library which includes the most frequently used vision processing functions for use across a wide array of mobile devices, even mass-market handsets.

![dsp_computer_vision](dsp_computer_vision.png)

- Download: https://developer.qualcomm.com/software/fast-cv-sdk/tools
- Docs: Qualcomm/Hexagon_SDK/5.2.0.0/addons/compute/docs/fastcv/fastcv.html

Qualcomm's Hexagon SDK allows customers to develop DSP-accelerated Computer Vision applications on Hexagon V5 and later products via dynamic loading and FastRPC. The dspCV utility library abstracts the DSP runtime environment for any compute application (not necessarily just Computer Vision) to effectively use DSP resources. The FastCV library contains many image processing API's, optimized for the Hexagon DSP.

The dspCV library aims to abstract as much of the DSP runtime environment as possible, to reduce effort in offloading compute processing to the DSP. It offers API's to perform such functions as clock/power voting, multi-threaded callbacks, concurrency checking, and HVX resource management.

Starting from Hexagon SDK version 4.4, FastCV library is no longer packaged with the Hexagon SDK and the recommended approach to use FastCV library functions is described below:

FastCV APIs can be used by dynamically loading the `libfastcvadsp.so` library available on the target using `dlopen()` and then looking up for the required API using `dlsymb()`.

```
void (*fcvColorYUV420toRGB565u8)(const uint8* , uint32, uint32, uint32*) = NULL;   // Declare a function pointer for the intended FastCV API.
void *obj = dlopen("libfastcvadsp.so", RTLD_LAZY);    // Open the FastCV library using dlopen(). The FastCV library `libfastcvadsp.so` is shipped with DSP Image.
if (obj == NULL) {
    FARF(ERROR,"Failed to open libfastcvadsp.so file ");
    return AEE_EFAILED;
}
fcvColorYUV420toRGB565u8 = dlsym(obj, "fcvColorYUV420toRGB565u8");    // Lookup and load the intended API to the function pointer declared using dlsym().
if(fcvColorYUV420toRGB565u8 == NULL) {
    FARF(ERROR,"Failed to load the symbol: %s from libfastcvadsp.so", "fcvColorYUV420toRGB565u8");
    return AEE_EFAILED;
}
```

***Note:\*** As a result of removing FastCV from the Hexagon SDK, running FastCV-based applications on simulator is no longer supported starting with Hexagon SDK version 4.4.

#  Study Notes

## How to Transplant Customized Software to cDSP

In general the developer follows these steps:

- Define an API in IDL that will perform their computation
- Compile IDL into a header and Android library
- Call the API directly from their application
- Results are returned just like a normal function call and it appears to the application as if the work was performed locally.

## How to Use FastRPC to Offload from CPU to Qualcomm® Hexagon™ DSP

On an Android device that supports FastRPC, these are the steps to get your job offloaded to the aDSP. 

https://developer.qualcomm.com/blog/how-use-fastrpc-offload-cpu-qualcomm-hexagon-dsp

1. Download and install the Hexagon SDK.
2. Describe your job’s API in IDL (Interface Description Language).
3. Auto generate your header, and the stub and skel libraries.
4. Implement your API on the DSP, link it and the skel library into a shared object, push the shared object to the device.
5. Link the stub to your android native app and call your API.
6. (Optional) Create java bindings for your API and call you API from an APK

## HVX

![hvx](hvx.png)

HVX vectors are 128-byte wide. As a result, HVX lends itself well to sequences of identical operations on contiguous 32-bit, 16-bit, or 8-bit elements.

## cDSP software architecture

![cDSP_software_architecture](cDSP_software_architecture-16764523404513.png)

## Dynamic loading flow

![dynamic_loading_data_flow](dynamic_loading_data_flow.png)

## IDL  (Interface Definition Language)

- IDL file defines interfaces that are remoted to CPU and implemented on DSP
- Qaic compiles IDL files into headers, stubs, and skels
- For more information on IDL compiler, see Hexagon SDK documentation: ${HEXAGON_SDK_ROOT}/docs/Tools_IDL Compiler.html

![idl](idl.png)

## Snapdragon Neural Processing Engine SDK

![](image-20230215180749124.png)

The basic SNPE workflow consists of only a few steps:

1. Convert the network model to a DLC file that can be loaded by SNPE.
2. Optionally quantize the DLC file for running on the Hexagon DSP.
3. Prepare input data for the model.
4. Load and execute the model using SNPE runtime.

##  project flow for the multithreading

![multithread](multithread.png)

# Issues

## SXR2130P processor is not supported when trying to deploy source code to Open865 

- HexagonSDK3.5.4

![hexagon_suported_device](hexagon_suported_device.png)

- HexagonSDK4.x

![hexagon_sdk4_sxr2130_not_support](hexagon_sdk4_sxr2130_not_support.png)

- HexagonSDK5.x

![hexagon_sdk5_sxr2130_not_support](hexagon_sdk5_sxr2130_not_support.png)

- C2130 (HexagonSDK5.x)

```sh
> python calculator_walkthrough.py -s ZTS15S130002                  
adb -s ZTS15S130002 wait-for-device root
adbd is already running as root
ERROR: Target "qcs8250" is not supported. Supported targets are:
        lahaina
        bitra
        agatti
        cedros
        kodiak
        strait
        monaco
        divar
        waipio
        anorak
        palima
        tofino
        fillmore
        qcs610
        qcs605
        v73
        neo
        netrani
        clarance
        kailua
```

## Eclipse for Android

- build-tools version problem (dx.jar)

```sh
[2023-03-01 17:35:02 - Dex Loader] Failed to load /mnt/data/Software/Android/SDK_eclipse/build-tools/29.0.3/lib/dx.jar
[2023-03-01 17:35:02 - HelloWorld] Unknown error: Unable to build: the file dx.jar was not loaded from the SDK folder!
```

Use dx.jar of build-tools/25

- BASE64Encoder

```sh
Errors occurred during the build.
Errors running builder 'Android Package Builder' on project 'HelloWorld'.
sun/misc/BASE64Encoder
```

# References
- [Failed to load SDK\Android_sdk\build-tools\29.0.2\lib\dx.jar](https://blog.csdn.net/qq_42982742/article/details/102868738)
- [尴尬的第一个Android程序——HelloWorld](https://zhuanlan.zhihu.com/p/33979363)
- FlameGraph (https://github.com/brendangregg/FlameGraph) 
- Catapult (https://github.com/catapult-project/catapult) 
- [Halide](https://halide-lang.org/)
- Qulcomm
  - https://createpoint.qti.qualcomm.com/
  - https://developer.qualcomm.com/

- FastCV: 
  - [Qualcomm FastCV Library  1.7.1 API](https://developer.qualcomm.com/sites/default/files/docs/fastcv/api/index.html)   
  - [Qualcomm Computer Vision SDK-download](https://developer.qualcomm.com/software/qualcomm-computer-vision-sdk)

- Android:
  - https://developer.android.com
  - http://android.cn-mirrors.com/sdk/
  - https://www.androiddevtools.cn

- Eclipse
  - ADT plugin: https://dl-ssl.google.com/android/eclipse/
  - CDT plugin: https://projects.eclipse.org/projects/tools.cdt