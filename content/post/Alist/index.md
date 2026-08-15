+++
categories = [
    "Tools",
]
author = "Yubao"
title = "Alist"
date = "2025-01-10"
description = "Alist"
image =  "https://alistgo.com/logo.svg"
tags = [
    "Tools",
    "Database",
]
archives = ["2025/01"]
draft = false
+++


# Install

- Get docker compose form https://github.com/AlistGo/alist/tree/main
- Start
```sh
~/alist$ docker-compose up
WARN[0000] /home/ubuntu/alist/docker-compose.yml: the attribute `version` is obsolete, it will be ignored, please remove it to avoid potential confusion
[+] Running 2/2
 ✔ Network alist_default  Created                                                                0.3s
 ✔ Container alist        Created                                                                0.2s
Attaching to alist
alist  | INFO[2025-07-28 08:34:28] reading config file: data/config.json
alist  | INFO[2025-07-28 08:34:28] config file not exists, creating default config file
alist  | INFO[2025-07-28 08:34:28] load config from env with prefix:
alist  | INFO[2025-07-28 08:34:28] init logrus...
alist  | INFO[2025-07-28 08:34:28] Successfully created the admin user and the initial password is: IJ4K0Jng
alist  | INFO[2025-07-28 08:34:28] init tool Thunder success: ok
alist  | WARN[2025-07-28 08:34:28] init tool Transmission failed: failed get transmission version: can't get session values: 'session-get' rpc method failed: failed to execute HTTP request: Post "http://localhost:9091/transmission/rpc": dial tcp [::1]:9091: connect: connection refused
alist  | INFO[2025-07-28 08:34:28] init tool 115 Cloud success: ok
alist  | WARN[2025-07-28 08:34:28] init tool aria2 failed: failed get aria2 version: Post "http://localhost:6800/jsonrpc": dial tcp [::1]:6800: connect: connection refused
alist  | INFO[2025-07-28 08:34:28] init tool SimpleHttp success: ok
alist  | INFO[2025-07-28 08:34:28] init tool PikPak success: ok
alist  | WARN[2025-07-28 08:34:28] init tool qBittorrent failed: Post "http://localhost:8080/api/v2/auth/login": dial tcp [::1]:8080: connect: connection refused
alist  | INFO[2025-07-28 08:34:28] start HTTP server @ 0.0.0.0:5244

```
- Enable port: 5244 and 5245
- Access
```sh
IP:5244
```
- Check login user and password from log when run docker-compose first time
- 如需申请SSL证书，可先在SSL选项中申请证书，然后在设置反向代理。或者设置反向代理之后，关闭反向代理功能，申请SSL证书后再次开启代理。
 
- Webdav: https://[domin]/dav
 
# Add Storage
- See https://alistgo.com/zh/guide/drivers/onedrive.html
 
## Add Onedrive

- 首先打开 https://alistgo.com/tool/onedrive/request

![alt text](image.png)

- Create client
- Get Refresh tocken
- Add to Alist: https://alistgo.com/zh/guide/drivers/onedrive.html#%E9%BB%98%E8%AE%A4%E4%BD%BF%E7%94%A8%E7%9A%84%E4%B8%8B%E8%BD%BD%E6%96%B9%E5%BC%8F

## PicGo

- 选择【图床设置】-填写alist设置
- alist版本选择：3（我安装的是v3）
- alist地址：填写访问网盘的地址即可
- 上传路径：填写设置好的路径即可，我这边是/drawingbed
- 管理员token：在alist管理界面的【设置】-【其他】-【令牌】
- 还需要注意这一点设置，不然后不了，对于V3版本的alist，需要关闭【签名所有】

# References

- [Typora+PicGo+Alist 私人图床教程](https://blog.csdn.net/whale0306/article/details/128870341)
- [OpenList](https://github.com/OpenListTeam/OpenList/tree/main)
