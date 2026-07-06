#!/bin/bash
_VPN_TYPE="$(cat /etc/vpn-type)"
echo "_VPN_TYPE=$_VPN_TYPE"
echo 'AONE_ROOT=/opt/AOne'
echo 'export VPN_ROOT VPN_RESOURCES VPN_BIN VPN_CONF VPN_TUN FORCE_OPEN_PORTS VPN_UI VPN_PROGS'
case "$_VPN_TYPE" in
	AONE )
		echo '
		VPN_ROOT=$AONE_ROOT
		VPN_RESOURCES=$VPN_ROOT/resources
		VPN_BIN=$VPN_RESOURCES/bin
		VPN_CONF=$VPN_RESOURCES/conf
		VPN_UI=$VPN_ROOT/AOne
		VPN_TUN=utun19
		FORCE_OPEN_PORTS=
		VPN_PROCS="AOne ctEAO"
		vpn_daemon() {
			# AOne 同样使用 getlogin_r/loginctl 来获取用于运行 54631 http 服务的非 root 用户：
			# - 先尝试 getlogin_r，若获取到 root 则失败，服务无法启动（这是 podman 上无法启动服务的原因）；
			# - 若获取不到则，使用 loginctl 等工具（已经过 hook，可以提供普通用户供 AOne 使用，此为原本 docker 上的行为）。
			# 此处使用 LD_PRELOAD 来让 getlogin_r 直接返回该普通用户，从而使 podman 也能够正常启动服务。
			FAKE_LOGIN=chinatelecom LD_PRELOAD=/usr/local/lib/fake-getlogin.so LD_LIBRARY_PATH="$VPN_ROOT:$VPN_BIN:${LD_LIBRARY_PATH}" \
				fake-hwaddr-run $VPN_BIN/ctEAO /subclient >/dev/null &
		}
		vpn_ui() {
			LD_LIBRARY_PATH="$VPN_ROOT:${LD_LIBRARY_PATH}" $VPN_UI --no-sandbox
		}'
		;;
	* )
		echo "ERROR: Unknown _VPN_TYPE: $_VPN_TYPE" >&2
		;;
esac
