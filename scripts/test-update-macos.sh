#!/usr/bin/env bash
# Saman VPN's macOS self-update end to end on a clean GitHub Actions Mac.
# The current bundle is installed in /Applications and updates itself to a
# locally signed next patch version from a loopback release. It never downloads
# or touches another client's app or data. Screenshots and logs go to $1.
set -euo pipefail

[ "${GITHUB_ACTIONS:-}" = true ] || {
  echo "this installs the app in /Applications and runs on CI's Mac only" >&2
  exit 1
}
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
version="$(sed -n 's/^version:[[:space:]]*\([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p' "$root/app/pubspec.yaml")"
[ -n "$version" ] || { echo "no version in app/pubspec.yaml" >&2; exit 1; }
next="${version%.*}.$((${version##*.} + 1))"
module=github.com/saman1383/saman-vpn/core
app="/Applications/Saman VPN.app"
exe="$app/Contents/MacOS/Saman VPN"
core="$app/Contents/MacOS/saman-vpn-core"
data="$HOME/Library/Application Support/Saman VPN"
label=com.saman.vpn
agent="$HOME/Library/LaunchAgents/$label.plist"
server=http://127.0.0.1:18080
out="${1:-$root/dist/update-test}"
work="$(mktemp -d)"
mkdir -p "$out"
for p in "$app" "$data"; do
  [ ! -e "$p" ] || { echo "$p is there already" >&2; exit 1; }
done

server_pid=''
finish() {
  screencapture -x "$out/last.png" 2>/dev/null || true
  launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
  pkill -f "^$app/Contents/MacOS/" || true
  [ -z "$server_pid" ] || kill "$server_pid" 2>/dev/null || true
  if [ -d "$data/logs" ]; then cp "$data"/logs/*.log "$out/" 2>/dev/null || true; fi
  rm -rf "$work"
}
trap finish EXIT

logged() { { cat "$data"/logs/*.log 2>/dev/null || true; } | grep -qF -- "$1"; }
stopped() { ! pgrep -f "^$app/Contents/MacOS/" >/dev/null; }
wait_for() {
  local what="$1" left="$2"
  shift 2
  until "$@"; do
    left=$((left - 1))
    [ "$left" -gt 0 ] || { echo "timed out waiting for $what" >&2; return 1; }
    sleep 1
  done
  echo "$what: done"
}

public="$(cd "$root/core" && go run ./tools/sign -keygen "$work/test.signing-key")"
arch="$(uname -m)"
[ "$arch" != x86_64 ] || arch=amd64
for v in "$version" "$next"; do
  (cd "$root/core" && CGO_ENABLED=0 GOOS=darwin GOARCH="$arch" go build -trimpath \
    -ldflags "-s -w -X $module/internal/version.Current=$v -X $module/internal/signing.Key=$public" \
    -o "$work/core-$v" ./cmd/saman-vpn-core)
done

bundle() {
  mkdir -p "$1"
  tar -xzf "$root/dist/Saman-VPN-$version-macOS.tar.gz" -C "$1"
  cp "$work/core-$2" "$1/Saman VPN.app/Contents/MacOS/saman-vpn-core"
  codesign --force --sign - "$1/Saman VPN.app/Contents/MacOS/saman-vpn-core"
  codesign --force --sign - "$1/Saman VPN.app"
  codesign --verify --deep --strict "$1/Saman VPN.app"
}
bundle "$work/current" "$version"
bundle "$work/next" "$next"
mv "$work/current/Saman VPN.app" "$app"

release="$work/www/releases/download/v$next"
mkdir -p "$release"
COPYFILE_DISABLE=1 tar --no-mac-metadata -czf "$release/Saman-VPN-macOS.tar.gz" -C "$work/next" 'Saman VPN.app'
(cd "$release" && shasum -a 256 Saman-VPN-macOS.tar.gz >SHA256SUMS.txt && printf '# Saman VPN version: %s\n' "$next" >>SHA256SUMS.txt)
(cd "$root/core" && go run ./tools/sign -key "$work/test.signing-key" "$release/SHA256SUMS.txt")
printf '{"macos":"%s"}\n' "$next" >"$work/www/updates.json"
printf '{"tag_name":"v%s","html_url":"%s/releases/tag/v%s"}\n' "$next" "$server" "$next" >"$work/www/releases/latest"
python3 -m http.server 18080 --bind 127.0.0.1 --directory "$work/www" >"$out/server.log" 2>&1 &
server_pid=$!

SAMAN_VPN_UPDATE_SERVER="$server" "$exe" >>"$out/app.log" 2>&1 &
first=$!
wait_for "the download of $next" 240 logged "update: version=$next downloaded"
grep -q 'GET /updates.json' "$out/server.log" || { echo 'the app did not read updates.json' >&2; exit 1; }
sleep 3
screencapture -x "$out/downloaded-$next.png" || true
kill "$first"
wait_for 'the app to quit' 60 stopped

launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
mkdir -p "$(dirname "$agent")"
cat >"$agent" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$label</string>
<key>ProgramArguments</key><array><string>$exe</string><string>--autostart</string></array>
<key>RunAtLoad</key><true/>
<key>ProcessType</key><string>Interactive</string>
</dict></plist>
EOF
launchctl bootstrap "gui/$(id -u)" "$agent"
wait_for "the start of $next" 240 logged "update: installed from=$version to=$next"
sleep 5
screencapture -x "$out/updated-$next.png" || true
if logged 'opening the app failed'; then
  echo 'Launch Services did not open the updated app' >&2
  exit 1
fi
[ "$("$core" -version)" = "$next" ] || { echo 'the core did not update' >&2; exit 1; }
wait_for 'the newest version to start' 60 pgrep -fl "^$exe --autostart"
codesign --verify --deep --strict "$app"
echo "== Saman VPN updated from $version to $next"
