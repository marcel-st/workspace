# Debian desktop with web (noVNC) access — build requires network for SoftMaker installer.
FROM debian:bookworm-slim

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    dbus-x11 \
    dconf-cli \
    desktop-file-utils \
    galculator \
    locales \
    menu \
    novnc \
    procps \
    python3 \
    python3-numpy \
    tigervnc-common \
    tigervnc-standalone-server \
    websockify \
    xfce4 \
    xfce4-terminal \
    thunar \
    chromium \
    xfonts-base \
    xfonts-75dpi \
    xfonts-100dpi \
    && printf '%s\n' 'export CHROMIUM_FLAGS="$CHROMIUM_FLAGS --no-sandbox --disable-dev-shm-usage"' \
        > /etc/chromium.d/docker-no-sandbox \
    && rm -rf /var/lib/apt/lists/*

# SoftMaker Office NX (requires NX product key at first run / trial).
RUN curl -fsSL https://softmaker.net/down/install-softmaker-office-nx.sh | bash \
    && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y --no-install-recommends tigervnc-tools \
    && rm -rf /var/lib/apt/lists/*

RUN sed -i 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen && locale-gen

ENV LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY xstartup /etc/skel/.vnc/xstartup
RUN chmod +x /usr/local/bin/entrypoint.sh /etc/skel/.vnc/xstartup

# Default runtime user name (overridden by compose env DESKTOP_USER).
ENV DESKTOP_USER=desktop

EXPOSE 6080

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
