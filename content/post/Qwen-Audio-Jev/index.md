+++
author = "milaiai"
title = "Qwen-Audio-Jev：把音频模型改造成决策接口"
date = "2026-12-07"
description = "阿里 Qwen 团队的 Qwen-Audio-Jev 用 CHOICE、NOUL、SCORE 三种决策原语，把音频理解模型从「生成文字」改成「直接输出答案」，省掉自回归解码与文本解析。"
image = "/post/qwen-audio-jev/e2be94c3-c907-4f22-82ea-7b45ebaff850.png"
draft = false
tags = [
    "多模态",
    "LLM",
    "Deep Learning",
]
categories = [
    "AI",
]
archives = ["2026/12"]
+++

核心：把「音频理解模型」从一个只会写文字的聊天模型，改造成一个能直接吐「答案」的决策接口。

它要解决的不是「听不听得懂」，而是「输出形式太贵」。

## 痛点：LALM 的输出太贵

Large Audio Language Model（LALM，大音频语言模型）在音频理解上进展很大。但自回归逐字生成文本，在高吞吐场景（需要频繁做选择、判断、打分）里带来算力开销和延迟。

> Large audio language models (LALMs) have made substantial progress in audio understanding. However, autoregressive text generation introduces computational overhead and latency in high-throughput applications that require frequent selection, judgment, and scoring.
> 
> —— 论文引言

潜台词是：这些任务的答案本来只有一个类别、一个是/否、一个分数，却要模型先写一段话，再让下游程序去解析校验。**这段生成完全是浪费。**

## 方案：两个变体 + 一个专用决策头

| 变体                      | 定位                       |
| ----------------------- | ------------------------ |
| Qwen-Audio-3.1-Jev      | 追求高准确率的整段音频决策            |
| Qwen-Audio-3.1-Jev-Tiny | 小模型，支持整段 + 流式决策，走低资源、低延迟 |

做法是在预训练 LALM 上加一个 **Jev 决策头**。它不是重新训练一个音频分类器，而是保留原有的「自然语言提问」能力，只换掉输出通道。

## 三个决策原语：CHOICE / NOUL / SCORE

这是全文最关键的设计——把几乎所有「有界输出」的音频任务归成三类：

| 原语       | 本质                     | 典型任务             |
| -------- | ---------------------- | ---------------- |
| `CHOICE` | 在给定 N 个候选里选一个，输出概率分布   | 声学场景、情绪、语种、语音命令  |
| `NOUL`   | 命题为真的概率，输出 `[0, 1]` 标量 | 是不是同一个人说话、是否语音活动 |
| `SCORE`  | 在 K 个有序档位上给分布，输出期望档位   | 音质评分、MOS 预测      |

巧妙之处在于：候选内容不写死在模型里，而是由提问时的「答案规范」临时指定。同样几个输出位置，这一题代表声学场景，下一题代表情绪类别——所以它是「任务条件化」的，而不是一个固定标签分类器。

## 接口形态：问题 → 答案规范 → 音频 → 决策 token

![Jev 的输入顺序与三路读出](./83537c91-9670-4b07-92e2-a457379fc8fb.png)

顺序很重要（问题在前，音频在后），最后放一个可学习的 `<decide>` token。它的隐状态在因果注意力下「看过」了任务描述和音频证据，决策头直接从这个位置读出答案，**不生成任何一个答案字符**。

更完整的官方架构图见文末「参考」。

## 评测：32 个「数据集–任务」组合

32 个配置 = 15 个 CHOICE + 7 个 NOUL + 10 个 SCORE。摘要里挑出的四个数字，各自对应一类能力上限：

| 指标                    | 数值         | 怎么读                                                                   |
| --------------------- | ---------- | --------------------------------------------------------------------- |
| CHOICE / MMAU         | 79.23%     | 万题级音频理解与推理基准（含 9000 道隐藏题，走官方评测服务）。近八成，说明「听得懂 + 想得对」已可用，但没到碾压          |
| CHOICE / MMSU         | 82.38%     | 语音语言理解基准，比 MMAU 高，因为偏语言侧、线索更明确                                        |
| NOUL / VoxCeleb1-O    | 94.20%     | 说话人验证（同人 / 不同人）。配套 ROC AUC 98.41、EER 5.66%，判别力确实强                     |
| SCORE / NISQA overall | MAE 0.1110 | 归一化到 `[0, 1]` 的平均绝对误差，换算成 MOS 约 0.44 分；Pearson 0.816 / Spearman 0.811 |

## 论文的立论：信息多样，输出收敛

