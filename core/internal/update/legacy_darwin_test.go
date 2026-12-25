package update

import (
	"os"
	"path/filepath"
	"testing"
)

// The explicit helper can rename an old bundle; a normal Saman update must
// never relocate it. Other names and occupied destinations also stay.
func TestTheOldBundleIsRenamedOnlyByTheExplicitHelper(t *testing.T) {
	dir := t.TempDir()
	old := filepath.Join(dir, "Firefox VPN.app")
	os.MkdirAll(filepath.Join(old, "Contents"), 0o755)
	if got := relocate(old); got != old {
		t.Fatalf("a Saman update relocated another bundle to %s", got)
	}
	if got := renameBundle(old); got != filepath.Join(dir, "Saman VPN.app") {
		t.Fatalf("renamed to %s", got)
	}
	if _, err := os.Stat(filepath.Join(dir, "Saman VPN.app", "Contents")); err != nil {
		t.Fatal(err)
	}
	other := filepath.Join(dir, "Mine.app")
	os.MkdirAll(other, 0o755)
	if got := renameBundle(other); got != other {
		t.Fatalf("another bundle went to %s", got)
	}
	os.MkdirAll(old, 0o755)
	if got := renameBundle(old); got != old {
		t.Fatalf("the taken name: %s", got)
	}
}
