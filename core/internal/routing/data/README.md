# Android direct-app lists

These GPL-3.0 snapshots are bundled so Saman VPN can route Iranian and Russian apps directly even before its first network update.

- `ir.json`: Iranian Android applications.
- `ru.json`: Russian Android applications.
- Upstream data: [arman-org/android-direct-apps](https://github.com/arman-org/android-direct-apps), `dist/ir.json` and `dist/ru.json` (GPL-3.0).
- License: [GNU GPL v3](../../../../LICENSE).

The runtime checks Saman VPN's own repository for updates and falls back to these snapshots when no downloaded list is available. No package names are sent to an upstream service.
