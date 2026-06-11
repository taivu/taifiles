#!/usr/bin/env bash
# ==============================================================
# taifiles installer
#
# Usage:
#   ./install.sh [overlay] [--full]
#
#   overlay   per-machine package to stow (e.g. work-mac).
#             Omit it to be prompted, or pass "none" to skip.
#   --full    also install the apps the configs are for
#             (ghostty, neovim, fonts...) from the Brewfile.
#
# What it does, in order:
#   1. installs config-critical dependencies (stow, tmux, oh-my-zsh, TPM)
#   2. backs up any real files that sit where symlinks need to go
#      (into ~/.taifiles-backup-<timestamp>/)
#   3. stows the shared packages + the chosen machine overlay
#   4. seeds ~/.zsh_secrets + ~/.extra templates, installs tmux/nvim plugins
#
# Idempotent: safe to re-run any time; doubles as "repair my symlinks".
# ==============================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHARED_PACKAGES=(zsh git ghostty nvim tmux)
BACKUP_DIR="$HOME/.taifiles-backup-$(date +%Y%m%d-%H%M%S)"

info()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33mwarning:\033[0m %s\n' "$*"; }
die()   { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

# --- parse arguments --------------------------------------------
OVERLAY=""
FULL=0
for arg in "$@"; do
  case "$arg" in
    --full) FULL=1 ;;
    -h|--help) awk 'NR>1 && !/^#/{exit} NR>1{sub(/^# ?/,""); print}' "$0"; exit 0 ;;
    -*) die "unknown flag: $arg (try --help)" ;;
    *) OVERLAY="$arg" ;;
  esac
done

# --- preflight ---------------------------------------------------
# Stow targets the PARENT of the repo directory, so the repo must
# live directly under $HOME for symlinks to land in the right place.
[ "$REPO_DIR" = "$HOME/taifiles" ] || die "repo must be cloned to ~/taifiles (found: $REPO_DIR)"
[ "$(uname)" = "Darwin" ] || warn "this script is written for macOS; proceeding anyway"
# The conflict-backup step compares paths with `readlink -f`, which BSD
# readlink only gained in macOS 12.3 — bail out loudly instead of
# silently skipping backups and failing in stow.
readlink -f / >/dev/null 2>&1 || die "this script needs 'readlink -f' (macOS 12.3+)"

# --- dependencies ------------------------------------------------
if ! command -v brew >/dev/null; then
  die "Homebrew is required. Install it first: https://brew.sh"
fi

if [ "$FULL" -eq 1 ]; then
  info "Installing everything from the Brewfile (--full)"
  brew bundle --file "$REPO_DIR/Brewfile"
else
  for pkg in stow tmux; do
    command -v "$pkg" >/dev/null || { info "Installing $pkg"; brew install "$pkg"; }
  done
fi

# oh-my-zsh: required by the zsh package (theme + plugin framework).
# Its installer writes a default ~/.zshrc — harmless, the backup step
# below moves it out of the way before stowing.
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  info "Installing oh-my-zsh"
  RUNZSH=no CHSH=no sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# TPM: required by the tmux package. Cloned into a path that is
# inside the repo via the ~/.config/tmux symlink, and gitignored.
# Clone happens after stowing if the symlink doesn't exist yet, so
# just record whether we need it.

# --- choose the machine overlay ---------------------------------
# Overlays are top-level dirs that aren't shared packages or docs.
# (no mapfile — macOS ships bash 3.2)
AVAILABLE_OVERLAYS=()
while IFS= read -r d; do AVAILABLE_OVERLAYS+=("$d"); done < <(
  find "$REPO_DIR" -mindepth 1 -maxdepth 1 -type d -not -name '.*' -not -name docs \
    $(printf -- '-not -name %s ' "${SHARED_PACKAGES[@]}") -exec basename {} \; | sort
)
if [ -z "$OVERLAY" ] && [ "${#AVAILABLE_OVERLAYS[@]}" -gt 0 ]; then
  echo "Which machine is this? Available overlays:"
  # invalid input leaves $choice empty — re-prompt instead of silently
  # proceeding with no overlay
  select choice in "${AVAILABLE_OVERLAYS[@]}" "none"; do
    [ -n "$choice" ] && { OVERLAY="$choice"; break; }
    echo "Pick a number from the list."
  done
fi
[ "$OVERLAY" = "none" ] && OVERLAY=""
if [ -n "$OVERLAY" ] && [ ! -d "$REPO_DIR/$OVERLAY" ]; then
  die "overlay '$OVERLAY' not found (available: ${AVAILABLE_OVERLAYS[*]:-none})"
