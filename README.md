# docker-aone

让天翼云开发的**非自由**的零信任客户端 AOne 运行在 docker 中，提供 [socks5 和 http 代理](doc/usage.md#代理服务)服务和[网关](doc/usage.md#ip-forward)供宿主机连接使用。

本项目基于 AOne 官方"Linux"版的 deb 包，该 deb 包的版权归中国电信（China Telecom）所有，请不要滥用本项目。本项目**不是**天翼云官方项目。

本项目基于深信服 [docker-atrust](https://github.com/Hagb/docker-easyconnect) 方案重构。

> 历史变更信息请参见 [CHANGELOG.md](CHANGELOG.md)。

**招募项目维护者。**

欢迎批评、指正，提交 issue、PR，包括但不仅限于 bug、各种疑问、代码和文档的改进。

详细用法见于 [doc/usage.md](doc/usage.md)，常见问题见于 [doc/faq.md](doc/faq.md)，自行构建可参照构建说明 [doc/build.md](doc/build.md)。

## 简明使用步骤

使用下述方式登录后，可以通过 `127.0.0.1:1080`、`127.0.0.1:8888` 分别访问 [socks5 和 http 代理](doc/usage.md#代理服务)。

### 图形界面版 AOne（amd64 架构）

1. [安装Docker并运行](https://docs.docker.com/get-docker/)；
2. 在终端输入：`docker run --rm --device /dev/net/tun --cap-add NET_ADMIN -ti -e PASSWORD=xxxx -e URLWIN=1 -v $HOME/.aone-data:/root -p 127.0.0.1:5901:5901 -p 127.0.0.1:1080:1080 -p 127.0.0.1:8888:8888 --sysctl net.ipv4.conf.default.route_localnet=1 openfreex/docker-aone:2.28.3`（末尾 AOne 版本号 `2.28.3` 请根据实际情况修改）；
3. 使用 vnc 客户端连接 vnc，地址：`127.0.0.1`，端口：`5901`，密码：`xxxx`；
4. 成功连上后你应该能看到 AOne 的登录窗口；若需要 web 登录，在宿主机的浏览器打开 AOne 弹出的网址登录即可；
5. 若必须经过 web 界面登录，你可以使用内置 chromium 版镜像，启动命令需加上 `-e CHROMIUM=1`，详见 [构建带有chromium的VNC镜像](doc/build.md#构建带有-chromium-的-VNC-镜像)。

## 拉取

### 从 Docker Hub 上直接获取：

```
docker pull openfreex/docker-aone:TAG
```

其中 TAG 可以是如下值（不带 VNC 服务端的 image 比带 VNC 服务端的 image 小）：

- `2.28.3`: 带 VNC 服务端的 `2.28.3` 版 image
- `latest`: 默认值，指向最新版本的带 VNC 服务端的 image

## AOne 安装目录说明

- AOne 客户端安装在 `/opt/AOne/`，由 deb 包安装；
- 主程序：`/opt/AOne/AOne`（Electron 应用）；
- 后台守护进程：`/opt/AOne/resources/bin/ctEAO`；
- 配置文件：`/opt/AOne/resources/conf/`，容器启动时被符号链接到 `/root/conf/`；
- 升级脚本：`/opt/AOne/resources/bin/upgrade.sh`、`/opt/AOne/resources/bin/uninst_cps.sh`；
- systemd unit：`/opt/AOne/resources/bin/aone.service`（容器内不使用 systemd）。

## 其他相关项目

- 深信服原版：[docker-easyconnect](https://github.com/Hagb/docker-easyconnect)（支持 EasyConnect 与 aTrust）
- 深信服 aTrust 客户端：[docker-atrust](https://github.com/Hagb/docker-easyconnect) 同源项目
- 浏览器 web 端零信任：[easy-novnc](https://github.com/pgaskin/easy-novnc)

## 版权及许可证

> Copyright © 2024 contributors
>
> This work is free. You can redistribute it and/or modify it under the  
> terms of the Do What The Fuck You Want To Public License, Version 2,  
> as published by Sam Hocevar. See the COPYING file for more details. 
>
>        DO WHAT THE FUCK YOU WANT TO PUBLIC LICENSE  
>                    Version 2, December 2004  
>
> Copyright (C) 2004 Sam Hocevar <sam@hocevar.net>  
>
> Everyone is permitted to copy and distribute verbatim or modified  
> copies of this license document, and changing it is allowed as long  
> as the name is changed.  
>  
>            DO WHAT THE FUCK YOU WANT TO PUBLIC LICENSE  
>   TERMS AND CONDITIONS FOR COPYING, DISTRIBUTION AND MODIFICATION  
>  
>  0. You just DO WHAT THE FUCK YOU WANT TO.
