---
categories: ["Hardware"]
author: "Yubao"
title: "Android"
image: "https://bucket-image.inkmaginecms.com/version/desktop/cabinet/files/consoles/1/teams/1/2022/10/5rcBojBMe31FxHAEjMDaLxpcli4UifBccRJTYm4l.png"
draft: false
date: 2024-12-28
description: "Android"
tags: ["Hardware"]
archives: ["2024/12"]
---

# Software

- Gradle: https://gradle.org/releases/
- ndk: https://github.com/android/ndk/wiki/Unsupported-Downloads

# Android setting

- How to set font size

``settings put system font_scale 2f``


# Android Studio

- ``Unsupported class file major version 65``

  JDK版本太高了，更换JDK版本即可解决。

- com.android.application'

```sh
Plugin [id: 'com.android.application', version: '8.1.1', apply: false] was not found in any of the following sources:
```

![](image-20231220111637202.png)

- maven

http://www.yizu.org/archives/846/

```sh
repositories {
    maven { url = uri("https://maven.aliyun.com/repository/public")}
    maven { url = uri("https://maven.aliyun.com/repository/google")}
}

pluginManagement {
    repositories {
        maven { url =uri("https://plugins.gradle.org/m2/")}
        maven { url =uri("https://maven.aliyun.com/nexus/content/repositories/google")}
        maven { url =uri("https://maven.aliyun.com/nexus/content/groups/public") }
        maven { url =uri("https://maven.aliyun.com/nexus/content/repositories/jcenter")}
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        maven { url =uri("https://plugins.gradle.org/m2/")}
        maven { url =uri("https://maven.aliyun.com/nexus/content/repositories/google")}
        maven { url =uri("https://maven.aliyun.com/nexus/content/groups/public") }
        maven { url =uri("https://maven.aliyun.com/nexus/content/repositories/jcenter")}
        google()
        mavenCentral()
    }
}

rootProject.name = "My Application"
include(":app")
```



```sh
pluginManagement {
    repositories {
        maven { url 'https://----/artifactory/google-maven-remote' }
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        maven { url 'https://---/artifactory/google-maven-remote' }
        maven { url 'https://---t/artifactory/maven-remote' }
    }
}

```



- ndk

```sh
ndk {
    abiFilters.add("armeabi")
    abiFilters.add("arm64-v8a")
    abiFilters.add("armeabi-v7a")
    abiFilters.add("x86")
}
```



# 共享内存

- 思路

进程a：1. 创建共享内存，设置共享内存大小，这时会得到一个fd。2. 获取共享内存地址。3. 先读取地址数据，然后往地址写入数据。4. 把fd通过binder发送给需要使用的进程。

进程b：1. 通过binder读取到fd。2. 用fd获取共享内存地址。3. 读取共享内存数据，然后往地址写入数据。

注意：linux一切皆文件，所以文件描述符fd很重要。



If you're creating a normal Android application using the NDK, you can't use Binder because it's not part of the NDK APIs.



## Reference

