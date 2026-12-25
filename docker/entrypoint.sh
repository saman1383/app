#!/bin/sh
# Starts the core. The data folder is the volume /var/lib/saman-vpn.
# The first start opens the panel and the proxy to the network
# (saman-vpn-core -setup-server) and prints the logins.
set -eu

data=/var/lib/saman-vpn
mkdir -p "$data"
if [ ! -f "$data/config.json" ]; then
  saman-vpn-core -data-dir "$data" -setup-server=-
fi
exec saman-vpn-core -plain -data-dir "$data"
