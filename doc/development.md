# 项目结构一览

```
docker-aone
├─ aone-pack:       AOne 官方 deb 包（构建时使用）
├─ build-args:      各个版本、架构的编译参数
│   ├─ aone-2.28.3-amd64.txt
│   └─ aone-amd64.txt
├─ build-scripts:   构建镜像过程中被 Dockerfile 调用的脚本
│   ├─ add-qemu.sh:        确定是否需要安装 qemu、需要安装哪些 qemu 软件包
│   ├─ config-apt.sh:      配置 apt 使用的镜像
│   ├─ get-echost-names.sh:确认容器的架构与 AOne 的架构及相关
│   └─ install-vpn-gui.sh: 安装 AOne 客户端本体
├─ doc:             文档
│   ├─ build.md
│   ├─ faq.md
│   ├─ route.md
│   └─ usage.md
├─ docker-compose.yml
├─ Dockerfile:      VNC 版镜像的 dockerfile
├─ Dockerfile.build: 构建 fake-hwaddr / fake-getlogin / tinyproxy-ws / novnc
├─ docker-root:     要添加到镜像根目录的静态文件
│   ├─ etc
│   │   ├─ danted.conf.sample:    danted 配置，容器启动时其副本会被进一步配置
│   │   ├─ tinyproxy.conf:        用于作为 http 代理的 tinyproxy 配置文件
│   │   └─ tinyproxy-novnc.conf:  用于转发（反代）novnc 的 tinyproxy 配置
│   └─ usr
│       ├─ bin
│       │   └─ xdg-open:          用于记录、弹出 AOne 弹出的 URL
│       ├─ local
│       │   └─ bin
│       │       ├─ detect-iptables.sh:  检测 iptables 应该使用 nft 还是 legacy
│       │       ├─ detect-route.sh:     确定策略路由的方式
│       │       ├─ get-vnc-clip.sh:     供用户调用以获取 VNC 剪贴板内容
│       │       ├─ novnc-easy-novnc.sh: 用 easy-novnc 启动 novnc（见 build.md）
│       │       ├─ novnc-min-size.sh:   用 min-size 方式启动 novnc
│       │       ├─ set-vnc-clip.sh:     供用户调用以设置 VNC 剪贴板内容
│       │       ├─ start-aone.sh:       启动 AOne 守护进程与前端
│       │       ├─ start.sh:            容器入口，初始化、启动多种服务及 AOne
│       │       ├─ test-aone-libs.sh:   用于开发，输出 AOne 本体缺失的库文件
│       │       ├─ test-libs.sh:        用于开发，输出给定 elf 缺失的库文件
│       │       └─ vpn-config.sh:       用于确定运行 AOne 的方式
│       └─ sbin
│           └─ xtables-echook-multi:    iptables 系列命令的 hook
├─ docker-root-preinst:  安装 AOne deb 包前预先植入的 hook
│   └─ usr
│       ├─ bin
│       │   └─ loginctl:        AOne 调用的 loginctl 替身
│       └─ sbin
│           └─ sysctl-hook:     接管 sysctl 调用
├─ fake-getlogin:  用 LD_PRELOAD 伪造 getlogin_r，主要用于 rootless podman
│   ├─ fake-getlogin.c
│   └─ Makefile
└─ fake-hwaddr:    用 LD_PRELOAD 伪造 MAC 地址，主要用于 rootless podman
    ├─ fake-hwaddr.c
    └─ Makefile
```

## 路由的处理

AOne 启动后会启动一个 tun 接口（默认 `utun19`）并设置它的路由表。其中这些路由有可能覆盖我们访问容器端口（socks5 代理、vnc 等）的源地址，导致这些服务向我们回复的数据包被路由到 tun，从而使得这些服务不可用。

为了解决这个问题，容器启动时（此时 AOne 尚未启动）会将路由表备份到路由表 2，之后使用策略路由来让上面提到的数据包走路由表 2，即正确路由到宿主机网络而非 VPN。（见于 [`docker-root/usr/local/bin/detect-route.sh`](../docker-root/usr/local/bin/detect-route.sh)）

## 重构自 docker-atrust

本项目自深信服 [docker-easyconnect / docker-atrust](https://github.com/Hagb/docker-easyconnect) 重构而来，仅做了适配天翼云 AOne 客户端的最小修改，通用基础设施（fake-hwaddr、fake-getlogin、tinyproxy-ws、novnc、danted、xtables-echook-multi 等）原样保留。

### 客户端层（与 aTrust 不兼容）

| 项目 | docker-atrust | docker-aone |
| --- | --- | --- |
| 安装路径 | `/usr/share/sangfor/aTrust/` | `/opt/AOne/` |
| 守护进程 | `aTrustAgent --plugin plugin-daemon --plugin-cmd \|` | `ctEAO /subclient` |
| 前端入口 | `aTrustTray --no-sandbox`（Qt5） | `AOne --no-sandbox`（Electron） |
| 运行时用户 | `sangfor` | `chinatelecom` |
| tun 接口 | `utun7` | `utun19` |
| 持久化 | `~/conf/` → `conf/` | `~/conf/` → `conf/` |
| postinst | 完整执行（含 systemctl） | 容器化降级（跳过 systemctl / 桌面图标 / notify-send） |
| qemu-user 包装 | `mk-qemu-wrapper.sh` | 不使用（仅 amd64） |

### 基础设施层（与具体 VPN 客户端无关）

- `fake-hwaddr/`、`fake-getlogin/` —— `LD_PRELOAD` 库，原样保留
- `docker-root/usr/sbin/xtables-echook-multi` —— iptables hook，原样保留
- `docker-root/usr/local/bin/detect-iptables.sh`、`detect-route.sh` —— 通用探测脚本，原样保留
- `docker-root/etc/danted.conf.sample`、`tinyproxy*.conf` —— 通用代理配置，原样保留
- `Dockerfile.build` —— 工具链多阶段构建，原样保留

### 不兼容点

- 容器内**不**使用 `aone.service`（AOne 的 systemd unit）；由 `start-aone.sh` 自行拉起 `ctEAO` 与 `AOne`。
- 不支持 EasyConnect / aTrust 客户端；如需 EasyConnect，请使用 docker-easyconnect 仓库。
- `postinst` 跳过 `systemctl`、`notify-send`、`sudo`、桌面图标注入；如有未在 `install-vpn-gui.sh` 处理的子任务，需手动补全。

### 增量变更记录

完整的逐条变更请参见根目录的 [CHANGELOG.md](../CHANGELOG.md)。
