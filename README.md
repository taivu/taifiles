# taifiles

My dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/).

Each top-level directory is a stow "package" whose contents mirror paths
relative to `$HOME`:

| Package    | What it manages                                                       |
| ---------- | --------------------------------------------------------------------- |
| `zsh`      | Shared `~/.zshrc` + `~/.zprofile` and the custom `johnwick` omz theme |
| `git`      | `~/.gitconfig` (aliases, lfs; identity via untracked `~/.gitconfig.local`) + global ignore |
| `ghostty`  | `~/.config/ghostty/`                                                  |
| `nvim`     | `~/.config/nvim/` (LazyVim, plugin versions pinned in lazy-lock.json) |
| `tmux`     | `~/.config/tmux/` (TPM plugins, gruvbox theme, C-Space prefix)        |
| `work-mac` | Overlay: `~/.zshrc.local` + `~/.zprofile.local` for the work machine  |

`docs/` is **not** a stow package — it holds reference docs for this setup:
[how it all works](docs/how-it-works.md) (diagrams) and
[tmux shortcuts](docs/tmux-shortcuts.md). Its `.stow-local-ignore` makes
stowing it a harmless no-op. (Avoid `stow */` anyway — it would also stow
every machine overlay at once; name your packages.)

## Shared vs per-machine

The `zsh` package holds only portable config (oh-my-zsh, theme, history,
PATH basics). At the end, `.zshrc` and `.zprofile` each source a
`~/.{zshrc,zprofile}.local` if present — that file comes from a per-machine
**overlay package** like `work-mac` (Herd PHP, nvm, Android SDK, etc.).
Stow `zsh` everywhere, plus exactly one overlay per machine. For a new
machine, copy `work-mac/` to e.g. `personal-mac/`, trim it, and stow that.

## Setup on a new machine

One-liner (clones the repo, then runs the installer):

```sh
bash -c "$(curl -fsSL https://raw.githubusercontent.com/taivu/taifiles/master/bootstrap.sh)" -- work-mac
```

Add `--full` to also install apps from the Brewfile. Or, by hand:

```sh
git clone https://github.com/taivu/taifiles.git ~/taifiles
~/taifiles/install.sh work-mac          # bootstrap: deps + symlinks
~/taifiles/install.sh work-mac --full   # ...or also install apps (Brewfile)
```

`install.sh` installs config-critical dependencies (stow, tmux, oh-my-zsh,
TPM), backs up any conflicting files to `~/.taifiles-backup-<timestamp>/`,
stows everything, and seeds `~/.zsh_secrets` + `~/.extra` templates. It's
idempotent — re-run it any time to repair symlinks. Run with no overlay
argument to be prompted, or do it manually:

```sh
brew install stow
cd ~/taifiles
stow zsh git ghostty nvim tmux   # shared packages (or pick à la carte)
stow work-mac                    # plus the overlay matching this machine
```

The repo must be cloned to `~/taifiles` (stow targets the parent directory
by default).

### Prerequisites

- `zsh` package expects [oh-my-zsh](https://ohmyz.sh/) to be installed.
- `git` package sets `filter.lfs.required = true`, so `git-lfs` must be
  installed (`brew install git-lfs`; included in the Brewfile).
- `tmux` package expects [TPM](https://github.com/tmux-plugins/tpm):
  `git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm`,
  then `prefix + I` inside tmux to install the plugins.
- Secrets are **not** in this repo. `.zshrc`/`.zprofile` source `~/.zsh_secrets`
  if it exists — recreate that file by hand on each machine.
- Git identity and private aliases live in untracked `~/.extra`, sourced at
  the end of `.zshrc` (install.sh seeds a template).

## Adding a new config

1. Make a package directory mirroring the path from `$HOME`, e.g.
   `mkdir -p ~/taifiles/foo/.config/foo`
2. Move the real config into it:
   `mv ~/.config/foo/config.toml ~/taifiles/foo/.config/foo/`
3. `cd ~/taifiles && stow foo`

## Removing

`cd ~/taifiles && stow -D <package>` removes the symlinks (the files stay
safely in the repo).