> Audio carries linguistic content, speaker characteristics, vocal expression, acoustic events, and temporal structure. Applications draw on this information to identify sounds, verify speaker identity, and assess speech quality. Although these tasks differ in semantics, their outputs often take a bounded form: a category, a binary judgment, or a numerical value on a predefined scale.

![五种音频信息维度收敛为三种有界输出形式](./19e19a34-e1ba-4eb9-8d4c-36e765428ac9.png)

注意那句 `often`——它承认并非所有音频任务都有界输出，转录、描述、开放式问答都被排除在外。这段真正主张的是：**有一大类高频任务的输出是收敛的，而它们当前被浪费在生成式接口上。**

## 三条贡献

> The main contributions of this work are:
> 
> - We introduce Qwen-Audio-Jev, a family of two models with a unified interface for selection, binary judgment, and scoring.
> - We provide a natural-language interface for specifying audio questions and answer spaces, returning structured probabilities or scores directly without autoregressive answer generation or text parsing.
> - We explore an implementation of streaming decisions in Qwen-Audio-3.1-Jev-Tiny for voice activity detection (VAD) and rolling signal-to-noise ratio (SNR) estimation.

三个动词是递减的：`introduce`（提出一个家族）→ `provide`（提供一个接口）→ `explore`（探索一种实现）。作者用词克制，等于自己标了证据等级。

申报的是接口统一，不是模型统一。两个变体的骨架差别其实很大——636M 编码器 + 35B-A3B 专家混合 vs 160M 编码器 + 0.8B 稠密模型，连隐层宽度都不同（2048 / 1024）。统一的是「三原语的读出方式」，不是权重，也不是特征空间。

第二条贡献砍掉的是一条完整的流水线：

```text
旧：音频 → 模型生成文本 → 正则/JSON 解析 → 校验 → 下游
新：音频 → 决策头 → 概率分布 → 下游
```

## Qwen-Audio-Jev Project



