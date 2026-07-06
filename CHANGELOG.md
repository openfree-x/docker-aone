# 变更日志

本项目由深信服 [docker-easyconnect / docker-atrust](https://github.com/Hagb/docker-easyconnect) 重构而来，所有变更均与天翼云 AOne 零信任客户端相关。

## [Unreleased] - docker-aone 初版（基于 docker-atrust 重构）

### 适配 AOne 客户端的变更

- **客户端安装路径**：从 `/usr/share/sangfor/aTrust/` 改为 AOne 的 `/opt/AOne/`
- **守护进程**：从 `aTrustAgent --plugin plugin-daemon --plugin-cmd \|` 改为 `ctEAO /subclient`
- **前端入口**：从 Qt5 客户端 `aTrustTray` 改为 Electron 应用 `AOne`（启动参数 `--no-sandbox`）
- **tun 网络接口**：从 `utun7` 改为 AOne 内置的 `utun19`（基于对 `ctEAO` 二进制字符串的检测）
- **运行时用户**：从 `sangfor` 改为 `chinatelecom`（UID 1234，由 `loginctl` stub 与 `fake-getlogin` 共同提供）
- **systemd unit**：容器中不使用 AOne 自带的 `aone.service`（无 systemd），改由 `start-aone.sh` 直接拉起
- **postinst 降级**：跳过 `systemctl daemon-reload / enable / start`、桌面图标注入、`notify-send` 等容器内不可用的操作；只保留 chrome-sandbox 权限、pkg-type 写入等必要的最小子集
- **sysctl-hook**：AOne 二进制不直接调用 `sysctl`，但保留 `sysctl-hook` 作为透明转发层（应对升级器等周边组件的潜在调用）

### 依赖项变更

- **移除 aTrust 专属 Qt5 依赖**：`libssl1.1 libatk-bridge2.0-0 libgtk-3-0 libgbm1 libqt5x11extras5 procps libqt5core5a libqt5network5 libqt5widgets5 libldap-2.4-2 libproxy1v5` 中的 Qt5 组件
- **移除 EasyConnect 专属依赖**：`libgtk2.0-0 libdbus-glib-1-2 libgconf-2-4 libnspr4 libnss3`（`libnss3` 因 Electron 需要而保留）
- **新增 AOne / Electron 依赖**：`libnotify4 libgbm1 libgtk-3-0 libxkbcommon0 libxcomposite1 libxdamage1 libxrandr2 net-tools`
- **保留运行时**：`libx11-xcb1 libnss3 libasound2 iptables xclip libxtst6 libxss1` 等通用依赖

### 新增文件

- `aone-pack/20260415004354-AOne-2.28.3-Ubuntu-X64-release-20260413181101.deb`：AOne 官方 deb 包
- `build-args/aone-2.28.3-amd64.txt`：默认构建参数，引用上述 deb
- `build-args/aone-amd64.txt`：默认架构索引
- `docker-root/usr/local/bin/start-aone.sh`：替代 `start-sangfor.sh`
- `docker-root/usr/local/bin/test-aone-libs.sh`：替代 `test-sangfor-libs.sh`

### 删除文件

- `Dockerfile.cli`：EasyConnect 命令行版（与 AOne 无关）
- `Dockerfile.vncless`：EasyConnect 无 VNC 版（与 AOne 无关）
- `pkg_version.xml`：EasyConnect 版本升级元数据
- `macos_example.sh`：macOS 启动示例
- `docker-root/usr/local/bin/start-sangfor.sh`：aTrust 启动脚本
- `docker-root/usr/local/bin/test-sangfor-libs.sh`：aTrust 库依赖检查
- `docker-root/usr/share/sangfor/EasyConnect/resources/shell/open_browser.sh`：aTrust 浏览器弹窗脚本
- `docker-root/usr/share/sangfor/iptables-type`：残留无用文件
- `build-scripts/mk-qemu-wrapper.sh`：AOne 不需要 qemu-user 包装
- `build-args/atrust-2.*.txt`、`build-args/atrust-2.*_*le.txt` 等 21 个 aTrust 版本构建参数
- `doc/run-linux-easyconnect-how-to.md`：EasyConnect 排错指南

### 文档变更

- `README.md`：从 docker-easyconnect 简介改为 docker-aone 简介，简化使用说明，增加 AOne 安装目录说明
- `doc/usage.md`：删除 EasyConnect CLI 相关环境变量（`EC_VER`、`CLI_OPTS`），删除 EC_GUI 持久化章节；tun 接口从 `tun0` / `utun7` 统一改为 `utun19`
- `doc/build.md`：删除 EC_763_URL / EC_767_URL / EC_CLI_URL / USE_EC_ELECTRON / ELECTRON_URL 等 EasyConnect 专属参数；`build-args/` 引用改为 AOne
- `doc/faq.md`：EasyConnect 错误信息替换为 AOne 错误信息；`utun7` / `54530` 替换为 `utun19` / AOne web 端口
- `doc/route.md`：错误信息与链接地址更新为 AOne
- `doc/development.md`：项目结构图重画；删除 EasyConnect 相关说明
- `docker-compose.yml`：镜像名 `hagb/docker-easyconnect:7.6.7` → `openfreex/docker-aone:2.28.3`，数据卷 `$HOME/.ecdata` → `$HOME/.aone-data`，增加 `sysctls: net.ipv4.conf.default.route_localnet=1`

### 行为变更

- **不再自动注入 Electron 替换逻辑**：`install-vpn-gui.sh` 移除了下载 electron.zip、替换 `EasyConnect` 二进制为 electron 的步骤（AOne 自带 Electron）
- **不再使用 qemu-user 包装**：删除 `mk-qemu-wrapper.sh`，Dockerfile 不再 COPY 该脚本；目前仅支持 amd64 原生运行
- **数据持久化策略变化**：AOne 的登录信息由 AOne 内部直接写入 `/opt/AOne/resources/conf/`，通过 `init_vpn_config` 将 `/root/conf/` 中的内容软链接到该目录
- **iptables 链名变更**：`SANGFOR_OUTPUT` → `AONE_OUTPUT`（仅为命名一致性，功能未变）

### 已知的兼容问题

- AOne `ctEAO` 二进制检测到 `utun19` 字面量，但实际运行时仍可能选择其他接口。建议在使用前通过 `docker exec 容器名 ip link` 确认实际接口名。
- AOne `postinst` 中包含桌面图标、systemd 服务的注入逻辑，本项目对 `postinst` 做了透明降级；如未来 AOne 在 postinst 中增加新步骤，需相应更新 `install-vpn-gui.sh`。
- AOne 的 `chrome-sandbox` 需要 setuid，本项目在 `install-vpn-gui.sh` 中显式设置 `chmod 4755`；如未来 deb 包路径变更，需同步更新。
- 本项目目前仅支持 `amd64` 架构（基于用户提供的 deb 包）。如 AOne 发布 `arm64` 版本，需相应扩展 `build-args/`。
