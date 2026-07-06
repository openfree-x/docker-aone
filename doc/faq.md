# 常见问题

## 除宿主机外其他设备无法访问容器的开放端口

见 [路由和开放端口说明](route.md)。

## 与 docker-atrust / docker-easyconnect 的兼容性

本项目仅适配天翼云 AOne 客户端。EasyConnect、aTrust 客户端请使用 [docker-easyconnect](https://github.com/Hagb/docker-easyconnect) 仓库。
两者的差异、变更与已知问题详见根目录的 [CHANGELOG.md](../CHANGELOG.md)。

## AOne 中登录以后长时间无响应 / 启动容器后超过三秒宿主机无法连接 socks

尝试运行以下命令，其中`容器名`替换为实际的容器名（`docker container ls` 可见）：

``` bash
docker exec 容器名 busybox ifconfig
```

若输出中没有 `utun19`（AOne）网络接口，检查容器启动时输出的日志（`docker logs 容器名` 可见）中有无如下提示

```
Failed to create tun interface! Please check whether /dev/net/tun is available.
```

若有，请参照[下一个问题](#user-content-启动容器时输出-docker-error-response-from-daemon-error-gathering-device-information-while-adding-custom-device-devnettun-no-such-file-or-directory-或-failed-to-create-tun-interface)解决；若无，可提交 issue 中反馈。

## 启动容器时输出 `docker: Error response from daemon: error gathering device information while adding custom device "/dev/net/tun": no such file or directory.` 或 `Failed to create tun interface!`

请确保 `tun` 模块编译进内核或加载为内核模块。

群辉系统可用以下命令来加载该模块：

``` bash
sudo insmod /lib/modules/tun.ko
```

其他发行版可尝试

``` bash
sudo modprobe tun
```

## AOne 启动后 `ctEAO` 进程反复重启 / web 端口（54631）无法访问

AOne 内部通过 `getlogin_r` 或 `loginctl` 来获取用于运行 web http 服务的非 root 用户；若获取到 root 则会启动失败。
本项目已通过 `fake-getlogin` 让 `getlogin_r` 返回普通用户 `chinatelecom`，并通过 `loginctl` 的 stub 返回相同用户，
通常无需额外操作。如仍有问题，请使用 `docker exec 容器名 bash -lc 'getent passwd chinatelecom'` 检查用户是否存在。

## AOne GUI 版登录失败，提示服务不可用 / 网络异常

AOne 内置了网络探活与升级检查，若与上游时间不同步或上游地址不可达，可能出现短暂的初始化失败。
请确认宿主机时间与时区与本地一致；可在 `docker run` 时加上 `--sysctl net.ipv4.conf.default.route_localnet=1`，
并确保宿主机 `iptable_mangle` 与 `xt_mark` 模块可用（详见 [route.md](./route.md)）。

## VNC 版容器中，中文文本无法正常粘帖

详见 [操作 VNC 的剪贴板](./usage.md#操作-vnc-的剪贴板)。

## Rootless podman 的 MAC 地址不固定 / 如何设置设备 MAC 地址

Docker 或 root 下的 podman 运行镜像时可用 `--mac-address=MAC地址` 参数设置 MAC 地址，rootless podman 可用 `FAKE_HWADDR` 环境变量来伪装 MAC 地址（参看 [usage.md 环境变量一节](./usage.md#环境变量)）。
