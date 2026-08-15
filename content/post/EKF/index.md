---
categories: ["Algorithm"]
tags: ["Algorithm"]
author: "Yubao"
title: "EKF算法解析"
image: "https://wirelesspi.com/wp-content/uploads/2024/05/figure-kalman-filter-algorithm-matrix.png"
draft: false
date: 2026-01-12
description: "Linear Gaussian Systems, Kalman Filter"
archives: ["2026/01"]
---

# Introduction

很多书籍、博客中对EKF的推导都进行了省略，不利于理解。本文结合多方资料进行整理，主要参考概率机器人中的定义方式。本文对EKF的引入进行了详细的讲解，包括Kalman Filter的引出、推导等。

# Kalman Filter 的引出

![](index/2025-12-15-14-57-56-image.png)

<img title="" src="index/2025-12-15-14-59-29-image.png" alt="" width="338">

当k比较大时，测量结果不再重要，当有大量数据之后，对估计的结果就有信心了，以后的测量值就变的不那么重要了

当k比较小时，$1/k$就会比较大，$z_k$作用就会比较大

![](index/2025-12-15-15-25-39-image.png)

![](index/2025-12-15-15-34-21-image.png)

# Kalman Filter 推导

![](index/2025-12-16-09-33-31-image.png)

![](index/2025-12-16-10-01-24-image.png)

![](index/2025-12-16-10-06-00-image.png)

![](index/2025-12-16-10-06-50-image.png)

![](index/2025-12-16-10-15-54-image.png)

![](index/2025-12-16-10-16-39-image.png)

- 示例

![](index/2025-12-16-10-22-42-image.png)

- 示例

![](index/2025-12-16-11-42-26-image.png)

# EKF推导

![](index/2025-12-16-11-08-57-image.png)

![](index/2025-12-16-11-11-13-image.png)

![](index/2025-12-16-11-06-14-image.png)

# Linear Gaussian Systems 线性高斯系统

- The multivariate normal distribution

$$
p(x) = det (2 \pi \Sigma)^{1/2} exp \{ -1/2 (x-u)^T \Sigma^{-1} (x-u) \}
$$

- 变量定义
  
$$
  x_t = \{x_{1,t}, x_{2,t}， ... , x_{n,t} \}^T \\
u_t = \{u_{1,t}, u_{2,t}， ... , u_{m,t} \}^T
$$
  
$x_t$: n x 1; $u_t$: m x1

- state transition probability: $p(x_t|u_t, x_{t-1})$
  
  The Kalman filters assume linear system dynamics. The state transition probability $p(x_t|u_t, x_{t-1})$ must be a linear function
  in its arguments with added Gaussian noise.

$x_t = A_t x_{t-1} + B_t u_t + \varepsilon_t$

Dimension: n x 1 = n x n  nx1 +  nxm m x 1 + n x 1

$A_t$:  size n × n

$B_t$:  size n × m

$\varepsilon_t$: Gausin random vector, $\varepsilon_t \sim N(0, R_t)$ 

$$
p(x_t | u_t, x_{t−1}) = \\
 det (2 \pi R_t)^{-1/2} exp \{-1/2 (x_t − A_t x_{t−1} − B_t u_t)^T R_t^{-1}(x_t − A_t x_{t−1} − B_t u_t) \}
$$

在SLAM十四讲中，是用的k代表时间序列，而且并有写B_t.

- The measurement probability $p(z_t | x_t)$

The measurement probability $p(z_t | x_t)$ must also be linear in its arguments, with added Gaussian noise:

$z_t = C_t x_t + \sigma_t$

Dimension:  kx1 =   kxn nx1  + kx1

k is the dimension of the measurement vector $z_t$.

$\sigma_t \sim N(0, Q_t)$

- The measurement probability is thus given by the following multivariate
  normal distribution:

$$
p(z_t|x_t) = det(2\pi Q_t)^{-\frac{1}{2}} exp\{-1/2(z_t-C_t x_t)^T Q_t^{-1} (z_t-C_t x_t)\}
$$

- The initial belief $bel(x_0)$ must be normally distributed

$$
bel(x_0) = p(x_0) = det(2\pi \Sigma_0)^{-1/2} exp \{ -1/2 (x_0-u_0)^T \Sigma_0^T(x_0-u_0)\}
$$

# Kalman Filter

- Optimal Recursive Data Processing Algorithm

最优化    递归    数字处理    算法

- 不确定性
  
  - 不存在完美的数学模型
  
  - 系统的扰动不可控，也很难建模
  
  - 测量传感器存在误差

- 《概率机器人》中的算法描述

![](index/2025-12-12-16-51-02-image.png)

 Lines 2 and 3 of the algorithm, in which the belief bel(xt) is calculated from the belief one time step earlier, bel(xt−1).

![](index/2025-12-13-10-50-37-image.png)

The outcome is again a Gaussian with mean $\bar\mu_t$ and covariance $\bar\Sigma_t$

In its Gaussian form:

![](index/2025-12-13-10-49-52-image.png)

Notice that $L_t$ is quadratic in $x_{t−1}$; it is also quadratic in $x_t$.

In particular, we will decompose Lt into two functions, $L_t(x_{t−1}, x_t)$ and $L_t(x_t)$:

$$
L_t = L_t(x_t, x_{t-1}) + L_t(x_{t-1})
$$

$L_t​(x_{t−1}​,x_t​)$：与前一时刻状态 $x_{t−1}$​ 相关的项（二次函数，对应状态转移的不确定性).

The other, $L_t(x_t)$, will not depend on $x_{t−1}$. As a result, we will be able to
move the latter variables out of the integral over the variable $x_{t−1}$.

![](index/2025-12-13-11-06-07-image.png)

![](index/2025-12-13-11-06-30-image.png)

积分之后，$x_{t-1}$就没有了，生成的常数吸收进$\eta$中,信念仅由 xt​ 的函数表示

$$
\bar{bel}(x_t)=\eta exp\{-L_t（x_t)\}
$$



# Reference

- [卡尔曼滤波器 1_递归算 法_Recursive Processing](https://www.bilibili.com/video/BV1ez4y1X7eR?spm_id_from=333.788.videopod.sections&vd_source=f6aa186edd20e449545aecf6d36f2e08)