- [Android native进程间通信实例-binder结合共享内存](https://www.cnblogs.com/songsongman/p/11249974.html)
- https://github.com/newchenxf/AshMemBaseBinder
- [BinderDemo](https://github.com/gburca/BinderDemo)


# Cross compiling for Android

## Common

```sh
arc_abi="x86_64, arm64-v8a, armeabi-v7a"
```

## Build Script

```sh
#/bin/bash

ABI="arm64-v8a"
export OpenCV_DIR="/mnt/data/Software/Android/opencv-4.2.0-android-sdk/sdk/native/jni/abi-$ABI"
echo "Opencv_DIR: $OpenCV_DIR"
export ANDROID_NDK=/mnt/data/Software/Android/android-ndk-r23c

# rm -r build_android
# mkdir build_android  \
cd build_android \
&& cmake -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
    -DANDROID_ABI=$ABI \
    -DANDROID_NDK=$ANDROID_NDK \
    -DCMAKE_INSTALL_PREFIX=install \
    -DANDROID_PLATFORM=android-29 \
    ..

	# -DANDROID_ABI="armeabi-v8a" "arm64-v8a"  "x86_64" \
make
# make install

cd ..
```

## NDK

https://github.com/android/ndk/wiki

## SLAM

```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a' 'armeabi-v7a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    unset Eigen3_DIR
    export Eigen3_DIR="/mnt/data/Software/Eigen3.4.0/share/eigen3/cmake"
    
    unset OpenCV_DIR
    export OpenCV_DIR="/mnt/data/Software/Android/install/OpenCV/sdk/native/jni/abi-${ANDROID_ABI}"
    
    unset gflags_DIR
    export gflags_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/gflags"
     
    unset glog_DIR
    export glog_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/glog"
    
    unset Eigen3_DIR
    export Eigen3_DIR="/mnt/data/Software/Eigen3.4.0/share/eigen3/cmake"
    
    cmake -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
	-DANDROID_ABI=$ANDROID_ABI \
	-DANDROID_NDK=$ANDROID_NDK \
	-DANDROID_PLATFORM=android-29 \
	-DCMAKE_INSTALL_PREFIX=install \
	-DCMAKE_BUILD_TYPE=Release \
	-DEigen3_DIR=${Eigen3_DIR}
	..

    make -j3
    make install
    cd ..
done
```

-DOpenCV_DIR=$OpenCV_DIR \
-DEigen3_DIR=$Eigen3_DIR \

## Ceres-solver

### Method 1

```sh
cd ceres_solver/jni
ndk-build EIGEN_PATH=/mnt/data/ThirdParties/eigen APP_ABI=arm64-v8a
```

Result: obj/local

### Method 2

- depending on: glog

- http://ceres-solver.org/installation.html#android
- git checkout 2.0.0
- use C++14
- depends: Eigen

> Ceres requires Eigen version >= 3.3.4 on aarch64.  



failed (use glog):

```sh
mkdir build_android
cd build_android

cmake \
-DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
-DEigen3_DIR=/mnt/data/Software/Eigen3.4.0/share/eigen3/cmake \
-DANDROID_ABI=arm64-v8a \
-DANDROID_STL=c++_shared \
-DANDROID_NATIVE_API_LEVEL=android-29 \
-DBUILD_SHARED_LIBS=ON \
-DMINIGLOG=OFF \
-Dglog_DIR=/mnt/data/ThirdParties/glog/build_android/install/lib/cmake/glog \
-DGLOG_LIBRARY=/mnt/data/ThirdParties/glog/build_android/install/lib/libglog.so \
-DCMAKE_INSTALL_PREFIX=install \
..
```

succeed (use MINIGLOG):

```sh
cmake \
-DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
-DEigen3_DIR=/mnt/data/Software/Eigen3.4.0/share/eigen3/cmake \
-DANDROID_ABI=arm64-v8a \
-DANDROID_STL=c++_shared \
-DANDROID_NATIVE_API_LEVEL=android-29 \
-DBUILD_SHARED_LIBS=ON \
-DMINIGLOG=ON \
-DCMAKE_INSTALL_PREFIX=install \
..
```



```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a' 'armeabi-v7a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    unset gflags_DIR
    export gflags_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/gflags"
     
    unset glog_DIR
    export glog_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/glog"
    
    export Eigen3_DIR="/mnt/data/Software/Eigen3.4.0/share/eigen3/cmake"
    
    cmake -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
    -DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK}/build/cmake/android.toolchain.cmake" \
    -DANDROID_NDK="${ANDROID_NDK}" \
    -DANDROID_NATIVE_API_LEVEL=android-29 \
    -DANDROID_ARM_NEON=ON \
    -DANDROID_ABI=${ANDROID_ABI}  \
    -DANDROID_STL="c++_shared" \
    -DBUILD_SHARED_LIBS=ON \
	-DMINIGLOG=ON \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/${ANDROID_ABI} \
    -DEigen3_DIR=${Eigen3_DIR} \
    ..

    make -j3
    make install
    cd ..
done
```





### Possible errors

- [编译ceres时：error: ‘integer_sequence’ is not a member of ‘std‘错误](https://blog.csdn.net/qq_41586768/article/details/107541917)

​	use C++14 instead



## Gflags

- https://github.com/gflags/gflags
- https://github.com/jefby/build-glog-for-android/blob/master/build-gflags.sh

```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a' 'armeabi-v7a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    cmake -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
    -DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK}/build/cmake/android.toolchain.cmake" \
    -DANDROID_NDK="${ANDROID_NDK}" \
    -DANDROID_NATIVE_API_LEVEL=android-29 \
    -DANDROID_ARM_NEON=ON \
    -DANDROID_ABI=${ANDROID_ABI}  \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_TESTING=OFF \
    -DBUILD_SHARED_LIBS=ON \
    -DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/${ANDROID_ABI} \
    -DANDROID_STL="c++_shared" \
    ..

    make -j3
    make install
    cd ..
done
```



x86_64:

```sh
#!/bin/sh
mkdir build_android_x86
cd build_android_x86

cmake -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
-DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK}/build/cmake/android.toolchain.cmake" \
-DANDROID_NDK="${ANDROID_NDK}" \
-DANDROID_NATIVE_API_LEVEL=android-29 \
-DANDROID_ARM_NEON=ON \
-DANDROID_ABI=x86_64 \
-DCMAKE_BUILD_TYPE=Release \
-DBUILD_TESTING=OFF \
-DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/x86_64 \
-DANDROID_STL="c++_shared" \
..

make -j3
make install
```

arm64_v8a:

```sh
#!/bin/sh
mkdir build_android_arm64-v8a
cd build_android_arm64-v8a

cmake -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
-DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK}/build/cmake/android.toolchain.cmake" \
-DANDROID_NDK="${ANDROID_NDK}" \
-DANDROID_NATIVE_API_LEVEL=android-29 \
-DANDROID_ARM_NEON=ON \
-DANDROID_ABI=arm64-v8a \
-DCMAKE_BUILD_TYPE=Release \
-DBUILD_TESTING=OFF \
-DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/arm64-v8a  \
-DANDROID_STL="c++_shared" \
..

make -j3
make install
```



## Glog

depend on: gflags

- https://github.com/google/glog



```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a' 'armeabi-v7a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    unset gflags_DIR
    export gflags_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/gflags"
    
    cmake -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
    -DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK}/build/cmake/android.toolchain.cmake" \
    -DANDROID_NDK="${ANDROID_NDK}" \
    -DANDROID_NATIVE_API_LEVEL=android-29 \
    -DANDROID_ARM_NEON=ON \
    -DANDROID_ABI=${ANDROID_ABI} \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_TESTING=OFF \
    -DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/${ANDROID_ABI}  \
    -DANDROID_STL="c++_shared" \
    ..

    make -j3
    make install
    cd ..
done
```



-Dgflags_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/gflags" \

## GTest

```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    unset gflags_DIR
    export gflags_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/gflags"
     
    unset glog_DIR
    export glog_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/glog"
    
    cmake -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
    -DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK}/build/cmake/android.toolchain.cmake" \
    -DANDROID_NDK="${ANDROID_NDK}" \
    -DANDROID_NATIVE_API_LEVEL=android-29 \
    -DANDROID_ARM_NEON=ON \
    -DANDROID_ABI=${ANDROID_ABI}  \
    -DANDROID_STL="c++_shared" \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=ON \
    -DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/${ANDROID_ABI} \
    ..

    make -j3
    make install
    cd ..
done
```



## Boost

Method 1 (use boost-for-android):

- https://---/yubao-liu/Boost-for-Android
- https://github.com/moritz-wundke/Boost-for-Android 

``` 
./build-android.sh --download \
--arch=arm64-v8a \
--with-libraries=date_time,filesystem,system,regex,chrono,atomic,thread,random,program_options \
--boost=1.80.0 \
--prefix=install \
--target-version=29 \
/mnt/data/Software/Android/android-ndk-r23c
```

Method 2 (use offical Boost and Cmake):

https://github.com/boostorg/boost.git (Use Cmake to build Android)

```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a' 'armeabi-v7a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    unset gflags_DIR
    export gflags_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/gflags"
     
    unset glog_DIR
    export glog_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/glog"
    
    cmake -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
    -DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK}/build/cmake/android.toolchain.cmake" \
    -DANDROID_NDK="${ANDROID_NDK}" \
    -DANDROID_NATIVE_API_LEVEL=android-29 \
    -DANDROID_ARM_NEON=ON \
    -DANDROID_ABI=${ANDROID_ABI}  \
    -DANDROID_STL="c++_shared" \
    -DBUILD_SHARED_LIBS=ON \
	-DMINIGLOG=ON \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/${ANDROID_ABI} \
    ..

    make -j3
    make install
    cd ..
done
```



```sh
#/bin/bash

ABI="arm64-v8a"
#export OpenCV_DIR="/mnt/data/Software/Android/opencv-4.2.0-android-sdk/sdk/native/jni/abi-$ABI"
#echo "Opencv_DIR: $OpenCV_DIR"
export ANDROID_NDK=/mnt/data/Software/Android/android-ndk-r23c

# rm -r build_android
# mkdir build_android  \
cd build_android \
&& cmake -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
    -DANDROID_ABI=$ABI \
    -DANDROID_NDK=$ANDROID_NDK \
    -DCMAKE_INSTALL_PREFIX=install \
    -DANDROID_PLATFORM=android-29 \
    -DBUILD_SHARED_LIBS=ON \
    ..

	# -DANDROID_ABI="armeabi-v8a" "arm64-v8a"  "x86_64" \
make
# make install

cd ..
```



CMake version:

CMake cannot detect the dependencies between the different Boost libraries. They have explicitly implemented in `FindBoost`.
For every Boost release this information is added by the CMake maintainers and it gets part of the next CMake release. So you have to make sure, that your CMake version was released after the Boost version you try to find.

```sh
Boost 1.63 requires CMake 3.7 or newer.
Boost 1.64 requires CMake 3.8 or newer.
Boost 1.65 and 1.65.1 require CMake 3.9.3 or newer.
Boost 1.66 requires CMake 3.11 or newer.
Boost 1.67 requires CMake 3.12 or newer.
Boost 1.68, 1.69 require CMake 3.13 or newer.
Boost 1.70 requires CMake 3.14 or newer.
Boost 1.71 requires CMake 3.15.3 or newer.
Boost 1.72 requires CMake 3.16.2 or newer.
Boost 1.73 requires CMake 3.17.2 or newer.
Boost 1.74 requires CMake 3.19 or newer.
Boost 1.75 requires CMake 3.19.5 or newer.
Boost 1.76 requires CMake 3.20.3 or newer.
Boost 1.77 requires CMake 3.21.3 or newer.
Boost 1.78 requires CMake 3.22.2 or newer.
Boost 1.79 requires CMake 3.23.2 or newer.
Boost 1.80 requires CMake 3.24.2 or newer.
Boost 1.81 requires CMake 3.25.2 or newer.
```

Set `BOOST_INCLUDEDIR` and `BOOST_LIBRARYDIR` directly when invoking CMake.

```c
cmake  -DBOOST_INCLUDEDIR=... -DBOOST_LIBRARYDIR=... ...
```



## OpenCV for Android

- Android SDK: https://github.com/opencv/opencv/releases
- contrib for android: https://github.com/chaoyangnz/opencv3-android-sdk-with-contrib

- contrib: https://github.com/opencv/opencv_contrib

```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a' 'armeabi-v7a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    unset gflags_DIR
    export gflags_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/gflags"
     
    unset glog_DIR
    export glog_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/glog"
    
    export Eigen3_DIR="/mnt/data/Software/Eigen3.4.0/share/eigen3/cmake"
    
	cmake -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
    -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
	-DANDROID_ABI=$ANDROID_ABI \
	-DANDROID_NDK=$ANDROID_NDK \
	-DANDROID_PLATFORM=android-29 \
	-DCMAKE_INSTALL_PREFIX=install \
	-DCMAKE_BUILD_TYPE=Release \
    -DANDROID_NATIVE_API_LEVEL=29 \
    -DBUILD_ANDROID_PROJECTS=OFF \
    -DBUILD_ANDROID_EXAMPLES=OFF \
    -DBUILD_JAVA=OFF  \
    -DBUILD_SHARED_LIBS=ON \
    -DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/OpenCV \
    ..

    make -j3
    make install
    cd ..
done
```



From chat GPT:

To enable Arm NEON and ASIMD optimization options when compiling OpenCV, you can add the following flags to the CMake command

```sh
-DCPU_BASELINE=NEON \
-DENABLE_NEON=ON \
-DENABLE_VFPV3=ON \
-DENABLE_ASIMD=ON
```

Here is the updated CMake command with the additional flags:

```sh
cmake -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake \
      -DANDROID_ABI=arm64-v8a \
      -DANDROID_NATIVE_API_LEVEL=android-21 \
      -DANDROID_STL=c++_shared \
      -DCPU_BASELINE=NEON \
      -DENABLE_NEON=ON \
      -DENABLE_VFPV3=ON \
      -DENABLE_ASIMD=ON \
      -DBUILD_ANDROID_PROJECTS=OFF \
      -DBUILD_ANDROID_EXAMPLES=OFF \
      -DBUILD_ANDROID_SERVICE=OFF \
      -DBUILD_ANDROID_CAMERA_WRAPPER=OFF \
      -DBUILD_ANDROID_MEDIA_UTILS=OFF \
      -DBUILD_ANDROID_PACKAGE=OFF \
      <path_to_opencv_source>
```








## Yaml-cpp

Yaml-cpp: https://github.com/jbeder/yaml-cpp

```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a' 'armeabi-v7a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    unset gflags_DIR
    export gflags_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/gflags"
     
    unset glog_DIR
    export glog_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/glog"
    
    export Eigen3_DIR="/mnt/data/Software/Eigen3.4.0/share/eigen3/cmake"
    
    cmake -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
    -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
    -DANDROID_ABI=$ANDROID_ABI \
    -DANDROID_NDK=$ANDROID_NDK \
    -DYAML_BUILD_SHARED_LIBS=ON \
  	-DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/${ANDROID_ABI} \
    -DANDROID_PLATFORM=android-29 \
    ..

    make -j3
    make install
    cd ..
done
```



```sh
-DYAML_BUILD_SHARED_LIBS=ON
```

## DBoW3



```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a' 'armeabi-v7a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    unset OpenCV_DIR
    #export OpenCV_DIR="/mnt/data/Software/Android/install/OpenCV/sdk/native/jni/abi-${ANDROID_ABI}"
    export OpenCV_DIR="/mnt/data/Software/Android/opencv-4.5.5-android-sdk/sdk/native/jni/abi-${ANDROID_ABI}"
    unset gflags_DIR
    export gflags_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/gflags"
     
    unset glog_DIR
    export glog_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/glog"
    
    export Eigen3_DIR="/mnt/data/Software/Eigen3.4.0/share/eigen3/cmake"
    
    cmake -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
    -DANDROID_ABI=$ANDROID_ABI \
    -DANDROID_NDK=$ANDROID_NDK \
    -DANDROID_PLATFORM=android-29 \
    -DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/${ANDROID_ABI} \
    -DOpenCV_DIR=$OpenCV_DIR \
    ..

    make -j3
    make install
    cd ..
done
```



## OpenGV

depends:

- Eigen 3.3.1 (failed on 3.4.0)



```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a' 'armeabi-v7a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    unset Eigen3_DIR
    export Eigen3_DIR="/mnt/data/Software/Eigen3.4.0/share/eigen3/cmake"
    
    unset OpenCV_DIR
    export OpenCV_DIR="/mnt/data/Software/Android/install/OpenCV/sdk/native/jni/abi-${ANDROID_ABI}"
    
    unset gflags_DIR
    export gflags_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/gflags"
     
    unset glog_DIR
    export glog_DIR="/mnt/data/Software/Android/install/${ANDROID_ABI}/lib/cmake/glog"
    
    export Eigen3_DIR="/mnt/data/Software/Eigen3.4.0/share/eigen3/cmake"
    
    cmake -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
    -DANDROID_ABI=$ANDROID_ABI \
    -DANDROID_NDK=$ANDROID_NDK \
    -DANDROID_PLATFORM=android-29 \
    -DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/${ANDROID_ABI} \
    -DEigen3_DIR=$Eigen3_DIR \
    ..

    make -j3
    make install
    cd ..
done
```



## Eigen

```sh
#!/bin/sh

for ANDROID_ABI in 'x86_64' 'arm64-v8a' 'armeabi-v7a'
do
    mkdir build_android_${ANDROID_ABI}
    cd  build_android_${ANDROID_ABI}
    
    cmake -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
	-DANDROID_ABI=$ANDROID_ABI \
	-DANDROID_NDK=$ANDROID_NDK \
	-DANDROID_PLATFORM=android-29 \
    -DCMAKE_INSTALL_PREFIX=/mnt/data/Software/Android/install/${ANDROID_ABI} \
	-DCMAKE_BUILD_TYPE=Release \
	..

    make -j3
    make install
    cd ..
done
```



## Carotene

```sh
cmake_minimum_required(VERSION 3.1 FATAL_ERROR)

project(Carotene)

set(CAROTENE_NS "carotene" CACHE STRING "Namespace for Carotene definitions")

set(CAROTENE_INCLUDE_DIR include)
set(CAROTENE_SOURCE_DIR src)

file(GLOB_RECURSE carotene_headers RELATIVE "${CMAKE_CURRENT_LIST_DIR}" "${CAROTENE_INCLUDE_DIR}/*.hpp")
file(GLOB_RECURSE carotene_sources RELATIVE "${CMAKE_CURRENT_LIST_DIR}" "${CAROTENE_SOURCE_DIR}/*.cpp"
                                                                        "${CAROTENE_SOURCE_DIR}/*.hpp")

include_directories(${CAROTENE_INCLUDE_DIR})

add_library(carotene SHARED
  #${carotene_headers}
  ${carotene_sources}
)


if(WITH_NEON)
    add_definitions("-DWITH_NEON")
endif()

set_target_properties(carotene PROPERTIES PUBLIC_HEADER "${carotene_headers}")

install(TARGETS carotene
	EXPORT carotene
	CONFIGURATIONS ${CMAKE_BUILD_TYPE}
	LIBRARY DESTINATION ${ANDROID_ABI}/${CMAKE_BUILD_TYPE}/lib
	ARCHIVE DESTINATION ${ANDROID_ABI}/${CMAKE_BUILD_TYPE}/static_lib
	RUNTIME DESTINATION ${ANDROID_ABI}/${CMAKE_BUILD_TYPE}/bin
	PUBLIC_HEADER DESTINATION ${ANDROID_ABI}/${CMAKE_BUILD_TYPE}/include
)
```



# Tips

## Check library dependences

```sh
readelf --dynamic filename | grep NEEDED
```

## Storage access

![](https://pic4.zhimg.com/80/v2-76c6e06d688756944ccba4a85236dd7b_720w.webp)



# Errors

- OpenCV, cvShowImage

```sh
pencv/modules/highgui/src/window.cpp:651: error: (-2:Unspecified error) The function is not implemented. Rebuild the library with Windows, GTK+ 2.x or Cocoa support. If you are on Ubuntu or Debian, install libgtk2.0-dev and pkg-config, then re-run cmake or configure script in function 'cvShowImage'
```

Do not use imshow



# Reference

- [Cmake利用NDK进行Android的交叉编译（附实例)](https://blog.csdn.net/qq_38410730/article/details/103622813)

- [cmake使用教程（九）-关于安卓的交叉编译](https://juejin.cn/post/6844903565803126798)

- [在命令行下用cmake交叉编译可在android中运行的so包](https://blog.csdn.net/MingHuang2017/article/details/78938852)

- [在Android OS配置Real Sense相机SDK](https://blog.csdn.net/yjw11060417/article/details/121760889)
