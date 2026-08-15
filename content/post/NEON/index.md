+++
author = "Yubao"
title = "NEON"
date = "2025-06-10"
description = "NEON"
image = "https://zyddora.github.io/img/in-post/neon_reg.jpg"
tags = [
    "Hardware",
]
categories = [
    "Hardware",
]
archives = ["2025/06"]
draft = false
+++

# Introduction

NEON在Cortex-A7、Cortex-A12、Cortex-A15处理器中被设置为默认选项，但是在其余的ARMv7 Cortex-A系列中是可选项。NEON与VFP共享了同样的寄存器，但它具有自己独立的执行流水线。

NEON数据类型说明符：

- Unsigned integer U8 U16 U32 U64
- Signed integer S8 S16 S32 S64
- Integer of unspecified type I8 I16 I32 I64
- Floating-point number F16 F32
- Polynomial over {0,1} P8

**寄存器之间的映射关系：**

- D<2n> 映射到 Q 的最低有效半部；
- D<2n+1> 映射到 Q 的最高有效半部；



ARM中的饱和算法：

- 对于有符号饱和运算，如果结果小于 –2^n，则返回的结果将为 –2^n；
- 对于无符号饱和运算，如果整个结果将是负值，那么返回的结果是 0；如果结果大于 2^n – 1，则返回的结果将为 2^n – 1；

```
V{<mod>}<op>{<shape>}{<cond>}{.<dt>}{<dest>}, src1, src2
```

 

```sh
sudo apt install gcc-aarch64-linux-gnu aarch64-linux-gnu-gcc
apt install gcc-arm-linux-gnueabihf -y  # 交叉编译器
apt install libnewlib-arm-none-eabi -y  # arm_neon.h
```



```cpp
arm_neon.h
    
    -mfpu=neon 
    aarch64-linux-gnu-gcc -o myprogram myprogram.c

```



```sh
 fatal error: arm_neon.h: No such file or directory
    5 | #include <arm_neon.h>
```



```sh
#!/bin/bash
CXX=aarch64-linux-gnu-g++ \
CC=aarch64-linux-gnu-gcc \
cmake .. \
-DARMCOMPUTE_ROOT=$HOME/armnn-devenv/ComputeLibrary \
-DARMCOMPUTE_BUILD_DIR=$HOME/armnn-devenv/ComputeLibrary/build/ \
-DBOOST_ROOT=$HOME/armnn-devenv/boost_arm64_install/ \
-DARMCOMPUTENEON=1 -DARMCOMPUTECL=1 -DARMNNREF=1 \
-DCAFFE_GENERATED_SOURCES=$HOME/armnn-devenv/caffe/build/src \
-DBUILD_CAFFE_PARSER=1 \
-DPROTOBUF_ROOT=$HOME/armnn-devenv/google/x86_64_pb_install/ \
-DPROTOBUF_LIBRARY_DEBUG=$HOME/armnn-devenv/google/arm64_pb_install/lib/libprotobuf.so.15.0.1 \
-DPROTOBUF_LIBRARY_RELEASE=$HOME/armnn-devenv/google/arm64_pb_install/lib/libprotobuf.so.15.0.1
```

## Matrix Multication

