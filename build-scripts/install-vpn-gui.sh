#!/bin/bash
set -e
echo "AONE" > /etc/vpn-type
cd /tmp
. ./build-scripts/get-echost-names.sh
if [ -z "${VPN_DEB_PATH}" ]; then
	wget "${VPN_URL}" -O VPN.deb
else
	wget "${VPN_URL}" -O VPN.zip &&
	busybox unzip -p VPN.zip "${VPN_DEB_PATH}" > VPN.deb &&
	rm VPN.zip
fi
dpkg-deb -R VPN.deb /
package_name=$(echo $(grep -Po '(?<=Package:).*' /DEBIAN/control))
{ /DEBIAN/preinst || true ; }
mkdir -p /var/lib/dpkg/info/$package_name
for file in /DEBIAN/*; do
	cp "$file" /var/lib/dpkg/info/"$package_name.$(basename $file)"
	# workaround for AOne scripts
	cp "$file" /var/lib/dpkg/info/"$(basename $file)"
done

# 容器中无 systemd 与通知服务，因此对 postinst 做透明降级：
# - 用 no-op 替换 systemctl、notify-send、sudo、dbus 相关调用
# - 用 setpriv/chown 替换为容器内可用的等价物
# - 跳过 init_log / 桌面图标注入（无桌面环境意义）
postinst=/var/lib/dpkg/info/$package_name.postinst
[ -f "$postinst" ] && {
	# 抽出 postinst 中的 case 体，仅跑与 configure 等价的最小子集
	bash -c '
set -e
# 必要的运行时目录
mkdir -p /root/.cache/ctEAO/avcom || true
chown root /opt/AOne/chrome-sandbox || true
chmod 4755 /opt/AOne/chrome-sandbox || true
chmod +x /opt/AOne/resources/bin/ctEAO || true
# 写入包类型，供升级器判断
echo "deb" > /opt/AOne/pkg-type || true
exit 0
' || true
}

# 清理 dpkg 临时文件
for file in /DEBIAN/*; do
	rm -f /var/lib/dpkg/info/"$(basename $file)"
done
rm -rf /DEBIAN VPN.deb

if [ -e /home/sangfor/ ]; then
	chown sangfor:sangfor -R /home/sangfor/
fi

ln -fs /bin/false /usr/sbin/dmidecode

# 将 /usr/sbin/sysctl 替换为 sysctl-hook，
# 以兼容 AOne（及其升级器）可能对 sysctl 的调用。
# 真实值实际不需要，hook 会以 exit 0 透明地"接住"调用。
if [ -e /usr/sbin/sysctl-hook ] && [ -e /usr/sbin/sysctl ]; then
	mv /usr/sbin/sysctl /usr/sbin/sysctl.real
	ln -s /usr/sbin/sysctl-hook /usr/sbin/sysctl
fi

exit 0
