---
categories: ["Algorithm"]
tags: ["Algorithm"]
author: "milaiai"
title: "Data Fusion, 数据融合专题"
image: "/img/cover.jpg"
draft: false
date: 2025-12-01
description: "Data Fusion"
archives: ["2025/12"]
---

# 引出

两个正态分布的乘积仍然是正态分布，Data Fusion是将多个正态分布合并成一个正态分布，常见的应用是将多个传感器的观测数据融合成一个更准确的估计。

- 问题：对同一随即变量，现有N次测量$z_1,z_2,z_3,..., z_k$，如何求解最优估计值

- 常见用途：现有预测值$\hat{x}_{k-1}$，观测值$z_k$，计算k时刻的最优估计值$\hat{x_k}$

# 高斯数据融合

## 求平均，引出卡尔曼增益

- 问题：用尺子对一段路进行了N次测量z_1,z_2,z_3,..., z_k，求其最优估计

- 求解：
  
$$
  \begin{align}
\hat{x_k} &=\frac{1}{k} (z_1 + z_2+...+z_k) \\
&= \frac{k-1}{k} (\frac{1}{k-1}(z_1 + z_2+...+z_{k-1})) + \frac{1}{k}z_k \\
&= \frac{k-1}{k} \hat{x}_{k-1} + \frac{1}{k}z_k \\
&= \hat{x}_{k-1} +  \frac{1}{k}(z_k-\hat{x}_{k-1} ) 
\end{align}
$$

由此可引出卡尔曼增益的概念



## 两个高斯分布数据融合，最优估计

- 问题：现有两次测量$z_1(u_1,\sigma_1)$与$z_2(u_2, \sigma_2)$,这两个随即变量均为高斯分布，求最优估计量$z(u, \sigma)$

- 优化目标：$z=z_1+k(z_2-z_1)$

- 优化变量k,求k使得$\sigma$ 最小

$$
\begin{align}
var(z) &= var (z_1+k(z_2-z_1)) \\
&= var((1-k)z_1 + k z_2) \\
&= (1-k)^2 var(z_1) + k^2 var(z_2) \\
&= (1-k)^2 \sigma_1^2 + k^2 \sigma_2^2
\end{align}
$$

- 对$k$求导

$$
\frac{d{var}(z)}{dk}= -2  (1-k) \sigma_1^2 + 2k \sigma_2^2 = 0
$$

$$
k = \frac{\sigma_1^2}{\sigma_1^2 + \sigma_2^2}
$$

## 卡尔曼滤波器公式

- Calculate kalman gain: $k_k=\frac{e_{est_{k-1}}}{e_{est_{k-1}} + e_{mea_k}}$

- predict: $\hat{x}_k = \hat{x}_{k-1} + k_k （z_k - \hat{x}_{k-1}）$

- update estimated error: $e_{est_k} = (1-k_k)e_{est_{k-1}}$

## 实际案例

- 实际案例：两个测量值：z1​=30g（标准差σ1​=2g）、z2​=32g（标准差σ2​=4g）

- 目标：融合得到更精确的估计值z^，同时让估计的标准差最小

- 解法一：融合方法（卡尔曼增益）优化目标：$z=z_1+k(z_2-z_1)$

- k的最优值：使估计的方差Var(z^)最小，推导得：

$$
k= \frac{σ_1^2}{σ_1^2 + σ_2^2}=\frac{2^2}{2^2+4^2} =0.2
$$

- 估计值：$\hat{z}=30+0.2×(32−30)=30.4g$

- 估计的标准差: σz^​=(1−0.2)2×22+0.22×42​≈1.79g


