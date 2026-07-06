# 构建说明

本项目提供以下两类镜像：

- `Dockerfile`: 带 VNC 的图形界面版（默认 VNC 显示 AOne 前端）
- `Dockerfile.build`: 构建基础工具链（fake-hwaddr、fake-getlogin、tinyproxy-ws、novnc）的多阶段构建文件

AOne 客户端在容器中不依赖 EasyConnect 等命令行工具，也未使用 qemu-user 模拟执行。

> 与 docker-atrust 的差异、删除的文件、依赖项变化等详见根目录的 [CHANGELOG.md](../CHANGELOG.md)。

## 构建参数

- `EC_HOST`: 客户端 deb 包的架构，默认为空表示 deb 包架构与容器运行的架构一致；以 Debian 包管理器的架构名可准，可选项为：`aarch64`、`amd64`、`armel`、`armhf`、`i386`、`mips64el`。AOne 客户端运行在 `amd64` 架构时无需设定。
- `MIRROR_URL`: Debian 镜像站，默认为 <http://ftp.cn.debian.org/debian/>，设为空则使用默认镜像站
- `VPN_DEB_PATH`: 默认为空。非空时表示 `VPN_URL` 是一个 zip 包的地址，而 `VPN_DEB_PATH` 则是 zip 包中的 deb 包的路径。
- `VPN_URL`（仅适用于图形界面版）: AOne 的 deb 包地址或本地相对路径。各版本的构建参数可见于 [../build-args/](../build-args/)。
- `http_proxy`: 默认为空，不为空时 http 协议的连接走该代理，注意若代理 ip 为本机 `127.0.0.1` 时，需要在 build 命令后加上参数 `--network host` 。
- `https_proxy`: 同上，不为空时 https 协议走该代理。
- `CHROMIUM`: 默认为空，不为空时，将安装 chromium，用于 web 认证。

### `Dockerfile.build` 构建参数

- `EC_HOST`: AOne deb 包的架构，同上文
- `MIRROR_URL`: Debian 镜像站，同上文
- `http_proxy`: 同上文
- `https_proxy`: 同上文
- `TINYPROXY_COMMIT`: 构建支持 websocket 的 [tinyproxy](https://github.com/tinyproxy/tinyproxy) 的 commit.
- `NOVNC_METHOD`: 提供 noVNC 服务的方式，默认为 `min-size`，可选选项有

    - `min-size`: 最小化镜像体积的方式，通过 busybox、tinyproxy 和 [C 语言版的 websockify](https://github.com/novnc/websockify-other) 来实现
    - `easy-novnc`: 使用 [easy-novnc](https://github.com/pgaskin/easy-novnc)，由 easy-novnc 直接提供所有所需服务

## 从 Dockerfile 构建

### 带 VNC 服务端

``` bash
git clone https://github.com/openfree-x/docker-aone.git
cd docker-aone
docker image build $(cat build-args/aone-2.28.3-amd64.txt) -f Dockerfile.build -t openfree-x/docker-aone:build .
docker image build $(cat build-args/aone-2.28.3-amd64.txt) --tag openfree-x/docker-aone:2.28.3 -f Dockerfile .
```

`build-args/aone-2.28.3-amd64.txt` 中默认 `VPN_URL=./aone-pack/20260415004354-AOne-2.28.3-Ubuntu-X64-release-20260413181101.deb`。
也可使用 HTTP(S) 链接代替：

```bash
docker image build --build-arg VPN_URL=https://your-mirror/aone.deb -f Dockerfile -t openfree-x/docker-aone:2.28.3 .
```

### 构建带有 chromium 的 VNC 镜像

(使用本机代理)

```bash
git clone https://github.com/openfree-x/docker-aone.git
cd docker-aone
docker image build --network host $(cat build-args/aone-2.28.3-amd64.txt) --build-arg http_proxy=${http_proxy} --build-arg https_proxy=${https_proxy} --build-arg MIRROR_URL="http://mirrors.ustc.edu.cn/debian/" -f Dockerfile.build -t openfree-x/docker-aone:build .
docker image build --network host $(cat build-args/aone-2.28.3-amd64.txt) --build-arg http_proxy=${http_proxy} --build-arg https_proxy=${https_proxy} --build-arg CHROMIUM=1 --build-arg MIRROR_URL="http://mirrors.ustc.edu.cn/debian/" -f Dockerfile -t openfree-x/docker-aone:chromium .
```
