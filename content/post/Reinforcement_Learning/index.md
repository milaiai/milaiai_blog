+++
categories = [
    "AI",
]
author = "Yubao"
title = "强化学习"
date = "2026-03-01"
description = "强化学习"
image = "https://spinningup.openai.com/en/latest/_images/rl_diagram_transparent_bg.png"
tags = [
    "Reinforcement Learning",
]
archives = ["2026/03"]
draft = true
+++

# Fundamentals

![../_images/rl_algorithms_9_15.svg](https://spinningup.openai.com/en/latest/_images/rl_algorithms_9_15.svg) 有两种方式让AI自动打游戏，所以强化学习的任务就是要么学习$\pi$函数，要么学习$Q^*$函数。

![](index/2026-03-12-18-36-39-image.png)

![](index/2026-03-13-10-02-47-image.png)

## Key Concepts and Terminology in RL

- Agent-environment interaction loop.

![../_images/rl_diagram_transparent_bg.png](https://spinningup.openai.com/en/latest/_images/rl_diagram_transparent_bg.png)

![](index/2026-03-12-18-45-11-image.png)

The goal of the agent is to maximize its cumulative reward, called **return**.

## State

- A **state** ![s](https://spinningup.openai.com/en/latest/_images/math/96ac51b9afe79581e48f2f3f0ad3faa0f4402cc7.svg) is a complete description of the state of the world. There is no information about the world which is hidden from the state.

## observation

- An **observation** ![o](https://spinningup.openai.com/en/latest/_images/math/ca2d5053d03bd8fd9f399e5afbb834202e2d2f2d.svg) is a partial description of a state, which may omit information.

## Policies

A **policy** is a rule used by an agent to decide what actions to take. It can be deterministic, in which case it is usually denoted by $\mu$:

$a_t = \mu(s_t)$

or it may be stochastic, in which case it is usually denoted by $\pi$:

$$
a_t \sim \pi(\cdot | s_t).
$$

- policy function $\pi:(s,a) \to [0,1]$

$$
\pi(a|s) =  P(A=a|S=s)
$$

e.g., $\pi(left|s)=0.2$

- Deterministic Policies

```py
pi_net = nn.Sequential(
              nn.Linear(obs_dim, 64),
              nn.Tanh(),
              nn.Linear(64, 64),
              nn.Tanh(),
              nn.Linear(64, act_dim)
            )
obs_tensor = torch.as_tensor(obs, dtype=torch.float32)
actions = pi_net(obs_tensor)
```

- Stochastic Policie

The two most common kinds of stochastic policies in deep RL are **categorical policies** and **diagonal Gaussian policies**.

Two key computations are centrally important for using and training stochastic policies:

    - sampling actions from the policy,    

     - and computing log likelihoods of particular actions, $\log \pi_{\theta}(a|s)$

- Categorical Policies

A categorical policy is like a classifier over discrete actions.

## Trajectories

Trajectories are also frequently called **episodes** or **rollouts**.

A traj ectory $\tau$ is a sequence of states and actions in the world,

$$
\tau = (s_0, a_0, ..., s_{T+1})
$$

The very first state of the world, $s_0$, is randomly sampled from the **start-state distribution**, sometimes denoted by $\rho$:

$$
s_0 \sim \rho_0(\cdot).
$$

State transitions,

$$
s_{t+1} = f(s_t, a_t)
$$

or stochastic,

$$
s_{t+1} \sim P(\cdot|s_t, a_t).
$$

## Reward and Return

The reward function R is critically important in reinforcement learning. It depends on the current state of the world, the action just taken, and the next state of the world:

$r_t = R(s_t, a_t, s_{t+1})$

although frequently this is simplified to just a dependence on the current state,$r_t = R(s_t)$, or state-action pair  $r_t = R(s_t,a_t)$.

The goal of the agent is to maximize some notion of cumulative reward over a trajectory.

**finite-horizon undiscounted return**:

$R(\tau) = \sum_{t=0}^T r_t.$

**infinite-horizon discounted return**:

$R(\tau) = \sum_{t=0}^{\infty} \gamma^t r_t.$

On an intuitive level: cash now is better than cash later. Mathematically: an infinite-horizon sum of rewards [may not converge](https://en.wikipedia.org/wiki/Convergent_series) to a finite value, and is hard to deal with in equations. But with a discount factor and under reasonable conditions, the infinite sum converges.

## Value Functions

- **On-Policy Value Function**

$$
V^{\pi}(s) = \underset{\tau \sim \pi}{E}[R(\tau)| s_0 = s]
$$

- **On-Policy Action-Value Function** 动作价值函数

$$
Q^{\pi}(s,a) = \underset{\tau \sim \pi}{E}[R(\tau)| s_0 = s, a_0 = a]
$$

- **Optimal Value Function**

$$
V^*(s) = \max_{\pi} \underset{\tau \sim \pi}{E}[R(\tau)| s_0 = s]
$$

- **Optimal Action-Value Function** 最做强动作价值函数

$$
Q^*(s,a) = \max_{\pi} \underset{\tau \sim \pi}{E}[R(\tau)| s_0 = s, a_0 = a]
$$

## Action-value Function

$$
Q_\pi(s_t, a_t) = E[U_t|S_t = s_t, A_t = a_t]
$$

是$U_t$的条件期望

For policy $\pi$, $Q_\pi(s, a)$ evaluates how good it is for an agent to pick action a while being in state s.

## State-value Function

对于任意时刻i\ge t, R_i依赖于S_i与A_i.得到什么奖励与现在状态与采取的A有关。

$$
U_t = R_t + \gamma R_{t+1} + \gamma^2 R_{t+2} + \gamma^3 R_{t+3} +....
$$

U_t是未来获得奖励的总和，所以越大越好。U_t是个随机变量，是未来所有动作与状态的一个函数，在t时刻，你并不知道它是什么。

There are two key connections between the**value function** and the action-value function that come up pretty often:

$$
V^{\pi}(s) = \underset{a\sim \pi}{E}{Q^{\pi}(s,a)},
$$

即把a积分掉，$V_{\pi}$可以告诉我们当前的局势好不好。

For fixed policy $\pi$, $V_\pi(s)$ evaluates how good the situation is in state s.

$E_s[V_\pi(S)]$ evaluates how good the policy $\pi$ is.

Actions are discrete:

$$
V_{\pi}(S_t) = E_A[Q_{\pi}(s_t, A)] = \sum_a \pi(a|s_t)Q_{\pi}(s_t,a)
$$

Actions are continuous:

$$
V_{\pi}(s_t) = E_A[Q_{\pi}(s_t, A)]= \int \pi(a|s_t) Q_\pi(s_t,a)d_a
$$

and

$$
V^*(s) = \max_a Q^* (s,a).
$$

- Optimal Action

$$
a^*(s) = \arg \max_a Q^* (s,a).
$$

![](index/2026-03-13-09-51-02-image.png)

## Bellman Equations

$$
\begin{align*}
V^{\pi}(s) &= \underset{a \sim \pi ,\\ s'\sim P}{E}[r(s,a) + \gamma V^{\pi}(s')], \\
Q^{\pi}(s,a) &= \underset{s'\sim P}{E}[r(s,a) + \gamma \underset{a'\sim \pi}{E}[Q^{\pi}(s',a')],
\end{align*}
$$

where $s' \sim P$ is shorthand for $s' \sim P(\cdot |s,a)$, indicating that the next state s' is sampled from the environment’s transition rules; $a \sim \pi$ is shorthand for $a \sim \pi(\cdot|s)$; and $a' \sim \pi$ is shorthand for $a' \sim \pi(\cdot|s')$.

$$
\begin{align*}
V^*(s) &= \max_a \underset{s'\sim P}{E}[r(s,a) + \gamma V^*(s')], \\
Q^*(s,a) &= \underset{s'\sim P}{E}[r(s,a) + \gamma \max_{a'} Q^*(s',a')].
\end{align*}
$$

## Advantage Functions

$$
A^{\pi}(s,a) = Q^{\pi}(s,a) - V^{\pi}(s).
$$

## Formalism

Markov Decision Processes (MDPs). An MDP is a 5-tuple, $\langle S, A, R, P, \rho_0 \rangle$, where

S is the set of all valid states,
A is the set of all valid actions,
R : $S \times A \times S \to \mathbb{R}$ is the reward function, with $r_t = R(s_t, a_t, s_{t+1})$,
P : $S \times A \to \mathcal{P}(S)$ is the transition probability function, with $P(s'|s,a)$ being the probability of transitioning into state s' if you start in state s and take action a,
and $\rho_0$ is the starting state distribution.

## The RL Problem

the probability of a T-step trajectory is:

$$
P(\tau|\pi) = \rho_0 (s_0) \prod_{t=0}^{T-1} P(s_{t+1} | s_t, a_t) \pi(a_t | s_t).
$$

The expected return (for whichever measure), denoted by J(\pi), is then:

$$
J(\pi) = \int_{\tau} P(\tau|\pi) R(\tau) = \underset{\tau\sim \pi}{E}{R(\tau)}.
$$

The central optimization problem in RL can then be expressed by

$$
\pi^* = \arg \max_{\pi} J(\pi),
$$

with \pi^* being the optimal policy.

## 随机性

随机性来自于两个地方，一个是Action, 一个是状态转移函数

- Action can be random: $P[A=a|S=s]=\pi(a|s)$

- New state can be random: $P[S=s'|S=s, A=a]=p(s'|s,a)$ 

![](index/2026-03-12-14-16-46-image.png)

![](index/2026-03-12-14-18-11-image.png)

## Model-Free vs Model-Based RL

The main upside to having a model is that **it allows the agent to plan** by thinking ahead, seeing what would happen for a range of possible choices, and explicitly deciding between its options.

The main downside is that **a ground-truth model of the environment is usually not available to the agent.** I

Algorithms which use a model are called **model-based** methods, and those that don’t are called **model-free**.

# Policy Optimization

- **Probability of a Trajector**

![P(\tau|\theta) = \rho_0 (s_0) \prod_{t=0}^{T} P(s_{t+1}|s_t, a_t) \pi_{\theta}(a_t |s_t).](https://spinningup.openai.com/en/latest/_images/math/cbc185e90569437c9216ea06df6e91244df1972b.svg)

-  **The Log-Derivative Trick.**

![\nabla_{\theta} P(\tau | \theta) = P(\tau | \theta) \nabla_{\theta} \log P(\tau | \theta).](https://spinningup.openai.com/en/latest/_images/math/8025b1c01b73e7f373fa438c15743c5391e2f28f.svg)

- **Log-Probability of a Trajectory**

![\log P(\tau|\theta) = \log \rho_0 (s_0) + \sum_{t=0}^{T} \bigg( \log P(s_{t+1}|s_t, a_t)  + \log \pi_{\theta}(a_t |s_t)\bigg).](https://spinningup.openai.com/en/latest/_images/math/2c8b420444accb2f54391017f28ab21b97bab0ee.svg)

- **Gradients of Environment Functions.** The environment has no dependence on ![\theta](https://spinningup.openai.com/en/latest/_images/math/ce5edddd490112350f4bd555d9390e0e845f754a.svg), so gradients of ![\rho_0(s_0)](https://spinningup.openai.com/en/latest/_images/math/cd870494ffa26602c4ede5257356d572045ebb9e.svg), ![P(s_{t+1}|s_t, a_t)](https://spinningup.openai.com/en/latest/_images/math/d5f6af878d6a1071f29a9dda286b52ef53ece0e3.svg), and ![R(\tau)](https://spinningup.openai.com/en/latest/_images/math/c2d6738c058406ade40dcf870311db157ed80e0f.svg) are zero.

- **Grad-Log-Prob of a Trajectory.** The gradient of the log-prob of a trajectory is thus

![](https://spinningup.openai.com/en/latest/_images/math/3ef66d94ee26cfa69015915dbd112ea78fb5e7ba.svg)

$$
\begin{align}
\nabla_{\theta} \log P(\tau | \theta) &= \cancel{\nabla_{\theta} \log \rho_0 (s_0)} + \sum_{t=0}^{T} \bigg( \cancel{\nabla_{\theta} \log P(s_{t+1}|s_t, a_t)}  + \nabla_{\theta} \log \pi_{\theta}(a_t |s_t)\bigg) \\
&= \sum_{t=0}^{T} \nabla_{\theta} \log \pi_{\theta}(a_t |s_t)
\end{align}
$$

- Putting it all together, we derive the following:

![](https://spinningup.openai.com/en/latest/_images/math/b5e135d2ae389147267372abc1c5b20e644ec881.svg)

$$
\begin{align*}
\nabla_{\theta} J(\pi_{\theta}) &= \nabla_{\theta} \underset{\tau \sim \pi_{\theta}}{E}[R(\tau)] & \\
&= \nabla_{\theta} \int_{\tau} P(\tau|\theta) R(\tau) & \text{Expand expectation} \\
&= \int_{\tau} \nabla_{\theta} P(\tau|\theta) R(\tau) & \text{Bring gradient under integral} \\
&= \int_{\tau} P(\tau|\theta) \nabla_{\theta} \log P(\tau|\theta) R(\tau) & \text{Log-derivative trick} \\
&= \underset{\tau \sim \pi_{\theta}}{E}[\nabla_{\theta} \log P(\tau|\theta) R(\tau)] & \text{Return to expectation form} \\
\therefore \nabla_{\theta} J(\pi_{\theta}) &= \underset{\tau \sim \pi_{\theta}}{E}[\sum_{t=0}^{T} \nabla_{\theta} \log \pi_{\theta}(a_t |s_t) R(\tau)] & \text{Expression for grad-log-prob}
\end{align*}
$$

-  If we collect a set of trajectories $\mathcal{D} = \{\tau_i\}_{i=1,...,N}$,  the policy gradient can be estimated with

$$
\hat{g} = \frac{1}{|\mathcal{D}|} \sum_{\tau \in \mathcal{D}} \sum_{t=0}^{T} \nabla_{\theta} \log \pi_{\theta}(a_t |s_t) R(\tau),
$$

where D is the number of trajectories in $\mathcal{D}$ (here, N).

- 这是来自B站[小圆脸宝宝](https://space.bilibili.com/90303434/?spm_id_from=333.788.upinfo.detail.click)的推导

![](index/2026-03-17-10-14-13-policy_gradient_derivation.png)

# SARSA and Q-Learning

![](index/2026-03-13-10-10-03-image.png)

# 仿真环境-迷宫

![](https://github.com/YutaroOgawa/Deep-Reinforcement-Learning-Book/raw/master/movies/2_2_maze_random.gif)

# Resources

- [大白话强化学习之 Policy Gradient（公式推导）](https://www.bilibili.com/video/BV1wo9VYDEHy?spm_id_from=333.788.videopod.sections&vd_source=f6aa186edd20e449545aecf6d36f2e08) https://github.com/seeingrain/minimal_policy_gradient

- OpenAI 的 Spinning Up in Deep RL：[Welcome to Spinning Up in Deep RL! — Spinning Up documentation](https://spinningup.openai.com/en/latest/)

- [Stevensong铁维](https://www.bilibili.com/video/BV1LL411w7SV?spm_id_from=333.788.recommend_more_video.6&trackid=web_related_0.router-related-2479604-qrth5.1773281674488.582&vd_source=f6aa186edd20e449545aecf6d36f2e08) 邱锡鹏老师书的讲解

- [王树森-深度强化学习-DRL](https://www.bilibili.com/video/BV12o4y197US/?spm_id_from=333.337.search-card.all.click&vd_source=f6aa186edd20e449545aecf6d36f2e08)

- https://github.com/wangshusen/DRL/tree/master 王树森老师资料

- https://deepreinforcementlearningbook.org/

- [大白话03一文理清强化学习RL基本原理 | 原理图解+公式推导](https://www.bilibili.com/video/BV1rooaYVEk8/?spm_id_from=333.1387.upload.video_card.click&vd_source=f6aa186edd20e449545aecf6d36f2e08)

- https://github.com/deep-reinforcement-learning-book

- Reinforcement Learning Book: https://www.dbooks.org/reinforcement-learning-0262039249/

- David Silver 博士的 UCL 公开课：http://www0.cs.ucl.ac.uk/staff/d.silver/web/Teaching.html

- DeepMind 和 UCL 的DL、RL课程：https://www.youtube.com/playlist?list=PLqYmG7hTraZDNJre23vqCGIVpfZ_K2RZs

- Sergey Levine 的DRL课程：http://rail.eecs.berkeley.edu/deeprlcourse/

- [CS 185/285 Resources](http://rail.eecs.berkeley.edu/deeprlcourse/resources/#prev-off)

- 关于深度强化学习良心paper：https://arxiv.org/abs/1810.06339

- [李宏毅老师_强化学习_bilibili](https://www.bilibili.com/video/BV1XP4y1d7Bk/?spm_id_from=333.337.search-card.all.click&vd_source=f6aa186edd20e449545aecf6d36f2e08)
