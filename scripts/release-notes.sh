#!/usr/bin/env bash
# Prints a release's notes: README.md's download table and nothing else, as
# the README has it. Its links are releases/latest/download/<fixed name>, so
# the table on every release, old ones included, fetches the newest files.
#
#   bash scripts/release-notes.sh
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "## Download"
echo
# The download table alone: support the Markdown table in this README and
# the HTML form used by translated documentation.
awk '
  /^<table>/ { html = 1 }
  html { print }
  /^<\/table>/ && html { exit }
  /^\| Platform \| Package \|/ { markdown = 1 }
  markdown && /^\|/ { print; next }
  markdown { exit }
' "$root/README.md"
