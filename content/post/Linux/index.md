
+++
author = "Yubao"
title = "Linux使用技巧"
date = "2022-03-10"
description = "Linux使用技巧"
image = "img/cover.jpg"
tags = [
    "Linux",
]
archives = ["2022/03"]
draft = true
+++

# 查看各文件大小

```sh
du -h --max-depth=1
```

# 查看剩余空间

```sh
~ df . -h
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme1n1p6  492G  457G  9.6G  98% /
```

# Kernel

```sh
sudo add-apt-repository ppa:cappelikan/ppa
sudo apt update
sudo apt install mainline
```

- https://askubuntu.com/questions/700214/how-do-i-install-an-old-kernel





# Samba

```sh
sudo vim /etc/samba/smb.conf 

sudo /etc/init.d/smbd restart

sudo ufw allow samba
```

- [How to Install Samba in Ubuntu](https://phoenixnap.com/kb/ubuntu-samba)

# Apt

- sudo vim /etc/apt/apt.conf

```sh
Acquire::http::proxy "http://109.105.1.52:8080";
Acquire::https::proxy "http://109.105.1.52:8080";

Acquire::AllowInsecureRepositories true;

Acquire::https::Verify-Peer false;
```

- error

```sh
~ sudo add-apt-repository ppa:jonathonf/vim

[sudo] password for yubao: 
Cannot add PPA: 'ppa:~jonathonf/ubuntu/vim'.
ERROR: '~jonathonf' user or team does not exist.
```

Solution:

``sudo -E add-apt-repository ppa:jonathonf/vim``

``sudo  -E, --preserve-env            preserve user environment when running command``

# sshfs

```sh
sudo apt-get install sshfs
sudo sshfs -o root@xxx.xxx.xxx.xxx:/ /mnt/droplet
```

# Linux Mount Windows

## Method1: mount

- prepare

```sh
sudo apt install cifs-utils
```

- Windows side: share folder "Share"
- Linux side:

```sh
 sudo mount -t cifs -o domain="corp",username="yubao.liu",password="Srcbj" //109.105.32.96/Share /mnt/winshare
```

## Method2: smbclient

```sh
smbclient --user=corp/yubao.liu //109.105.32.96/Share
```

## Bug solutions

- read-only

```
mount: /mnt/winshare: cannot mount //109.105.32.96/Share read-only.
```

solution:

```sh
sudo apt install cifs-utils
```

# Docker

```
ocker --tlsverify=false

docker build --build-arg HTTP_PROXY="http://proxy.example.com:3128" .
docker run --env HTTP_PROXY="http://proxy.example.com:3128" redis
```

## docker login

~/.docker/config.json

```sh
{
 "proxies": {
   "default": {
     "httpProxy": "http://proxy.example.com:3128",
     "httpsProxy": "https://proxy.example.com:3129",
     "noProxy": "*.test.example.com,.example.org,127.0.0.0/8"
   }
 }
}
```

Error msg:
```sh
docker: Error response from daemon: Get https://registry-1.docker.io/v2/: net/http: request canceled while waiting for connection (Client.Timeout exceeded while awaiting headers).
```

在等待报头时超时，  请求在等待连接时被取消(客户端)。Docker 默认的源为国外官方源，下载速度较慢，可改为国内镜像源

sudo vim /etc/docker/daemon.json

```sh
{
        "registry-mirrors": ["http://hub-mirror.c.163.com", "https://registry.docker-cn.com"],
        "insecure-registries": ["harbor.test.com", "registry.cn-shenzhen.aliyuncs.com"],
        "max-concurrent-downloads": 10
}

```

"registry-mirrors": ["https://docker.mirrors.ustc.edu.cn/","https://hub-mirror.c.163.com","https://registry.docker-cn.com"], 

Possible source lists:

- 网易  http://hub-mirror.c.163.com
- 中国科技大：https://docker.mirrors.ustc.edu.cn
- 阿里云    https://pee6w651.mirror.aliyuncs.com

Restart the docker

```sh
systemctl daemon-reload
systemctl restart docker
```
Refer: [修改docker镜像源，解决docker: Error response from daemon](https://blog.csdn.net/qq_37189082/article/details/100047697)

## Add Current user to Docker group

```sh
sudo usermod -aG docker $USER
```

## Stop docker service

```sh
Warning: Stopping docker.service, but it can still be activated by:
  docker.socket
```



```sh
sudo systemctl stop docker.socket
sudo systemctl stop docker.service

# 启动 docker 服务
sudo systemctl daemon-reload
sudo systemctl restart docker.service
```



## others

```sh
docker run -e NODE_TLS_REJECT_UNAUTHORIZED=0
```



# Pip

pip.ini

pip install --proxy [https://your-proxy:port](https://your-proxy:port/) pandas

```
pip3 install numpy -i https://pypi.tuna.tsinghua.edu.cn/simple
```

```sh
[global]
index-url=https://pypi.tuna.tsinghua.edu.cn/simple 
[install]  
trusted-host=pypi.tuna.tsinghua.edu.cn
disable-pip-version-check = true  
timeout = 6000 

proxy=http://109.105.1.52:8080
proxys=https://109.105.1.52:8080
```

# conda

- Install

  https://docs.anaconda.com/free/anaconda/install/linux/

```sh
curl -O https://repo.anaconda.com/archive/Anaconda3-2023.09-0-Linux-x86_64.sh
```



```sh
conda create --name <env_name> python=3.8
```



- config: ``~/.condarc``

```sh
conda create -n ngp python=3.9
conda activate ngp
pip install -r requirements.txt
```

- error:

```sh
ERROR conda.auxlib.logz:stringify(163): Expecting value: line 1 column 1
```

solve:

```sh
conda clean -i
```

- upgrade conda

```sh
conda update -n base -c defaults conda
```



- Uninstall

```sh
conda install anaconda-clean
anaconda-clean --yes
```



# git

apt install gnutls-bin
sudo apt install openssl
sudo apt-get install git-all

```sh
git config --global http.postBuffer 15000000000
git config --global https.postBuffer 15000000000

git config --global http.sslVerify false
git config --local --unset http.postBuffer
```

Cleans and resets a git repo and its submodules

```sh
git clean -xfd
git submodule foreach --recursive git clean -xfd
git reset --hard
git submodule foreach --recursive git reset --hard
git submodule update --init --recursive
```



git clone https://github.com/hardhackerlabs/oh-my-nvim.git ~/.config/nvimsh



# fcitx

```sh
sudo apt install fcitx-table-wbpy
```

# ubuntu20.04下载DV inivation软件

```sh
sudo add-apt-repository ppa:inivation-ppa/inivation
sudo apt-get update
sudo apt-get install dv-gui
```

# Cuda

https://developer.nvidia.com/cuda-downloads?target_os=Linux&target_arch=x86_64&Distribution=Ubuntu&target_version=20.04&target_type=deb_local

- Cuda 11.5.1

```sh
wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2004/x86_64/cuda-ubuntu2004.pin
sudo mv cuda-ubuntu2004.pin /etc/apt/preferences.d/cuda-repository-pin-600
wget https://developer.download.nvidia.com/compute/cuda/11.5.1/local_installers/cuda-repo-ubuntu2004-11-5-local_11.5.1-495.29.05-1_amd64.deb
sudo dpkg -i cuda-repo-ubuntu2004-11-5-local_11.5.1-495.29.05-1_amd64.deb
sudo apt-key add /var/cuda-repo-ubuntu2004-11-5-local/7fa2af80.pub
sudo apt-get update
sudo apt-get -y install cuda
```

- Cuda 12.0

```sh
wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2004/x86_64/cuda-ubuntu2004.pin
sudo mv cuda-ubuntu2004.pin /etc/apt/preferences.d/cuda-repository-pin-600
wget https://developer.download.nvidia.com/compute/cuda/12.0.0/local_installers/cuda-repo-ubuntu2004-12-0-local_12.0.0-525.60.13-1_amd64.deb
sudo dpkg -i cuda-repo-ubuntu2004-12-0-local_12.0.0-525.60.13-1_amd64.deb
sudo cp /var/cuda-repo-ubuntu2004-12-0-local/cuda-*-keyring.gpg /usr/share/keyrings/
sudo apt-get update
sudo apt-get -y install cuda
```

- Cuda12.3

```sh
wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2004/x86_64/cuda-ubuntu2004.pin
sudo mv cuda-ubuntu2004.pin /etc/apt/preferences.d/cuda-repository-pin-600
wget https://developer.download.nvidia.com/compute/cuda/12.3.0/local_installers/cuda-repo-ubuntu2004-12-3-local_12.3.0-545.23.06-1_amd64.deb
sudo dpkg -i cuda-repo-ubuntu2004-12-3-local_12.3.0-545.23.06-1_amd64.deb
sudo cp /var/cuda-repo-ubuntu2004-12-3-local/cuda-*-keyring.gpg /usr/share/keyrings/
sudo apt-get update
sudo apt-get -y install cuda-toolkit-12-3
```



# ROS

## rosdep update
```sh
 rosdep update
reading in sources list data from /etc/ros/rosdep/sources.list.d
ERROR: unable to process source [https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/osx-homebrew.yaml]:
        <urlopen error _ssl.c:1114: The handshake operation timed out> (https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/osx-homebrew.yaml)
ERROR: unable to process source [https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/base.yaml]:
        <urlopen error _ssl.c:1114: The handshake operation timed out> (https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/base.yaml)
ERROR: unable to process source [https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/python.yaml]:
        <urlopen error _ssl.c:1114: The handshake operation timed out> (https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/python.yaml)
ERROR: unable to process source [https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/ruby.yaml]:
        <urlopen error _ssl.c:1114: The handshake operation timed out> (https://raw.githubusercontent.com/ros/rosdistro/master/rosdep/ruby.yaml)
ERROR: unable to process source [https://raw.githubusercontent.com/ros/rosdistro/master/releases/fuerte.yaml]:
        Failed to download target platform data for gbpdistro:
        <urlopen error _ssl.c:1114: The handshake operation timed out>
Query rosdistro index https://raw.githubusercontent.com/ros/rosdistro/master/index-v4.yaml
ERROR: error loading sources list:
        <urlopen error <urlopen error _ssl.c:1114: The handshake operation timed out> (https://raw.githubusercontent.com/ros/rosdistro/master/index-v4.yaml)>
```

- Solution 1:
```sh
sudo vim /etc/resolv.conf
```

Add:

```sh
nameserver 8.8.8.8
nameserver 8.8.4.4
```
```sh
sudo apt update
```
- Solution2:
Modify:
```sh
/usr/lib/python3/dist-packages/rosdep2/gbpdistro_support.py
DOWNLOAD_TIMEOUT = 15.0
```
- Solution 3:

certificate problem

```sh
sudo apt install ca-certificates
```
- Solution 4:

Sync the time

```sh
sudo apt install ntpdate
sudo ntpdate cn.pool.ntp.org
sudo hwclock --systohc
```
ntpdate is replaced by timesyncd in the latest ubuntu, therefore, you don't need to install it

- Solution 5:

sudo vim /usr/lib/python3/dist-packages/rosdep2/sources_list.py

```sh
import ssl
ssl._create_default_https_context = ssl._create_unverified_context
```

Error:
```sh
➜  ~ rosdep update
reading in sources list data from /etc/ros/rosdep/sources.list.d
Hit file:///etc/ros/rosdep/osx-homebrew.yaml
Hit file:///etc/ros/rosdep/base.yaml
Hit file:///etc/ros/rosdep/python.yaml
Hit file:///etc/ros/rosdep/ruby.yaml
ERROR: unable to process source [file:///etc/ros/rosdep/fuerte.yaml]:
        Failed to download target platform data for gbpdistro:
                <urlopen error [SSL: CERTIFICATE_VERIFY_FAILED] certificate verify failed: EE certificate key too weak (_ssl.c:1131)>
                Query rosdistro index file:///etc/ros/rosdep/index-v4.yaml
                Skip end-of-life distro "ardent"
                Skip end-of-life distro "bouncy"
                Skip end-of-life distro "crystal"
                Skip end-of-life distro "dashing"
                Skip end-of-life distro "eloquent"
                Add distro "foxy"
                ERROR: error loading sources list:
                        <urlopen error <urlopen error [Errno 2] No such file or directory: '/etc/ros/rosdep/foxy/distribution.yaml'> (file:///etc/ros/rosdep/foxy/distribution.yaml)>
```

# Android

```sh
pluginManagement {
    repositories {
        maven { 
			url 'https://----/artifactory/google-maven-remote'
			allowInsecureProtocol = true
			}
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        maven { 
			url 'https://---/artifactory/google-maven-remote' 
			allowInsecureProtocol = true
			}
    }
```

# Wget

```sh
echo "check-certificate = off" >> ~/.wgetrc
```

# Curl

```sh
curl -k [URL]
curl --insecure [URL]
```

# Vim

- nvim

```sh
git clone https://github.com/hardhackerlabs/oh-my-nvim.git ~/.config/nvim
```

- Install latest vim

```sh
sudo -E add-apt-repository ppa:jonathonf/vim
sudo apt update
```

