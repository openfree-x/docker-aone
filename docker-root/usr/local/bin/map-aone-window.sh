#!/bin/sh
# flwm 自动 map AOne 窗口：
#
# flwm（Fast Light Window Manager）是本项目默认的轻量窗口管理器，但它
# 不会自动响应 Wine 创建的 MapRequest，导致 AOne.exe 的窗口长期处于
# IsUnMapped 状态，VNC 客户端只看到一片黑色背景。
#
# 这里用 xdotool 周期性扫描 AOne 进程的窗口，对处于 IsUnMapped 状态的
# 窗口主动调用 windowmap + windowraise + windowactivate，强制让 flwm
# 显示出来。这样既保留 flwm 的低资源占用，又不需要切换到 openbox / icewm。
#
# 取自上游 docker-easyconnect / docker-atrust 的同款修补。

set -e

DISPLAY="${DISPLAY:-:1}"
export DISPLAY

while true; do
	# Wine 的 AOne 主窗口类名为 "AOne"，进程名 aone.exe；
	# --classname 匹配窗口 WM_CLASS 中第一个字段。--all 同时匹配子窗口。
	for wid in $(xdotool search --all --classname '^(AOne|aone.exe|wine)$' 2>/dev/null); do
		# MapState：2 = IsViewable（已显示），3 = IsUnmapped（未显示）。
		# 仅处理 IsUnmapped，避免对已可见窗口产生多余抖动。
		map_state=$(xwininfo -id "$wid" 2>/dev/null | awk -F: '/Map State/ {gsub(/^ +/, "", $2); print $2; exit}')
		case "$map_state" in
			IsUnMapped | IsUnviewable | IsInvisible)
				xdotool windowmap "$wid" 2>/dev/null || true
				xdotool windowraise "$wid" 2>/dev/null || true
				;;
		esac
	done
	sleep 2
done