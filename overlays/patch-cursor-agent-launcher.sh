#!/usr/bin/env bash
# Point a Cursor IDE launcher at the Nix-packaged unified CLI.
# The upstream script installs and updates ~/.local/bin/cursor-agent itself.
set -euo pipefail

launcher=${1:?launcher path}
cli=${2:?cursor-agent path}

if ! grep -Fq 'exec ~/.local/bin/cursor-agent "$@"' "$launcher"; then
  echo "patch-cursor-agent-launcher: $launcher does not exec ~/.local/bin/cursor-agent" >&2
  exit 1
fi

tmp=$(mktemp)
awk -v cli="$cli" '
  $0 == "elif [ \"$1\" = \"agent\" ] && [ \"$CURSOR_CLI_BLOCK_CURSOR_AGENT\" != \"true\" ]; then" {
    print
    print "\t# The unified CLI is packaged by Nixie. Do not install or update it here."
    print "\tshift"
    print "\tif [ ! -x \"" cli "\" ]; then"
    print "\t\techo \"Error: packaged cursor-agent is missing: " cli "\" 1>&2"
    print "\t\texit 1"
    print "\tfi"
    print "\texport CURSOR_CLI_COMPAT=1"
    print "\texec \"" cli "\" \"$@\""
    skip = 1
    next
  }
  skip && $0 == "else" {
    skip = 0
  }
  skip { next }
  { print }
' "$launcher" > "$tmp"

if grep -Fq '~/.local/bin/cursor-agent' "$tmp" || grep -Fq 'cursor.com/install' "$tmp"; then
  echo "patch-cursor-agent-launcher: $launcher still refers to the home-directory CLI" >&2
  rm -f "$tmp"
  exit 1
fi

if ! grep -Fq "exec \"$cli\"" "$tmp"; then
  echo "patch-cursor-agent-launcher: $launcher was not pointed at $cli" >&2
  rm -f "$tmp"
  exit 1
fi

chmod u+w "$launcher"
cat "$tmp" > "$launcher"
rm -f "$tmp"
chmod +x "$launcher"
