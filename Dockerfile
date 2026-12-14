ARG dist=resolute
ARG packages="iputils-ping mythtv-backend libhdhomerun5 tzdata"

FROM ubuntu:${dist} AS packagecache

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends software-properties-common gpg-agent \
 && add-apt-repository -y ppa:mythbuntu/37 \
 && apt-get install -y --no-install-recommends --download-only ${packages} \
 && echo 'Acquire::https {\n        CaInfo "/ca-certificates.crt";\n}' > /etc/apt/apt.conf.d/customcacertificates

FROM ubuntu:${dist}

ARG packages

RUN --mount=from=packagecache,src=/var/lib/apt,dst=/var/lib/apt,rw \
    --mount=from=packagecache,src=/var/cache/apt,dst=/var/cache/apt,rw \
    --mount=from=packagecache,src=/etc/apt,dst=/etc/apt \
    --mount=from=packagecache,src=/etc/ssl/certs/ca-certificates.crt,dst=/ca-certificates.crt \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ${packages} \
 && rm -f /var/lib/dpkg/info/libxml-sax-perl.prerm \
 && dpkg-query -Wf '${Package}\n' \
      'locales' 'mythtv-transcode-utils' 'libmyth-python' \
      'libjs-jquery' 'openssl-provider-legacy' \
      'python3-requests-cache' 'python3-url-normalize' 'python3-platformdirs' \
      'iso-codes' 'libsystemd-shared' 'python3-systemd' 'systemd' 'systemd-sysv' \
      '*cron*' 'dbus-daemon' 'dbus-system-bus-common' 'dbus-session-bus-common' 'dbus-user-session' \
      'zenity*' 'xterm*' 'ubuntu-mono*' '*dconf*' \
      '*icon-theme*' 'gtk-update-icon-cache*' \
      'fonts-dejavu*' 'fonts-droid-fallback' 'fonts-liberation' 'fonts-texgyre' 'fonts-tlwg-purisa*' 'fonts-freefont-ttf' \
      'xbitmaps*' 'usbutils*' 'libwacom*' 'pci.ids' 'pciutils' 'pwgen' \
      'libgtk-4-*' 'libadwaita-*' 'glycin-*' 'libglycin-*' 'libc-gconv-modules-extra*' 'xkb-data*' 'e2fsprogs*' \
      'libllvm*' 'libz3-*' 'mesa-libgallium*' '*mysql-client*' \
      'shared-mime-info' 'libqt5webengine-data' \
      'libaom*' 'libheif*' 'libjxl*' \
      'libcups2*' 'libcolord2*' 'libthai*' 'libvulkan1' \
      'libinput*' 'x11-common' 'libxaw7' 'libxmu6' 'libxpm4' 'libxt6*' \
      '*gstreamer*' 'librsvg2-*' \
      'lib*-perl' 'perl-modules-*' 'libperl*' \
    2>/dev/null | xargs -r dpkg -P --force-depends --force-remove-protected \
 && rm -rf /usr/share/mythtv/themes /usr/share/mythtv/fonts /usr/share/doc/* /usr/share/man/* \
           /var/lib/apt/lists/* /var/cache/apt/archives/* /tmp/* /var/tmp/* \
 && find /usr/share/locale -mindepth 1 -maxdepth 1 ! -name 'en*' ! -name 'locale.alias' -exec rm -rf {} + \
 && ln -sfv /usr/share/zoneinfo/Australia/Sydney /etc/localtime

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

ENTRYPOINT ["mythbackend", "--noupnp"]

