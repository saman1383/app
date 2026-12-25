package update

import (
	"os"
	"path/filepath"

	"github.com/saman1383/saman-vpn/core/internal/logx"
)

// renameBundle is an explicit historical helper; it is not called by Saman
// VPN and Saman packages do not include old-name links.
// renameBundle moves a bundle of a version before 1.0.9 (Firefox VPN.app)
// to Saman VPN.app beside it, once an update replaced its contents and
// while nothing of the app runs; it stays where it is when that name is
// taken or the move fails.
func renameBundle(appDir string) string {
	if filepath.Base(appDir) != oldAppName+".app" {
		return appDir
	}
	target := filepath.Join(filepath.Dir(appDir), appName+".app")
	if _, err := os.Lstat(target); err == nil {
		return appDir
	}
	if err := os.Rename(appDir, target); err != nil {
		logx.Warn("update: renaming the app failed app=%s err=%s", appDir, logx.Err(err))
		return appDir
	}
	logx.Info("update: renamed the app from=%s to=%s", appDir, target)
	return target
}

// Migrate is deliberately a no-op for Saman VPN. Its updater never renames
// another client's bundle.
func Migrate(string) error { return nil }