```cpp
#include <arm_neon.h>

#include <Eigen/Dense>
#include <chrono>
#include <iostream>
using namespace std;

// R = A * B (4X4)
// NEON 编程3——矩阵相乘,
// http://lazybing.github.io/blog/2019/01/21/neon-matrix-multiplication/
void altneonmult(const float *matrixA, const float *matrixB, float *matrixR) {
  float32x4_t a0, a1, a2, a3, b, r;
  a0 = vld1q_f32(matrixA);      /* col 0 of matrixA */
  a1 = vld1q_f32(matrixA + 4);  /* col 1 of matrixA */
  a2 = vld1q_f32(matrixA + 8);  /* col 2 of matrixA */
  a3 = vld1q_f32(matrixA + 12); /* col 3 of matrixA */

  b = vld1q_f32(matrixB); /* load col 0 of matrixB */
  r = vmulq_lane_f32(a0, vget_low_f32(b), 0);
  r = vmlaq_lane_f32(r, a1, vget_low_f32(b), 1);
  r = vmlaq_lane_f32(r, a2, vget_high_f32(b), 0);
  r = vmlaq_lane_f32(r, a3, vget_high_f32(b), 1);
  vst1q_f32(matrixR, r); /* store col 0 of result */

  b = vld1q_f32(matrixB + 4); /* load col 1 of matrixB */
  r = vmulq_lane_f32(a0, vget_low_f32(b), 0);
  r = vmlaq_lane_f32(r, a1, vget_low_f32(b), 1);
  r = vmlaq_lane_f32(r, a2, vget_high_f32(b), 0);
  r = vmlaq_lane_f32(r, a3, vget_high_f32(b), 1);
  vst1q_f32(matrixR + 4, r); /* store col 1 of result */

  b = vld1q_f32(matrixB + 8); /* load col 2 of matrixB */
  r = vmulq_lane_f32(a0, vget_low_f32(b), 0);
  r = vmlaq_lane_f32(r, a1, vget_low_f32(b), 1);
  r = vmlaq_lane_f32(r, a2, vget_high_f32(b), 0);
  r = vmlaq_lane_f32(r, a3, vget_high_f32(b), 1);
  vst1q_f32(matrixR + 8, r); /* store col 2 of result */

  b = vld1q_f32(matrixB + 12); /* load col 3 of matrixB */
  r = vmulq_lane_f32(a0, vget_low_f32(b), 0);
  r = vmlaq_lane_f32(r, a1, vget_low_f32(b), 1);
  r = vmlaq_lane_f32(r, a2, vget_high_f32(b), 0);
  r = vmlaq_lane_f32(r, a3, vget_high_f32(b), 1);
  vst1q_f32(matrixR + 12, r); /* store col 3 of result */
}

void neonmult(const float *matrixA, const float *matrixB, float *matrixR) {
  float32x4_t a0, a1, a2, a3, b0, b1, b2, b3, r0, r1, r2, r3;
  a0 = vld1q_f32(matrixA);      /* col 0 of matrixA */
  a1 = vld1q_f32(matrixA + 4);  /* col 1 of matrixA */
  a2 = vld1q_f32(matrixA + 8);  /* col 2 of matrixA */
  a3 = vld1q_f32(matrixA + 12); /* col 3 of matrixA */

  b0 = vld1q_f32(matrixB);      /* col 0 of matrixB */
  b1 = vld1q_f32(matrixB + 4);  /* col 1 of matrixB */
  b2 = vld1q_f32(matrixB + 8);  /* col 2 of matrixB */
  b3 = vld1q_f32(matrixB + 12); /* col 3 of matrixB */

  /* compute all the cols in the order specified by compiler */
  r0 = vmulq_lane_f32(a0, vget_low_f32(b0), 0);
  r0 = vmlaq_lane_f32(r0, a1, vget_low_f32(b0), 1);
  r0 = vmlaq_lane_f32(r0, a2, vget_high_f32(b0), 0);
  r0 = vmlaq_lane_f32(r0, a3, vget_high_f32(b0), 1);

  r1 = vmulq_lane_f32(a0, vget_low_f32(b1), 0);
  r1 = vmlaq_lane_f32(r1, a1, vget_low_f32(b1), 1);
  r1 = vmlaq_lane_f32(r1, a2, vget_high_f32(b1), 0);
  r1 = vmlaq_lane_f32(r1, a3, vget_high_f32(b1), 1);

  r2 = vmulq_lane_f32(a0, vget_low_f32(b2), 0);
  r2 = vmlaq_lane_f32(r2, a1, vget_low_f32(b2), 1);
  r2 = vmlaq_lane_f32(r2, a2, vget_high_f32(b2), 0);
  r2 = vmlaq_lane_f32(r2, a3, vget_high_f32(b2), 1);

  r3 = vmulq_lane_f32(a0, vget_low_f32(b3), 0);
  r3 = vmlaq_lane_f32(r3, a1, vget_low_f32(b3), 1);
  r3 = vmlaq_lane_f32(r3, a2, vget_high_f32(b3), 0);
  r3 = vmlaq_lane_f32(r3, a3, vget_high_f32(b3), 1);

  vst1q_f32(matrixR, r0);

  vst1q_f32(matrixR + 4, r1);
  vst1q_f32(matrixR + 8, r2);
  vst1q_f32(matrixR + 12, r3);
}

int main(int argc, char *argv[]) {
  Eigen::Matrix<float, 4, 4, Eigen::ColMajor> A;
  A << 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16;
  std::cout << "A: " << std::endl;
  std::cout << A << endl;

  Eigen::Matrix<float, 4, 4, Eigen::ColMajor> B;
  B << 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16;
  std::cout << "B: " << std::endl;
  std::cout << B << endl;

  cout << "-----------For Loop---------" << endl;
  Eigen::Matrix<float, 4, 4, Eigen::ColMajor> R;
  std::chrono::steady_clock::time_point       start =
      std::chrono::steady_clock::now();
  for (size_t i = 0; i < A.rows(); i++)
    for (size_t j = 0; j < A.cols(); j++) {
      for (size_t k = 0; k < A.rows(); k++) {
        R(i, j) += A(i, k) * B(k, j);
      }
    }
  std::chrono::steady_clock::time_point end = std::chrono::steady_clock::now();
  float                                 time_eclipsed =
      std::chrono::duration_cast<std::chrono::duration<double>>(end - start)
          .count();
  std::cout << "(Loop) R: " << time_eclipsed * 1000 << "ms" << std::endl;
  // std::cout << R << endl;


  cout << "-----------Eigen Multiplication----------" << endl;
  R = Eigen::Matrix<float, 4, 4, Eigen::ColMajor>::Zero();
  start = std::chrono::steady_clock::now();
  R = A * B;
  end = std::chrono::steady_clock::now();
  time_eclipsed =
      std::chrono::duration_cast<std::chrono::duration<double>>(end - start)
          .count();
  std::cout << "(Eigen) R: " << time_eclipsed * 1000 << "ms" << std::endl;
  // std::cout << R << endl;

  cout << "-----------ARM NEON----------" << endl;
  start = std::chrono::steady_clock::now();
  altneonmult(A.data(), B.data(), R.data());
  end = std::chrono::steady_clock::now();
  time_eclipsed =
      std::chrono::duration_cast<std::chrono::duration<double>>(end - start)
          .count();
  std::cout << "(NEON) R: " << time_eclipsed * 1000 << "ms" << std::endl;
  // std::cout << R << endl;


  return 0;
}
```


