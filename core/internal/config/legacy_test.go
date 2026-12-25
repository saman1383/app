package config

import (
	"os"
	"path/filepath"
	"testing"
)

// The explicit compatibility helper moves an old folder once, never over a
// Saman folder. Normal Saman startup must not call it.
func TestTheOldDataFolderMovesToTheNewName(t *testing.T) {
	for _, names := range [][2]string{{"Firefox VPN Client", "Saman VPN"}, {"firefox-vpn-client", "saman-vpn"}} {
		base := t.TempDir()
		old, dir := filepath.Join(base, names[0]), filepath.Join(base, names[1])
		os.MkdirAll(filepath.Join(old, "accounts"), 0o700)
		os.WriteFile(filepath.Join(old, "config.json"), []byte("{}"), 0o600)
		MoveLegacyDataDir(dir)
		if _, err := os.Stat(filepath.Join(dir, "config.json")); err != nil {
			t.Fatalf("%s: not moved: %v", names[0], err)
		}
		if _, err := os.Stat(old); !os.IsNotExist(err) {
			t.Fatalf("%s: still there: %v", names[0], err)
		}
		// A new folder exists: the old one stays apart.
		os.MkdirAll(old, 0o700)
		MoveLegacyDataDir(dir)
		if _, err := os.Stat(old); err != nil {
			t.Fatalf("%s: moved over the new folder: %v", names[0], err)
		}
	}
	// user-data beside the app keeps its name.
	base := t.TempDir()
	os.MkdirAll(filepath.Join(base, "Firefox VPN Client"), 0o700)
	MoveLegacyDataDir(filepath.Join(base, DataDirName))
	if _, err := os.Stat(filepath.Join(base, DataDirName)); !os.IsNotExist(err) {
		t.Fatalf("user-data was made: %v", err)
	}
}

func TestNormalDataDirDoesNotImportAnotherClient(t *testing.T) {
	base := t.TempDir()
	exe := filepath.Join(base, "app")
	old := filepath.Join(base, "share", "firefox-vpn-client")
	if err := os.MkdirAll(old, 0o700); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(old, "config.json"), []byte("{}"), 0o600); err != nil {
		t.Fatal(err)
	}
	getenv := func(key string) string {
		if key == "XDG_DATA_HOME" {
			return filepath.Join(base, "share")
		}
		return base
	}
	exists := func(path string) bool { return path == filepath.Join(exe, "saman-vpn") }
	got := defaultDataDirFor(exe, "linux", getenv, exists)
	if got != filepath.Join(base, "share", "saman-vpn") {
		t.Fatalf("data folder = %s", got)
	}
	if _, err := os.Stat(filepath.Join(old, "config.json")); err != nil {
		t.Fatalf("another client's data changed: %v", err)
	}
	if _, err := os.Stat(got); !os.IsNotExist(err) {
		t.Fatalf("an old folder was implicitly imported: %v", err)
	}
}
