FROM debian:bookworm-slim

ARG ANDROID_PATCH MIRROR_URL=http://ftp.cn.debian.org/debian/ EC_HOST http_proxy https_proxy CHROMIUM

COPY ["./build-scripts/config-apt.sh", "./build-scripts/get-echost-names.sh",  "./build-scripts/add-qemu.sh", \
      "/tmp/build-scripts/"]

RUN . /tmp/build-scripts/config-apt.sh && \
    . /tmp/build-scripts/get-echost-names.sh && \
    . /tmp/build-scripts/add-qemu.sh && \
    apt-get update && \
    apt-get install -y --no-install-recommends --no-install-suggests \
        libx11-xcb1 libnss3 libasound2 iptables xclip libxtst6 libnotify4 \
        libgbm1 libgtk-3-0 libxkbcommon0 libxcomposite1 libxdamage1 libxrandr2 \
        dante-server tigervnc-standalone-server tigervnc-tools psmisc flwm x11-utils \
        busybox libssl-dev iproute2 tinyproxy-bin libxss1 ca-certificates \
        fonts-wqy-microhei socat wget net-tools $qemu_pkgs && \
    if [ -n "$CHROMIUM" ]; then \
        apt-get install -y --no-install-recommends --no-install-suggests chromium; \
    fi && \
    rm -rf /var/lib/apt/lists/*

RUN groupadd -r socks && useradd -r -g socks socks

COPY ["./build-scripts/install-vpn-gui.sh", "/tmp/build-scripts/"]

COPY ./docker-root-preinst /

ARG VPN_URL VPN_DEB_PATH

RUN /tmp/build-scripts/install-vpn-gui.sh

COPY ./docker-root /

COPY --from=swr.cn-north-1.myhuaweicloud.com/base-k8s/openfree-x/docker-aone:build /results/fake-hwaddr/ /results/fake-getlogin/ /results/tinyproxy-ws/ /results/novnc/ /

ENV PING_INTERVAL=1800

VOLUME /root/ /opt/AOne/resources/logs/

CMD ["start.sh"]

#docker build --network=host -t swr.cn-north-1.myhuaweicloud.com/base-k8s/openfree-x/docker-aone:V2.28.3 . --build-arg VPN_URL=https://example.com/aone.deb
#docker run --device /dev/net/tun --cap-add NET_ADMIN -itd -e PASSWORD=xxxx -e URLWIN=1 -v $HOME/.aone-data:/root -p 5901:5901 -p 1080:1080 -p 8888:8888 --sysctl net.ipv4.conf.default.route_localnet=1 --name aone-container swr.cn-north-1.myhuaweicloud.com/base-k8s/openfree-x/docker-aone:2.28.3
#docker image build $(cat build-args/aone-2.28.3-amd64.txt) -f Dockerfile.build -t openfree-x/docker-aone:build .
#docker image build $(cat build-args/aone-2.28.3-amd64.txt) --tag openfree-x/docker-aone:2.28.3 -f Dockerfile .