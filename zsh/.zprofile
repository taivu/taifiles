# ==============================================================
# Shared .zprofile — portable login-shell setup (taifiles)
#
# Runs once per login shell, BEFORE .zshrc. Environment that
# everything else depends on (Homebrew, base PATH) goes here.
# Machine-specific setup goes in ~/.zprofile.local (overlay pkg).
# ==============================================================

# --- Homebrew ---------------------------------------------------
# Puts brew and brew-installed tools on PATH. Guarded so this file
# also works on machines without Homebrew (or Intel Macs, where
# brew lives at /usr/local instead).
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"

# --- base PATH --------------------------------------------------
# ~/bin for personal scripts, ~/.local/bin for user-installed tools.
export PATH=$HOME/bin:$HOME/.local/bin:$PATH

# --- secrets ----------------------------------------------------
# Private tokens; lives outside the repo. (Also sourced by .zshrc
# so non-login shells get them too.)
[ -f ~/.zsh_secrets ] && source ~/.zsh_secrets

# --- machine-specific ------------------------------------------
# Per-machine login setup (nvm, OrbStack...). Comes from an
# overlay stow package: `stow work-mac` on the work Mac.
[ -f ~/.zprofile.local ] && source ~/.zprofile.local