![](https://github.com/QwenAudio/Qwen-Audio-Jev/raw/main/docs/assets/decision-demo.gif)
BF16 Weight Sizes

-----------------





## speaker_verification

    cd Work/Project/Qwen-Audio-Jev
    source .venv-cpu/bin/activate
    export JEV_CHECKPOINT="$PWD/checkpoints/jev-tiny-modelscope"
    
    HF_HUB_OFFLINE=1 OMP_NUM_THREADS=8 python examples/task_demo.py \
      --task speaker_verification \
      --audio /path/to/甲.wav /path/to/乙.wav \
      --backend hf --gpus 0 --checkpoint "$JEV_CHECKPOINT" \
      --output sv.json
    
    python3 -c "import json;a=json.load(open('sv.json'))['answers']['speaker_verification'];print('P(同一人)=',a['noul'])"

# 架构

![4a4c7a8d-9a4d-4abb-880f-4ad111b9d87a](./4a4c7a8d-9a4d-4abb-880f-4ad111b9d87a.png)

音频侧沿用标准 LALM 三件套：编码器 Eθ 抽声学特征，适配器 Aθ 把相邻编码帧分组下采样再投影到解码器隐层宽度，得到

a = Aθ(Eθ(x))
两个变体的差别只在规模，架构哲学完全一致：

- Jev 与  Jev-Tiny 的区别

| Variant                                          | BF16 weight size       |
| ------------------------------------------------ | ---------------------- |
| Qwen-Audio-3.1-Jev (35B-A3B)                     | Approximately 64.9 GiB |
| Qwen-Audio-3.1-Jev-Tiny (0.8B language backbone) | Approximately 1.73 GiB |



音频编码器 注意力 语言主干 隐层 d 模式Jev ~636M 全注意力 Qwen3.5-35B-A3B（40 层，256 专家选 8，总 35B / 激活 3B） 2048 整段Jev-Tiny ~160M 局部，160 ms 窗 Qwen3.5-0.8B 稠密（24 层） 1024 整段 + 流式

- Jev Decision-Head Implementation

fθ(x, q, c) = rτ , τ ∈ {CHOICE, NOUL, SCORE}

x 是一段或多段音频（说话人验证就是两段）；
(q, c) 合起来才是完整请求：q 说“要判什么”，c 说“答案空间长什么样”；
τ 不是一个独立参数，它由 c 的形态决定：c 里给了候选清单就是 CHOICE，给了二值解释就是 NOUL，给了有序档位就是 SCORE。



例 1：CHOICE —— 声学场景识别
plaintext

x : 一段 10 秒城市环境录音
q : Which acoustic scene is this?
c : 1. street traffic
    2. park
    3. indoor shopping mall
    4. metro station
c 里是一份有序候选清单，所以 τ = CHOICE，N = 4（在 2–64 的范围内）。

模型在 <decide> 位置取出 h⋆，做 W_C h⋆ + b_C 得到 64 维 logits，只取前 4 个做 softmax，后 60 个被掩码排除：

plaintext

p = [0.62, 0.05, 0.11, 0.22]
r_CHOICE = { 概率分布 p, 选中项 = 第 1 项 "street traffic" }
注意输出的形态：不是一个字符串 "street traffic"，而是一个 4 维分布加一个下标。下游想设“置信度低于 0.5 就转人工”，直接读 p 就行。

还有一层：候选的书写顺序就是输出下标的顺序。如果把 park 写到第一行，那么 argmax = 1 的含义立刻变成 park——这正是“不给输出位绑固定类别”的具体体现。

例 2：NOUL —— 说话人验证
plaintext

x : 录音 A（3 秒）+ 录音 B（5 秒）   ← 注意 x 含两段
q : Are these two recordings from the same speaker?
c : true  = 两段是同一个人
    false = 两段是不同的人
c 给的是一个命题的二值解释，所以 τ = NOUL。这里 c 不是可有可无的：它明确 true 到底指向“同一人”还是“不同人”，避免正负极性搞反。

投影只有 1 维：

plaintext

z_NOUL = W_N h⋆ + b_N        →  一个标量
p_true = σ(z_NOUL) = 0.93
r_NOUL = 0.93
模型只给概率，不给判断。​ 0.93 大于阈值 0.5 就叫“同一人”——但这个阈值是下游的事，论文明确说它不是模型输出的一部分。同一个模型，风控场景可以卡 0.9，召回优先的场景可以卡 0.6。

例 3：SCORE —— 音质评估
plaintext

x : 一段 8 秒电话录音
q : How good is the overall audio quality?
c : 0 = 完全不可用
    1 = 差
    2 = 一般
    3 = 好
    4 = 优秀
c 是有序档位 + 判据，所以 τ = SCORE，K = 5（在 2–10 内）。前 5 个 logit 做 softmax：

plaintext

p = [0.03, 0.12, 0.45, 0.32, 0.08]
然后算期望档位，而不是取 argmax：

plaintext

ŝ_idx  = 0×0.03 + 1×0.12 + 2×0.45 + 3×0.32 + 4×0.08 = 2.30
ŝ_norm = 2.30 / (5−1) = 0.575
如果应用的打分区间是 MOS 1–5，再做一次线性映射：

plaintext

ŝ_[1,5] = 1 + (5−1) × 0.575 = 3.30
r_SCORE = 3.30（等价于 2.30 这个档位）。









## 参考

- 技术报告：[Qwen-Audio-Jev: A Unified Interface for Audio Decisions](https://qwenaudio.github.io/qwen-audio-jev/)（Token Foundry, Alibaba Group）
- 代码：[QwenAudio/Qwen-Audio-Jev](https://github.com/QwenAudio/Qwen-Audio-Jev)
- 权重：Qwen-Audio-3.1-Jev / Qwen-Audio-3.1-Jev-Tiny（Hugging Face）
- 架构图：<https://qwenaudio.github.io/qwen-audio-jev/assets/architecture.svg>
* [Bilibili-qwen-audio-agent-全双工实时语音交互agent助手安装教程和注意事项](https://www.bilibili.com/video/BV1bdgH66E1a/?spm_id_from=333.337.search-card.all.click&vd_source=f6aa186edd20e449545aecf6d36f2e08)
* [Bilibili-Qwen-Audio-Jev：不生成答案，怎么做判断？23分钟图解三种决策头](https://www.bilibili.com/video/BV125nS6BEeb/?spm_id_from=333.337.search-card.all.click&vd_source=f6aa186edd20e449545aecf6d36f2e08)
* [Bilibili-Jev 是什么？怎么用？3分钟讲清楚的实例入门教学](https://www.bilibili.com/video/BV1cJha6BEkB?spm_id_from=333.788.player.player_end_recommend_autoplay&vd_source=f6aa186edd20e449545aecf6d36f2e08&trackid=web_related_0.router-related-2479604-9xr68.1796371979795.436)
* [https://typesafe.ai/](https://typesafe.ai/)
* [Bilibili-jev 10个使用场景](https://www.bilibili.com/video/BV1Jjaf6EEe8/?spm_id_from=333.337.search-card.all.click&vd_source=f6aa186edd20e449545aecf6d36f2e08)
* [bilibili-什么是Jev，真的能超越LLM吗【Jev01】](https://www.bilibili.com/video/BV1XveX6ZEkN?spm_id_from=333.788.videopod.sections&vd_source=f6aa186edd20e449545aecf6d36f2e08)


