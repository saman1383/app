package tunservice

import (
	"os"
	"path/filepath"

	"github.com/saman1383/saman-vpn/core/internal/logx"
)

// Historical path only; Saman VPN never calls removeLegacy.
const legacyFolder = "/Library/Application Support/Firefox VPN TUN"

// removeLegacy removes the old service's folder, if it is there; a failure
// is logged, not returned.
func removeLegacy() {
	if _, err := os.Stat(filepath.Join(legacyFolder, "firefox-vpn-tun")); err == nil {
		if err := os.RemoveAll(legacyFolder); err != nil {
			logx.Warn("TUN service: removing the old service's folder failed err=%s", logx.Err(err))
		}
	}
}
