# Vendored Go dependency

`sing/` is the unmodified source of [SagerNet/sing](https://github.com/sagernet/sing) at commit [`84ab32b56cb802c5712e1cc30b799c7d6f6cd5a6`](https://github.com/sagernet/sing/commit/84ab32b56cb802c5712e1cc30b799c7d6f6cd5a6), the exact version pinned by the upstream VPN project. The commit is no longer advertised by an upstream branch, so a local replacement makes builds reproducible without depending on a disappearing revision. The upstream `LICENSE` and `go.mod` are retained; `sing` is GPL-3.0-or-later.

The other module replacements in `core/go.mod` point to official GitHub mirrors at the same versions. They do not change the dependency versions.