fi

PACKAGES=("${SHARED_PACKAGES[@]}")
[ -n "$OVERLAY" ] && PACKAGES+=("$OVERLAY")

# --- back up conflicting real files ------------------------------
# Stow refuses to overwrite real files. For every file a package
# provides, if a real file (or a foreign symlink) occupies the target
# path, move it into the backup dir, preserving its relative path.
info "Checking for conflicts: ${PACKAGES[*]}"
for pkg in "${PACKAGES[@]}"; do
  while IFS= read -r -d '' f; do
    rel="${f#"$REPO_DIR/$pkg/"}"
    target="$HOME/$rel"
    if [ -e "$target" ] || [ -L "$target" ]; then
      # resolve where the target really points; skip if already ours
      if [ "$(readlink -f "$target" 2>/dev/null || true)" = "$(readlink -f "$f")" ]; then
        continue
      fi
      info "Backing up $target"
      mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
      mv "$target" "$BACKUP_DIR/$rel"
    fi
  done < <(find "$REPO_DIR/$pkg" -type f -print0)
done
[ -d "$BACKUP_DIR" ] && info "Conflicting files moved to $BACKUP_DIR"

# --- stow ---------------------------------------------------------
info "Stowing: ${PACKAGES[*]}"
cd "$REPO_DIR"
stow --restow "${PACKAGES[@]}"

# --- post-setup ---------------------------------------------------
# Secrets template (never tracked; .zshrc/.zprofile source it).
if [ ! -f "$HOME/.zsh_secrets" ]; then
  info "Creating ~/.zsh_secrets template — fill in your tokens"
  cat > "$HOME/.zsh_secrets" <<'EOF'
# Private environment variables — sourced by .zshrc and .zprofile.
# This file is NOT tracked in the taifiles repo.

# export NPM_TOKEN=...
# export AUTH_TOKEN_FONT_AWESOME=...
EOF
  chmod 600 "$HOME/.zsh_secrets"
fi

# Personal extras template (never tracked; .zshrc sources it).
# Git identity lives here so the public repo never contains it.
if [ ! -f "$HOME/.extra" ]; then
  info "Creating ~/.extra template — set your git identity in it"
  cat > "$HOME/.extra" <<'EOF'
# Personal, untracked config — sourced at the end of .zshrc.
# Git credentials: not in the repository, to prevent people from
# accidentally committing under my name.
# Identity goes to ~/.gitconfig.local (untracked, included by the
# tracked .gitconfig) — NOT --global, which would dirty the tracked file.
#GIT_AUTHOR_NAME="Your Name"
#GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME"
#git config --file ~/.gitconfig.local user.name "$GIT_AUTHOR_NAME"
#GIT_AUTHOR_EMAIL="you@example.com"
#GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
#git config --file ~/.gitconfig.local user.email "$GIT_AUTHOR_EMAIL"
EOF
fi

# TPM + tmux plugins (now that ~/.config/tmux exists).
if [ ! -d "$HOME/.config/tmux/plugins/tpm" ]; then
  info "Installing TPM (tmux plugin manager)"
  git clone -q https://github.com/tmux-plugins/tpm "$HOME/.config/tmux/plugins/tpm"
fi
info "Installing tmux plugins"
"$HOME/.config/tmux/plugins/tpm/bin/install_plugins" >/dev/null

# nvim plugins restore only makes sense if nvim is installed (--full
# installs it; bootstrapper mode may not have it).
if command -v nvim >/dev/null; then
  info "Restoring nvim plugins from lazy-lock.json"
  nvim --headless "+Lazy! restore" +qa >/dev/null 2>&1 || warn "nvim plugin restore failed — run :Lazy restore manually"
fi

# --- summary ------------------------------------------------------
echo
info "Done. Stowed: ${PACKAGES[*]}"
[ -d "$BACKUP_DIR" ] && echo "  • Replaced files are in $BACKUP_DIR — review then delete"
[ -z "$OVERLAY" ] && echo "  • No machine overlay stowed — run: cd ~/taifiles && stow <overlay>"
echo "  • Fill in tokens: ~/.zsh_secrets"
echo "  • Set git identity: ~/.extra"
[ "$FULL" -eq 0 ] && echo "  • Apps not installed in bootstrap mode — for everything: ./install.sh --full"
echo "  • Open a new terminal (or restart ghostty/tmux) to pick everything up"
