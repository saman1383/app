<p align="center"><img src="docs/images/logo.png" width="128" alt="Saman VPN"></p>

# Saman VPN (`saman-vpn`)

**Saman VPN** is a cross-platform, unofficial client for Mozilla’s VPN service. It provides a desktop and Android interface, a headless SOCKS5/HTTP proxy, and a web dashboard. This project is a customized, independently branded GPL-3.0 fork of [Arman VPN Client](https://github.com/armanlife/arman-vpn-client); it is **not affiliated with Mozilla or Firefox**. The product name, identifiers, artwork, data folders, and packaging are Saman-owned; VPN infrastructure and the Firefox-account sign-in still come from Mozilla. No separate VPN server infrastructure is included.

<div dir="rtl"><b>نسخه اختصاصی سامان:</b> کلاینت چندپلتفرمی با نام و هویت Saman VPN، بر پایه پروژه Arman VPN Client؛ برای اتصال واقعی به حساب فایرفاکس نیاز دارد و زیرساخت سرور مستقل ندارد.</div>

[فارسی](docs/readme/README_fa.md) · [Русский](docs/readme/README_ru.md) · [中文](docs/readme/README_zh.md) · [Flutter app](app/README.md) · [Core](core/README.md) · [Docker](docs/DOCKER.md) · [Development](core/doc/DEVELOPMENT.md)

<p align="center"><img src="docs/screenshots/main.webp" width="720" alt="Saman VPN desktop and Android"></p>

## Platforms

| Platform | Package |
| --- | --- |
| Android and Android TV | [Universal APK](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-Android-universal.apk) · [ARM64](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-Android-arm64-v8a.apk) · [ARMv7](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-Android-armeabi-v7a.apk) · [x86_64](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-Android-x86_64.apk) |
| Windows | [x64 installer](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-Windows-Setup-x64.exe) · [portable ZIP](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-Windows-x64.zip) |
| macOS | [Universal DMG](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-macOS.dmg) · [archive](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-macOS.tar.gz) |
| Linux | [AppImage x86_64](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-Linux-x86_64.AppImage) · [AppImage ARM64](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-Linux-aarch64.AppImage) · [DEB x86_64](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-Linux-amd64.deb) · [RPM x86_64](https://github.com/saman1383/saman-vpn/releases/latest/download/Saman-VPN-Linux-x86_64.rpm) |
| Server / Docker | [Headless core x86_64](https://github.com/saman1383/saman-vpn/releases/latest/download/saman-vpn-core-linux-amd64.tar.gz) · [ARM64](https://github.com/saman1383/saman-vpn/releases/latest/download/saman-vpn-core-linux-arm64.tar.gz) · [Docker guide](https://github.com/saman1383/saman-vpn/blob/main/docs/DOCKER.md) |

The build workflow produces these packages when the corresponding platform jobs run. The intended release namespace is `saman1383/saman-vpn`; the supplied checkout currently has `saman1383/app` as its remote. No release or remote rename is performed by this checkout. The links in the translated READMEs describe the intended release layout and will not work until that repository is created or the links are redirected.

## Features

- Firefox-account sign-in, multiple accounts and quota monitoring.
- Automatic, fastest or manually selected VPN locations; connection and latency tests.
- Per-app and system proxy on supported platforms; TUN mode on supported desktop platforms and Android VPN service.
- Routing rules, custom DNS, upstream proxy, relay, TLS fragmentation and WARP options where supported.
- Desktop and Android interfaces, a dashboard with local authentication, and headless proxy operation.
- Independent Saman data paths and identifiers; Saman does not silently take over another VPN client’s data, installation or services. Backups can be imported explicitly from Settings.

## Run the headless core

Requires Go **1.27.2**. The following is for a local, personal setup; the proxy and dashboard default to loopback.

```bash
cd core
go build -o /tmp/saman-vpn-core ./cmd/saman-vpn-core
/tmp/saman-vpn-core -data-dir "$HOME/.local/share/saman-vpn" -plain
```

Open `http://127.0.0.1:10820/app/`. The default SOCKS5 and HTTP proxy is `127.0.0.1:10810`. A real VPN connection requires a Mozilla account; this repository never includes account credentials. For remote access, configure credentials and a firewall; do not expose an unauthenticated panel to the Internet. Use `-panel` to configure dashboard credentials and `-add-account` to add an account interactively. See the [server installation guide](core/README.md) and [Docker guide](docs/DOCKER.md) for details.

```bash
cd core
go test ./...
```

## Build the Flutter app

Use Flutter **3.50.2**; Android additionally needs its SDK/NDK and the mobile Go build tool. See the [app guide](app/README.md), [development guide](core/doc/DEVELOPMENT.md), and the scripts in [`scripts/`](scripts/) for desktop and mobile packaging.

```bash
cd app
flutter pub get
flutter test
flutter run
```

## Attribution and license

Licensed under [GPL-3.0](LICENSE). The upstream project and its authors retain their copyright and attribution. Routing lists are GPL-3.0 data from [arman-org/android-direct-apps](https://github.com/arman-org/android-direct-apps); their bundled copies and attribution are documented [here](core/internal/routing/data/README.md). Saman VPN is not an official Mozilla product; Firefox and Mozilla names identify the upstream account and service, not an endorsement.

For release signing, set `SAMAN_VPN_SIGNING_KEY` in your own GitHub repository; the project intentionally does not ship a private signing key. The Android release key is separate and is configured as described in the workflow.
