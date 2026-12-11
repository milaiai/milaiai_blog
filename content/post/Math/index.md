---
categories: ["Algorithm"]
tags: ["Algorithm"]
author: "milaiai"
title: "Math"
image: "/img/cover.jpg"
draft: true
date: 2025-12-12
description: "Math"
archives: ["2025/12"]
---

# Introduction

## 对数函数的求导法则

- 对数函数的求导法则

$$
\frac{d}{dx} logf(x) = \frac{1}{f(x)} \frac{d}{dx}f(x)
$$

- 将上式两边同乘 f(x)，即可得到对数导数技巧的基础形式：

$$
\frac{d}{dx} f(x) = f(x) \frac{d}{dx} logf(x)
$$

- 示例

对以下进行求导：

![P(\tau|\theta) = \rho_0 (s_0) \prod_{t=0}^{T} P(s_{t+1}|s_t, a_t) \pi_{\theta}(a_t |s_t).](https://spinningup.openai.com/en/latest/_images/math/cbc185e90569437c9216ea06df6e91244df1972b.svg)

得到：

![\nabla_{\theta} P(\tau | \theta) = P(\tau | \theta) \nabla_{\theta} \log P(\tau | \theta).](https://spinningup.openai.com/en/latest/_images/math/8025b1c01b73e7f373fa438c15743c5391e2f28f.svg)



# Gaussian

- 多元高斯方程

$$
p(x) = det(2\pi \Sigma)^{-\frac{1}{2} } exp \{ -\frac{1}{2} (x-u)^T \Sigma^{-1 }(x-u)  \}
$$

# Reference
