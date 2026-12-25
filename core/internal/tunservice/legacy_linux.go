package tunservice

import (
	"os"
	"path/filepath"

	"github.com/saman1383/saman-vpn/core/internal/logx"
)

// Historical paths only; Saman VPN never calls removeLegacy.
const (
	legacyUnit   = "firefox-vpn-tun.service"
	legacyFolder = "/opt/firefox-vpn-tun"
)

// removeLegacy stops and removes the old service and its folder, if they
// are there; a failure is logged, not returned.
func removeLegacy() {
	file := filepath.Join("/etc/systemd/system", legacyUnit)
	if _, err := os.Stat(file); err == nil {
		_ = run("systemctl", "disable", "--now", legacyUnit)
		if err := os.Remove(file); err != nil {
			logx.Warn("TUN service: removing the old service failed err=%s", logx.Err(err))
		}
		_ = run("systemctl", "daemon-reload")
	}
	if _, err := os.Stat(filepath.Join(legacyFolder, "firefox-vpn-tun")); err == nil {
		if err := os.RemoveAll(legacyFolder); err != nil {
			logx.Warn("TUN service: removing the old service's folder failed err=%s", logx.Err(err))
		}
	}
}
