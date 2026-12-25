#!/usr/bin/env bash
# Builds the Linux app's .deb and .rpm from the archive scripts/build-linux.sh
# made for this machine's processor: dist/Saman-VPN-<version>-Linux-<arch>.tar.gz
# becomes dist/Saman-VPN-<version>-Linux-<amd64|arm64>.deb and
# dist/Saman-VPN-<version>-Linux-<x86_64|aarch64>.rpm, each named as its
# family names processors.
#
# Both install the archive's saman-vpn folder in /opt/saman-vpn, with
# /usr/bin/saman-vpn, the applications menu's entry, and the icon. They
# need GTK 3 and recommend the tray icon's library, which the package
# manager installs with them. A "package" file in the folder says which
# kind it is, so the app offers the same kind when a new version comes out
# (the core does not replace files the package manager owns; the user
# installs the new package over this one). Removing the package also
# removes the TUN service, which the app installed; the users' data stays.
#
# nfpm (https://nfpm.goreleaser.com) makes both, without dpkg or rpmbuild;
# it is installed with Go unless NFPM names one.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
version="$(sed -n 's/^version:[[:space:]]*\([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p' "$root/app/pubspec.yaml")"
[ -n "$version" ] || { echo "no version in app/pubspec.yaml" >&2; exit 1; }
case "$(uname -m)" in
  x86_64 | amd64) arch=amd64 rpm_arch=x86_64 ;;
  aarch64 | arm64) arch=arm64 rpm_arch=aarch64 ;;
  *) echo "no Linux build for $(uname -m)" >&2; exit 1 ;;
esac
archive="$root/dist/Saman-VPN-$version-Linux-$arch.tar.gz"
[ -f "$archive" ] || { echo "$archive is missing: run scripts/build-linux.sh first" >&2; exit 1; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
nfpm="${NFPM:-}"
if [ -z "$nfpm" ]; then
  # nfpm may need a newer Go than the core's (CI sets GOTOOLCHAIN=local):
  # its own is fetched for this tool alone.
  GOBIN="$work/bin" GOTOOLCHAIN=auto go install github.com/goreleaser/nfpm/v2/cmd/nfpm@v2.49.0
  nfpm="$work/bin/nfpm"
fi

tar -xzf "$archive" -C "$work"

cat >"$work/com.saman.vpn.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Saman VPN
Comment=Free VPN through Mozilla's servers
Exec=/opt/saman-vpn/saman-vpn
Icon=saman-vpn
Terminal=false
Categories=Network;
StartupWMClass=com.saman.vpn
EOF

cat >"$work/postinstall.sh" <<'EOF'
#!/bin/sh
# The menu and the icon theme see the new entry and icon at once.
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi
exit 0
EOF
cat >"$work/preremove.sh" <<'EOF'
#!/bin/sh
# Only when the app goes, not on an upgrade: dpkg says "remove", rpm 0.
case "$1" in
  remove | 0) ;;
  *) exit 0 ;;
esac
# The TUN service the app installed goes with it.
tun=/opt/saman-vpn-tun/saman-vpn-tun
if [ -x "$tun" ]; then
  "$tun" uninstall >/dev/null 2>&1 || true
fi
exit 0
EOF

# config KIND: nfpm's settings for a .deb or a .rpm.
config() {
  printf '%s\n' "$1" >"$work/package-$1"
  cat <<EOF
name: saman-vpn
arch: $arch
platform: linux
version: $version
section: net
priority: optional
maintainer: Saman VPN <saman1383@users.noreply.github.com>
vendor: Saman VPN
homepage: https://github.com/saman1383/saman-vpn
license: GPL-3.0-only
description: |-
  Free VPN client through Mozilla's servers.
  An unofficial client: a desktop app with a proxy and a TUN mode.
overrides:
  deb:
    depends: [libgtk-3-0]
    recommends: [libayatana-appindicator3-1]
  rpm:
    depends: ["libgtk-3.so.0()(64bit)"]
    recommends: ["libayatana-appindicator3.so.1()(64bit)"]
contents:
  - src: $work/saman-vpn
    dst: /opt/saman-vpn
    type: tree
  - src: $work/package-$1
    dst: /opt/saman-vpn/package
    file_info: {mode: 0644}
  - src: /opt/saman-vpn/saman-vpn
    dst: /usr/bin/saman-vpn
    type: symlink
  - src: $work/com.saman.vpn.desktop
    dst: /usr/share/applications/com.saman.vpn.desktop
    file_info: {mode: 0644}
  - src: $work/saman-vpn/data/app_icon.png
    dst: /usr/share/icons/hicolor/256x256/apps/saman-vpn.png
    file_info: {mode: 0644}
scripts:
  postinstall: $work/postinstall.sh
  preremove: $work/preremove.sh
EOF
}

mkdir -p "$root/dist"
config deb >"$work/deb.yaml"
config rpm >"$work/rpm.yaml"
deb="$root/dist/Saman-VPN-$version-Linux-$arch.deb"
rpm="$root/dist/Saman-VPN-$version-Linux-$rpm_arch.rpm"
"$nfpm" package --config "$work/deb.yaml" --packager deb --target "$deb"
"$nfpm" package --config "$work/rpm.yaml" --packager rpm --target "$rpm"
echo "Built $deb ($(du -h "$deb" | cut -f1)) and $rpm ($(du -h "$rpm" | cut -f1))"
