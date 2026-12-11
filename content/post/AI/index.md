+++
author = "milaiai"
title = "AI"
date = "2024-08-31"
description = "AI"
tags = [
    "LLM",
]
categories = [
    "AI",
]
draft = true
+++

# Overview

- https://www.noble.ai/

- Scaling law 幂律： 对大模型数据量、算力之间的最优分配
  
  1.Claude官网：https://claude.ai/
  2.Cursor：https://www.cursor.com/
  3.Merlin：https://www.getmerlin.in/ja
  4.Chatbot Arena：https://lmarena.ai/
  5.Poe：https://poe.com/

# Ollama

- ollama models: https://ollama.com/search

## connect via local network

```shell
systemctl edit ollama.service
```

- 在 [Service] 部分下为每个环境变量添加一行 Environment：

```shell
[Service]
Environment="OLLAMA_HOST=0.0.0.0"
Environment="OLLAMA_ORIGINS=*"
```

- 重新加载 systemd 并重启 Ollama：

```shell
systemctl daemon-reload
systemctl restart ollama
```

# Claude Code

- https://code.claude.com/docs/en/overview

# AnyRouter

- https://zhuanlan.zhihu.com/p/1926926420204066066

# AnythingLLM

- [Download AnythingLLM for Desktop](https://anythingllm.com/desktop)

# LM Studio

- https://lmstudio.ai/

# 机器人公司

- 小米
- 华为
- 宇树
- 上海人工智能实验室
- 北京人形机器人创新中心
- 智元
- 银河通用机器人
- 逐迹动力
- 有鹿机器人
- 谷歌
- 微软

# References

- [如何将 Chatbox 连接到远程 Ollama 服务：逐步指南]([如何将 Chatbox 连接到远程 Ollama 服务：逐步指南 - Chatbox 帮助中心：指南与常见问题](https://chatboxai.app/zh/help-center/connect-chatbox-remote-ollama-service-guide))
- [2026 年最佳 Ollama 客户端：Top 5 工具](https://askimo.chat/zh/blog/best-ollama-clients-2026/)