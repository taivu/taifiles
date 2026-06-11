# ==============================================================
# Shared .zshrc — portable interactive-shell config (taifiles)
#
# Runs for every new terminal. Only things wanted on EVERY
# machine belong here; machine-specific toolchains go in
# ~/.zshrc.local, provided by an overlay package (e.g. work-mac).
# ==============================================================

# --- oh-my-zsh -------------------------------------------------
# Prompt/plugin framework. The "johnwick" theme is my custom one,
# tracked in taifiles (zsh/.oh-my-zsh/custom/themes/). The git
# plugin adds aliases (gst, gco, gp...) and branch info helpers.
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="johnwick"
plugins=(git)
source $ZSH/oh-my-zsh.sh

# --- history tuning --------------------------------------------
# Big, deduplicated history shared live across all open terminals.
HISTSIZE=200000              # in-memory ≥ SAVEHIST so sharing/dedup see the whole file
SAVEHIST=200000              # lines kept on disk in $HISTFILE
HISTFILE=~/.zsh_history
setopt HIST_IGNORE_DUPS      # skip a command if it repeats the previous one
setopt HIST_IGNORE_ALL_DUPS  # adding a command removes older duplicates
setopt SHARE_HISTORY         # terminals see each other's commands immediately (implies append)
setopt HIST_IGNORE_SPACE     # commands starting with a space aren't saved

# --- utilities --------------------------------------------------
# convert_to_webp <dir>: convert every png/jpg/jpeg in <dir> to .webp
# at quality 100 (requires cwebp, `brew install webp`). The (N) glob
# qualifier makes an empty directory a no-op instead of an error.
convert_to_webp() {
  if [ -z "$1" ]; then echo "Usage: convert_to_webp <directory>"; return 1; fi
  if [ ! -d "$1" ]; then echo "Directory does not exist: $1"; return 1; fi
  local f
  for f in "$1"/*.(png|jpg|jpeg)(N); do
    cwebp -q 100 "$f" -o "${f%.*}.webp"
  done
}

# --- secrets ----------------------------------------------------
# Private tokens (Font Awesome npm, etc). Lives outside the repo;
# recreate ~/.zsh_secrets by hand on each machine.
[ -f ~/.zsh_secrets ] && source ~/.zsh_secrets

# --- machine-specific ------------------------------------------
# Per-machine toolchains (PHP, Android, node managers...). Comes
# from an overlay stow package: `stow work-mac` on the work Mac.
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# --- personal extras --------------------------------------------
# Untracked, never in the repo: git identity, private aliases —
# anything that shouldn't be public. (Mathias Bynens' ~/.extra
# pattern.) install.sh seeds a template.
[ -f ~/.extra ] && source ~/.extra
