#!/usr/bin/env bash
# ==============================================================
# taifiles bootstrap — the curl-able front door
#
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/taivu/taifiles/master/bootstrap.sh)" -- work-mac
#
# Fetches (or updates) the repo at ~/taifiles, then hands off to
# install.sh, which does the real work. Safe to re-run any time.
# ==============================================================
set -euo pipefail

REPO_URL="https://github.com/taivu/taifiles.git"

# /usr/bin/git always exists on macOS as a stub, so checking for git
# proves nothing — check for the Command Line Tools themselves. The GUI
# installer is async, so bail out and let the user re-run afterward.
if [ "$(uname)" = "Darwin" ] && ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  echo "Xcode Command Line Tools installer launched — re-run this one-liner when it finishes."
  exit 1
fi

if [ -d "$HOME/taifiles/.git" ]; then
  echo "==> ~/taifiles exists — updating instead of cloning"
  git -C "$HOME/taifiles" pull --ff-only
else
  git clone "$REPO_URL" "$HOME/taifiles"
fi

# When piped from curl, stdin is the script itself — reconnect the
# terminal so install.sh's overlay prompt still works.
if [ -t 0 ] || ! [ -r /dev/tty ]; then
  exec "$HOME/taifiles/install.sh" "$@"
else
  exec "$HOME/taifiles/install.sh" "$@" < /dev/tty
fi
