# syntax=docker/dockerfile:1
FROM ghcr.io/linuxserver/baseimage-alpine:3.25

# set version label
ARG BUILD_DATE
ARG VERSION
ARG SELKIES_RELEASE=2.3.0
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"

# env
ENV DISPLAY=:1 \
    HOME=/config \
    START_DOCKER=true \
    SELKIES_INTERPOSER=/usr/lib/selkies_input_interposer.so \
    SELKIES_WEBCAM_INTERPOSER=/usr/lib/selkies_v4l2_interposer.so \
    FAKE_UDEV_LIB=/opt/lib/libudev.so.1.0.0-fake \
    DISABLE_DRI3=false \
    SELKIES_ENCODER="h264enc,h265enc,vp8enc,vp9enc,av1enc,jpeg" \
    SELKIES_ENABLE_BASIC_AUTH=false \
    SELKIES_VIDEO_STREAMING_MODE=false \
    SELKIES_ALLOWED_ORIGINS="*" \
    SELKIES_APP_LOGS=false \
    SELKIES_QUARANTINE_XDG=off \
    SELKIES_RATE_CONTROL_MODE="crf,cbr" \
    QT_QPA_PLATFORMTHEME=gtk3 \
    SHELL=/bin/bash \
    TITLE=Selkies

RUN \
  echo "**** install deps ****" && \
  apk add --no-cache \
    alsa-lib \
    at-spi2-core \
    bash \
    bash-completion \
    breeze-cursors \
    breeze-icons \
    ca-certificates \
    cups-client \
    dbus-x11 \
    file \
    font-misc-misc \
    font-noto \
    font-noto-cjk \
    font-noto-emoji \
    foot \
    freetype \
    fuse-overlayfs \
    giflib \
    git \
    glib \
    glib-networking \
    glu \
    gnutls \
    gobject-introspection \
    gtk+3.0 \
    gtk-update-icon-cache \
    gvfs \
    htop \
    intel-media-driver \
    iproute2 \
    iptables \
    iputils \
    kbd \
    less \
    libarchive \
    libdecor \
    libev \
    libfontenc \
    libgcrypt \
    libgomp \
    libjpeg-turbo \
    libnotify \
    libpulse \
    libsamplerate \
    libtasn1 \
    libva \
    libva-intel-driver \
    libva-utils \
    libwebp \
    libx11 \
    libxau \
    libxcb \
    libxcursor \
    libxcvt \
    libxdmcp \
    libxext \
    libxfixes \
    libxfont2 \
    libxinerama \
    libxkbcommon \
    libxkbcommon-x11 \
    libxscrnsaver \
    libxshmfence \
    libxtst \
    linux-pam \
    mesa-dri-gallium \
    mesa-egl \
    mesa-gbm \
    mesa-gl \
    mesa-gles \
    mesa-va-gallium \
    mesa-vulkan-ati \
    mesa-vulkan-intel \
    mesa-vulkan-swrast \
    musl-locales \
    nss \
    openjpeg \
    openssh-client \
    openssl \
    opus \
    p11-kit \
    pciutils \
    procps \
    psmisc \
    pulseaudio-utils \
    py3-gobject3 \
    python3 \
    qt5-qtbase-x11 \
    qt6-qtbase-x11 \
    rsync \
    setxkbmap \
    shadow \
    speexdsp \
    sudo \
    tar \
    tiff \
    tree \
    unzip \
    util-linux \
    vim \
    vulkan-loader \
    vulkan-tools \
    wayland-libs-client \
    wayland-libs-cursor \
    wayland-libs-egl \
    wayland-libs-server \
    wget \
    wl-clipboard \
    x264-libs \
    xauth \
    xcb-util-cursor \
    xcb-util-image \
    xcb-util-keysyms \
    xcb-util-renderutil \
    xcb-util-wm \
    xclip \
    xdg-utils \
    xdotool \
    xfce4-terminal \
    xfconf \
    xkbcomp \
    xkeyboard-config \
    xprop \
    xrandr \
    xrdb \
    xsel \
    xset \
    xterm \
    xwininfo \
    zip \
    zlib \
    zstd && \
  echo "**** create venv ****" && \
  python3 \
    -m venv \
    --system-site-packages \
    /lsiopy && \
  echo "**** add icon ****" && \
  mkdir -p \
    /usr/share/selkies/www && \
  curl -o \
    /usr/share/selkies/www/icon.png \
    https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/selkies-logo.png && \
  curl -o \
    /usr/share/selkies/www/favicon.ico \
    https://raw.githubusercontent.com/linuxserver/docker-templates/refs/heads/master/linuxserver.io/img/selkies-icon.ico && \
  echo "**** wallpaper ****" && \
  mkdir -p \
    /usr/share/wallpapers/Next/contents/images \
    /usr/share/wallpapers/Next/contents/images_dark && \
  curl -fsSL -o \
    /usr/share/wallpapers/Next/metadata.json \
    https://raw.githubusercontent.com/KDE/breeze/master/wallpapers/Next/metadata.json && \
  curl -fsSL -o \
    /usr/share/wallpapers/Next/contents/images/5120x2880.png \
    https://raw.githubusercontent.com/KDE/breeze/master/wallpapers/Next/contents/images/5120x2880.png && \
  curl -fsSL -o \
    /usr/share/wallpapers/Next/contents/images_dark/5120x2880.png \
    https://raw.githubusercontent.com/KDE/breeze/master/wallpapers/Next/contents/images_dark/5120x2880.png && \
  echo "**** titlebar buttons for client-side decorations ****" && \
  printf "[org.gnome.desktop.wm.preferences]\nbutton-layout=':minimize,maximize,close'\n" \
    > /usr/share/glib-2.0/schemas/selkies-decoration.gschema.override && \
  glib-compile-schemas /usr/share/glib-2.0/schemas/ && \
  echo "**** default icon theme ****" && \
  mkdir -p /etc/gtk-3.0 && \
  printf "[Settings]\ngtk-icon-theme-name = breeze\n" \
    > /etc/gtk-3.0/settings.ini && \
  echo "**** user perms ****" && \
  echo "abc:abc" | chpasswd && \
  usermod -s /bin/bash abc && \
  echo '%wheel ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/wheel && \
  adduser abc wheel && \
  echo "**** proot-apps ****" && \
  mkdir /proot-apps/ && \
  PAPPS_RELEASE=$(curl -sX GET "https://api.github.com/repos/linuxserver/proot-apps/releases/latest" \
    | jq -r '.tag_name') && \
  curl -L https://github.com/linuxserver/proot-apps/releases/download/${PAPPS_RELEASE}/proot-apps-x86_64.tar.gz \
    | tar -xzf - -C /proot-apps/ && \
  echo "${PAPPS_RELEASE}" > /proot-apps/pversion && \
  echo "**** dind support ****" && \
  addgroup -S dockremap && \
  adduser -S -G dockremap dockremap && \
  echo 'dockremap:165536:65536' >> /etc/subuid && \
  echo 'dockremap:165536:65536' >> /etc/subgid && \
  curl -o \
  /usr/local/bin/dind -L \
    https://raw.githubusercontent.com/moby/moby/master/hack/dind && \
  chmod +x /usr/local/bin/dind && \
  echo 'hosts: files dns' > /etc/nsswitch.conf && \
  groupadd -f docker && \
  usermod -aG docker abc && \
  echo "**** install the selkies bundle ****" && \
  BUNDLE_PATTERN='^selkies-.+-x86_64-linux-musl[.]tar[.]gz$' && \
  if [ -z "${SELKIES_RELEASE}" ]; then \
    SELKIES_RELEASE=$(curl -sX GET "https://api.github.com/repos/selkies-project/selkies/releases/latest" \
      | jq -r '.tag_name'); \
  fi && \
  BUNDLE=$(curl -sX GET "https://api.github.com/repos/selkies-project/selkies/releases/tags/${SELKIES_RELEASE}" \
    | jq -r --arg pattern "${BUNDLE_PATTERN}" '.assets[] | select(.name | test($pattern)) | .name') && \
  if [ -z "${BUNDLE}" ] || [ "${BUNDLE}" = "null" ]; then \
    echo "no x86_64 selkies bundle in release ${SELKIES_RELEASE}" && \
    exit 1; \
  fi && \
  echo "selkies ${SELKIES_RELEASE}: ${BUNDLE}" && \
  mkdir -p /tmp/selkies && \
  curl -fsSL -o "/tmp/selkies/${BUNDLE}" \
    "https://github.com/selkies-project/selkies/releases/download/${SELKIES_RELEASE}/${BUNDLE}" && \
  tar -xzf "/tmp/selkies/${BUNDLE}" -C /opt && \
  echo "**** web client on disk for external hosts ****" && \
  SOURCE="${BUNDLE%-*-linux-musl.tar.gz}.tar.gz" && \
  curl -fsSL -o "/tmp/selkies/${SOURCE}" \
    "https://github.com/selkies-project/selkies/releases/download/${SELKIES_RELEASE}/${SOURCE}" && \
  mkdir -p /usr/share/selkies/web && \
  tar -xzf "/tmp/selkies/${SOURCE}" \
    -C /usr/share/selkies/web \
    --no-same-owner \
    --strip-components=3 \
    --wildcards '*/dist/web/*' && \
  test -f /usr/share/selkies/web/index.html && \
  echo "**** link the selkies bundle ****" && \
  mv /opt/selkies-*-linux-musl /opt/selkies && \
  ln -s \
    /opt/selkies/bin/selkies \
    /usr/bin/selkies && \
  ln -s \
    /opt/selkies/bin/selkies-desktop \
    /usr/bin/selkies-desktop && \
  mkdir -p /opt/lib && \
  cp \
    /opt/selkies/lib/selkies/preload/selkies_input_interposer.so \
    /usr/lib/selkies_input_interposer.so && \
  cp \
    /opt/selkies/lib/selkies/preload/selkies_v4l2_interposer.so \
    /usr/lib/selkies_v4l2_interposer.so && \
  ln -s \
    selkies_input_interposer.so \
    /usr/lib/selkies_joystick_interposer.so && \
  cp \
    /opt/selkies/lib/selkies/preload/libudev.so.1.0.0-fake \
    /opt/lib/libudev.so.1.0.0-fake && \
  selkies --version && \
  echo "**** cleanup ****" && \
  rm -rf \
    /config/.cache \
    /config/.npm \
    /var/tmp/* \
    /tmp/*

# add local files
COPY /root /

# ports and volumes
EXPOSE 3000 3001
VOLUME /config
