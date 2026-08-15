+++
author = "Yubao"
title = "VLN"
date = "2026-01-01"
description = "VLN"
tags = [
    "Robotics",
    "Computer Vision",
    "多模态",
]
categories = [
    "Robotics",
]
image = "https://ai.access-company.com/wp-content/uploads/2025/04/Vision-Language-Action.png"
+++

# Overview

VLN-PE：视觉语言导航物理仿真平台及研究
近年来，视觉语言导航（VLN）取得了显著进展，但多数方法仍基于对机器人运动与控制的理想化假设，难以真实反映具身部署中的复杂挑战。
VLN-PE基于桃源系统开发而成，是一个具备物理真实感的导航仿真平台，支持人形、四足和轮式机器人，能够覆盖多种技术路径下的典型方法评估，包括受限视角的分类模型、扩散路径预测模型，以及结合地图与大语言模型的零训练方法。
研究表明，现有方法在实际物理平台上性能显著下降，主要受限于视角抖动、观测空间狭小、光照变化、碰撞与跌倒等因素，特别是在复杂环境中，足式机器人的运动能力也面临严峻考验。
VLN-R1：多模态大模型与强化微调进行视觉语言导航
视觉语言导航（VLN）作为具身 AI 的核心挑战，要求智能体借助自然语言指令在真实环境中导航。当前基于语言模型的导航系统依赖离散拓扑图，限制了路径规划的灵活性。
为此，研究团队提出 VLN-R1 端到端框架，利用大型视觉语言模型（LVLM）直接将第一视角视频流转化为连续导航动作，并借鉴 DeepSeek-R1 的训练思路采用 GRPO 算法。为实现有效训练，团队首先利用 3D 模拟器 Habitat 构建 VLN-Ego 数据集，提出长短时记忆采样平衡历史与当前观察。针对大型语言模型虽能监督完整文本指令却缺乏细粒度动作控制的问题，该框架采用两阶段训练：先通过监督微调（SFT）使模型的动作序列文本预测与专家演示对齐，再通过强化微调（RFT）结合时间衰减奖励（TDR）机制对多步未来动作进行策略加权。
实验表明，VLN-R1 在 VLN-CE 基准上表现优异，证实了 LVLM 驱动具身导航的能力，且通过数据高效、奖励驱动的后训练可增强任务特定推理能力。

# 论文分享

## 王柳懿-同济大学博士

**![](index/2026-03-24-10-17-22-image.png)**

![](index/2026-03-24-10-18-53-image.png)

![](index/2026-03-24-10-19-30-image.png)

![](index/2026-03-24-10-20-41-image.png)

![](index/2026-03-24-10-25-01-image.png)

![](index/2026-03-24-10-26-48-image.png)

![](index/2026-03-24-10-29-23-image.png)

![](index/2026-03-24-10-30-05-image.png)

![2026-03-24-10-31-12-image.png](index/2026-03-24-10-31-12-image.png)

![](index/2026-03-24-10-32-24-image.png)

![](index/2026-03-24-10-34-03-image.png)

![](index/2026-03-24-10-34-42-image.png)

![](index/2026-03-24-10-36-37-image.png)

     ![](index/2026-03-24-10-37-28-image.png)

![](index/2026-03-24-10-38-02-image.png)

![](index/2026-03-24-10-42-58-image.png)

![](index/2026-03-24-10-43-28-image.png)

![](index/2026-03-24-10-49-31-image.png)

## 文献分享 - 视觉语言导航研究

# References

- [VLN系列公开课-王柳懿](https://www.bilibili.com/video/BV1gxyGBFEKU/?spm_id_from=333.337.search-card.all.click&vd_source=f6aa186edd20e449545aecf6d36f2e08)

- [文献分享 - 视觉语言导航研究_哔哩哔哩_bilibili](https://www.bilibili.com/video/BV1aaXDYBEBH/?spm_id_from=333.337.search-card.all.click&vd_source=f6aa186edd20e449545aecf6d36f2e08)
