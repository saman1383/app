package update

// These helpers are kept for explicit historical compatibility only. Saman
// VPN never calls Migrate or relocates an upstream installation, and its
// packages contain no Firefox-named aliases.

const (
	appName    = "Saman VPN"
	oldAppName = "Firefox VPN"
)

// relocate returns the Saman app's folder after an update; it is not renamed
// from another client's folder.
var relocate = func(appDir string) string { return appDir }
