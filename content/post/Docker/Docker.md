+++
author = "Yubao"
title = "Docker Proxy Setting"
date = "2024-01-10"
description = "Docker Proxy Setting"
image =  "https://www.runoob.com/wp-content/uploads/2016/05/0_Uw0RmvCbgHBkZfi1.png"
tags = [
"Docker",
]
archives = ["2024/01"]
draft = false
+++

# Portainer

- [Portainer - Docker 可视化管理面板](https://www.portainer.cn/)

# commands

- How to restart docker

```sh
sudo systemctl daemon-reload
sudo systemctl restart docker
```

- remove all images and containers

```sh
docker rm $(docker ps -a -q)
docker rmi $(docker images -q)
```

- Nvidia docker:
  https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html

# Docker Proxy

Sometimes we need to download the developing packages from the external Network when do the research.
However, I found I cannot let docker access the proxy depoloyed on my host machine especially in the build stage, such as "docker-compose build".

Usually the proxy on the host can be used when the container is up (docker-compose up).

* Check the IP address on your host. Use the IP like "192.168.1.7", rather than "127.0.0.1". Because "127.\*" is inside the docker container. A temperary docker container is used when you build the docker image.

* Let the proxy server listen the IP and port, "192.168.1.7"  that you set in the previous step. By default, the proxy server only can listen "127.0.0.1". **Note: this is the reason why I failed in the past.**
- docker-compose example

```sh
version: '2.3'
services:
  proxy:
    image: yubaoliu/proxy
    build:
        context: .
        dockerfile: Dockerfile
        args:
            http_proxy: $http_proxy
            https_proxy: $https_proxy
    runtime: nvidia
    stdin_open: true
    tty: true
    privileged: true
    command: xterm
    network_mode: host
    environment:
        - DISPLAY
        - QT_X11_NO_MITSHM=1
        - http_proxy=$http_proxy
        - https_proxy=$https_proxy
    dns:
        - 8.8.8.8
        - 8.8.4.4
    volumes:
        - /tmp/.X11-unix:/tmp/.X11-unix:rw
        - ~/.Xauthority:/root/.Xauthority
```

- env example ``.env``

```sh
http_proxy=http://192.168.1.7:41091
https_proxy=http://192.168.1.7:41091
```

- Dockerfile example

```sh
FROM golang:1.12

RUN curl www.google.com --max-time 3
```

- How to test proxy

```sh
curl www.google.com --max-time 3
```

## Global config

This is a global config. Not suggested to use.

vim ~/.docker/config.json

```sh
{
 "proxies":
 {
   "default":
   {
     "httpProxy": "http://192.168.1.7:41091",
     "httpsProxy": "http://192.168.1.7:41091",
     "noProxy": ""
   }
 }
}
```

## Set Proxy inside the  Dockerfile

Not suggested to use.

```sh
FROM golang:1.12

ENV http_proxy "http://192.168.1.7:1087"
#ENV HTTP_PROXY "http://127.0.0.1:1087"
ENV https_proxy "http://192.168.1.7:1087"
#ENV HTTPS_PROXY "http://127.0.0.1:1087"

RUN curl www.google.com --max-time 3
```

## http-proxy.conf

```sh
sudo vim /etc/systemd/system/docker.service.d/http-proxy.conf 

[Service] 
Environment="HTTP_PROXY=http://192.168.18.61:2080" 
Environment="HTTPS_PROXY=http://192.168.18.61:2080"

sudo systemctl daemon-reload 
sudo systemctl restart docker 
sudo systemctl show --property=Environment docker
```

## Use build-arg

```sh
docker build -t anguiao/nginx-brotli . --build-arg http_proxy=http://172.21.0.9:8118 --build-arg https_proxy=http://172.21.0.9:8118
```

注意：在写代理地址时，不可写成 127.0.0.1 或者 localhost，应使用宿主机的 IP。我这里使用的是宿主机的内网 IP，可根据网络环境进行适当的改动。

## docker.service.d

mkdir /etc/systemd/system/docker.service.d

```sh
[Service]
 # NO_PROXY is optional and can be removed if not needed
 # Change proxy_url to your proxy IP or FQDN and proxy_port to your proxy port
 # For Proxy server which require username and password authentication, just add the proper username and password to the URL. (see example below)

 # Example without authentication
 Environment="HTTP_PROXY=http://proxy_url:proxy_port" "NO_PROXY=localhost,127.0.0.0/8"

 # Example with authentication
 Environment="HTTP_PROXY=http://username:password@proxy_url:proxy_port" "NO_PROXY=localhost,127.0.0.0/8"
```

# references

* [使用代理构建 Docker 镜像](https://blog.anguiao.com/archives/use-proxy-when-building-docker-image.html)
* [docker build时怎么用http proxy代理?](https://segmentfault.com/q/1010000004613949)

# Problems

- Network problem
  Q:

```sh
docker run hello-world
Unable to find image 'hello-world:latest' locally
docker: Error response from daemon: Get "https://registry-1.docker.io/v2/": context deadline exceeded (Client.Timeout exceeded while awaiting headers).
See 'docker run --help'.
```

A: 
set proxy, Check proxy configure

```sh
>docker info
...
HTTP Proxy: http://192.168.18.61:2080
HTTPS Proxy: http://192.168.18.61:2080
...
```

- Nvidia docker
  
  ```sh
  ERROR: for ubuntu24  Cannot start service ubuntu24-cuda12: failed to create task for container: failed to create shim task: OCI runtime create failed: runc create failed: unable to start container process: error during container init: error running prestart hook #0: exit status 1, stdout: , stderr: Auto-detected mode as 'legacy'
  nvidia-container-cli: requirement error: unsatisfied condition: cuda>=12.9, please update your driver to a newer version, or use an earlier cuda container: unknown
  ```
  
  A:
  check CUDA version
  
  ```sh
  >nvcc --version
  nvcc: NVIDIA (R) Cuda compiler driver
  Copyright (c) 2005-2021 NVIDIA Corporation
  Built on Thu_Nov_18_09:45:30_PST_2021
  Cuda compilation tools, release 11.5, V11.5.119
  Build cuda_11.5.r11.5/compiler.30672275_0
  ```