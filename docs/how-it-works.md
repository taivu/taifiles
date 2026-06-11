# How taifiles works

A guide to the moving parts: GNU Stow, the package layout, the
shared/overlay zsh split, and where secrets and plugins live.

## The big picture

The real config files live in this repo. The paths where programs
*expect* them (`~/.zshrc`, `~/.config/nvim`, ...) are just symlinks
pointing back into the repo. Git tracks the repo; the symlinks make
the configs "installed".

```
            ~/taifiles (git repo)                    $HOME
  ┌──────────────────────────────────┐   ┌───────────────────────────┐
  │ zsh/.zshrc              ◄────────┼───┼── ~/.zshrc            (@) │
  │ zsh/.zprofile           ◄────────┼───┼── ~/.zprofile         (@) │
  │ work-mac/.zshrc.local   ◄────────┼───┼── ~/.zshrc.local      (@) │
  │ git/.gitconfig          ◄────────┼───┼── ~/.gitconfig        (@) │
  │ ghostty/.config/ghostty ◄────────┼───┼── ~/.config/ghostty   (@) │
  │ nvim/.config/nvim       ◄────────┼───┼── ~/.config/nvim      (@) │
  │ tmux/.config/tmux       ◄────────┼───┼── ~/.config/tmux      (@) │
  └──────────────────────────────────┘   └───────────────────────────┘
         edit either side — they're the same file        (@) = symlink
```

Because the home-directory paths are symlinks, editing a config "in
place" (e.g. `:e ~/.zshrc`) edits the repo file. `git status` in
`~/taifiles` then shows the change, ready to commit.

## What stow actually does

Each top-level directory in the repo (except `docs/`) is a **package**.
Inside a package, the directory structure mirrors `$HOME`. Running
`stow <package>` from `~/taifiles` walks that structure and creates a
symlink in the corresponding place under the *parent* directory of the
repo — which is `$HOME`, because the repo lives at `~/taifiles`.

```
  package file                                symlink created
  ──────────────────────────────              ─────────────────────────
  tmux/                      "pretend this is $HOME"
  └── .config/
      └── tmux/              ──────────►      ~/.config/tmux  ──┐
          └── tmux.conf                                         │
                                  (points back into the repo) ◄─┘
```

Stow is lazy about depth: if `~/.config/tmux` doesn't exist yet, it
symlinks the whole directory (one link). If the parent already exists —
like `~/.oh-my-zsh/custom/themes/`, which oh-my-zsh owns — it links
just the one file inside it:

```
  ~/.oh-my-zsh/custom/themes/          (real directory, owned by omz)
  ├── example.zsh-theme                (real file)
  └── johnwick.zsh-theme (@) ──► ~/taifiles/zsh/.oh-my-zsh/custom/themes/...
```

`stow -D <package>` removes the symlinks (uninstall); the files stay
safe in the repo.

## The packages

```
  ~/taifiles
  ├── zsh/        shared shell config + johnwick omz theme   ─┐
  ├── git/        aliases + global ignore (identity stays in  │
  │               untracked ~/.gitconfig.local via [include]) │ stow
  ├── ghostty/    terminal: gruvbox, Lilex, opacity           │ these
  ├── nvim/       LazyVim (plugins pinned in lazy-lock.json)  │
  ├── tmux/       tmux.conf (TPM, gruvbox, C-Space prefix)    │
  ├── work-mac/   per-machine overlay (this machine only)    ─┘
  ├── docs/       reference docs — NOT a stow package
  └── README.md
```

## Shared core + per-machine overlay (zsh)

The `zsh` package holds only config wanted on *every* machine. At the
end, both files source an optional `.local` counterpart — and that
`.local` file is provided by a separate **overlay package** stowed only
on the machine it belongs to:

```
  login shell startup order
  ─────────────────────────

  ~/.zprofile (@) ── zsh/.zprofile ──────── shared: brew, base PATH
        │
        ├── source ~/.zsh_secrets           (untracked — tokens)
        └── source ~/.zprofile.local (@)
                        │
                        └── work-mac/.zprofile.local
                            nvm · phpmon · OrbStack

  ~/.zshrc (@) ────── zsh/.zshrc ────────── shared: oh-my-zsh, johnwick
        │                                   theme, history tuning,
        │                                   convert_to_webp fn
        ├── source ~/.zsh_secrets           (untracked — tokens)
        ├── source ~/.zshrc.local (@)
        │               │
        │               └── work-mac/.zshrc.local
        │                   Herd PHP · Composer · bun · ruby/rbenv ·
        │                   Android/Java · OCSFX_THEME
        └── source ~/.extra                  (untracked — git identity,
                                             private aliases)
```

Each machine stows `zsh` plus **exactly one** overlay. A future
personal laptop gets its own package:

```
  work Mac:       stow zsh work-mac
  personal Mac:   stow zsh personal-mac     (copy work-mac/, trim, stow)
```

If no overlay is stowed, the `[ -f ... ] &&` guards make the source
lines silently no-op — the shared config works standalone.

## What is deliberately NOT in the repo

| Thing                  | Where it lives                  | Why excluded            |
| ---------------------- | ------------------------------- | ----------------------- |
| Tokens / secrets       | `~/.zsh_secrets` (chmod 600)    | git history is forever  |
| Git identity, private aliases | `~/.extra`               | personal, repo is public |
| Git user.name/email    | `~/.gitconfig.local` (written by `~/.extra`, loaded via `[include]`) | identity stays off GitHub |
| tmux plugins (TPM)     | `~/.config/tmux/plugins/`*      | cloned repos, not config |
| nvim plugins           | `~/.local/share/nvim/lazy/`     | reinstalled from lockfile |
| oh-my-zsh itself       | `~/.oh-my-zsh/`                 | installed by its installer |
| gh CLI config          | `~/.config/gh/`                 | contains auth tokens    |

\* this path physically sits inside the repo (because `~/.config/tmux`
is a symlink into it), so it's listed in `.gitignore`.

The pattern: the repo stores *your decisions* (config, pinned versions),
not *installable artifacts* (frameworks, plugin clones) or *secrets*.

## Ghostty's two config files

Ghostty on macOS loads **both** of these, so only one should have
content:

```
  ~/.config/ghostty/config (@)  ──►  taifiles (the real config)
  ~/Library/Application Support/com.mitchellh.ghostty/config
                                ──►  empty pointer — but Cmd+, opens
                                     THIS one, so don't add settings there
```

## Day-to-day workflows

**Changing a config** — just edit it where it is; then:

```sh
cd ~/taifiles && git add -A && git commit -m "describe the change"
```

**Adding a new program's config:**

```sh
mkdir -p ~/taifiles/foo/.config/foo      # mirror the path from $HOME
mv ~/.config/foo ~/taifiles/foo/.config/ # move the real files in
cd ~/taifiles && stow foo                # symlink them back
```

**Fresh machine, from zero** — one line (requires Homebrew):

```sh
bash -c "$(curl -fsSL https://raw.githubusercontent.com/taivu/taifiles/master/bootstrap.sh)" -- work-mac
```

`bootstrap.sh` clones/updates `~/taifiles` and hands off to `install.sh`,
which installs dependencies (stow, tmux, oh-my-zsh, TPM), backs up
conflicting files, stows everything, seeds `~/.zsh_secrets` and
`~/.extra` templates, and installs tmux/nvim plugins. Add `--full` to
also install the apps from the Brewfile. The same steps by hand:

```sh
brew install stow git tmux
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
git clone https://github.com/taivu/taifiles.git ~/taifiles
cd ~/taifiles
stow zsh git ghostty nvim tmux           # shared packages
stow work-mac                            # the overlay for THIS machine
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
# inside tmux: prefix + I to install tmux plugins
# create ~/.zsh_secrets (tokens) and ~/.extra (git identity) by hand
```

> Caveat (manual path only): oh-my-zsh's installer creates a default
> `~/.zshrc`. If a real file already exists where stow needs to place a
> symlink, stow refuses with a "would cause conflicts" error — delete
> (or back up) the file and re-run `stow`. Stow never overwrites real
> files; `install.sh` automates exactly this backup.
