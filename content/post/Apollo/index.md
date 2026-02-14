+++
author = "Yubao"
title = "Apollo"
date = "2025-08-31"
description = "Apollo"
tags = [
 "apollo",
]
categories = [
 "apollo",
]
image = "https://github.com/openai/CLIP/blob/main/CLIP.png"
archives = ["2025/08"]
draft = false
+++

# Install

- Environment
  
  - Ubuntu 20.04

- Aadd appolo source

```shell
# 添加 Apollo 软件源密钥
curl -sSL https://apollo-pkg-beta.cdn.bcebos.com/neo/beta/key/deb.gpg.key | sudo apt-key add -

# 添加软件源
echo "deb https://apollo-pkg-beta.cdn.bcebos.com/neo/beta bionic main" | sudo tee /etc/apt/sources.list.d/apollo.list
```

- Install DreamView

```shell
sudo apt install apollo-neo-dreamview-dev && sudo apt install apollo-neo-monitor-dev
```

- Start DreamView

```shell
aem bootstrap start --plus
```

- Get datasetk
  
  ```sh
  wget https://apollo-system.cdn.bcebos.com/dataset/6.0_edu/demo_3.5.record
  ```

- 播放 Apollo 的演示包
  
  ```sh
  cyber_recorder play -f demo_3.5.record --loop
  ```

- get map

```shell
buildtool map get sunnyvale
```

# Reference

- [Install apollo](https://apollo.baidu.com/community/Apollo-Homepage-Document?doc=BYFxAcGcC4HpYIbgPYBtXIHQCMEEsATAV0wGNkBbWA5UyRFdZWVBEAU0hFgoIH0adPgCY%2BADwCiAVnEBBCeIAcATnETFcgMxKZkgGxKAwkoDsa3YoAi45WdGSLxsYt0SzY%2BXICMa98oAMSgYALF7%2B2NhemsLBJsrCYZqKwors7AikBIp6miYmpFJSXpigFKhAA)

- [Apollo开发者社区](https://apollo.baidu.com/community/article/84)
