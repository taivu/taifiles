# tmux keyboard shortcuts — taifiles setup

The prefix is **`Ctrl+Space`** (rebound from the default `Ctrl+b`).
"`prefix` + x" below means: press `Ctrl+Space`, release, then press `x`.

The **Source** column says where a binding comes from: `tmux` = stock
default, `ours` = set in our tmux.conf, plugin name = added by that
TPM plugin.

## Panes (splits)

| Keys                | Action                                            | Source             |
| ------------------- | ------------------------------------------------- | ------------------ |
| `prefix` + `%`      | Split horizontally, **in current directory**      | ours               |
| `prefix` + `"`      | Split vertically, **in current directory**        | ours               |
| `Ctrl+h/j/k/l`      | Move between panes — no prefix, works in nvim too | vim-tmux-navigator |
| `prefix` + `h/j/k/l`| Move between panes (vim keys, with prefix)        | ours               |
| `Alt+arrows`        | Move between panes — no prefix                    | ours               |
| `prefix` + `arrows` | Move between panes                                | tmux               |
| `prefix` + `z`      | Zoom pane to full window (toggle)                 | tmux               |
| `prefix` + `q`      | Show pane numbers; press a number to jump         | tmux               |
| `prefix` + `{` / `}`| Swap pane with previous / next                    | tmux               |
| `prefix` + `!`      | Break pane out into its own window                | tmux               |
| `prefix` + `x`      | Kill current pane (confirms)                      | tmux               |

## Windows (tabs)

Windows are numbered **from 1** and renumbered when one closes.

| Keys                  | Action                              | Source        |
| --------------------- | ----------------------------------- | ------------- |
| `prefix` + `c`        | New window                          | tmux          |
| `prefix` + `1`…`9`    | Jump to window by number            | tmux          |
| `Shift+Alt+h` / `l`   | Previous / next window — no prefix  | ours          |
| `Shift+Left/Right`    | Previous / next window — no prefix  | ours          |
| `prefix` + `n` / `p`  | Next / previous window              | tmux          |
| `prefix` + `Ctrl+n/p` | Next / previous window              | tmux-sensible |
| `prefix` + `Space`    | Toggle to last-used window          | tmux-sensible |
| `prefix` + `,`        | Rename window                       | tmux          |
| `prefix` + `&`        | Kill window (confirms)              | tmux          |

## Sessions

From the shell (outside tmux):

```sh
tmux                  # new unnamed session
tmux new -s name      # new named session
tmux ls               # list sessions
tmux attach           # attach to most recent session
tmux attach -t name   # attach to a specific session
```

| Keys           | Action                                        | Source |
| -------------- | --------------------------------------------- | ------ |
| `prefix` + `d` | Detach (session keeps running in background)  | tmux   |
| `prefix` + `s` | List sessions; Enter to switch                | tmux   |
| `prefix` + `w` | Preview all windows across sessions           | tmux   |
| `prefix` + `$` | Rename session                                | tmux   |

## Copy mode & clipboard (vi-style)

Enter copy mode with `prefix` + `[`, then navigate with vim keys
(`h/j/k/l`, `w/b`, `/` to search). Yanks go to the **system clipboard**
(tmux-yank). Mouse selection copies on release too.

| Keys (in copy mode) | Action                                  | Source    |
| ------------------- | --------------------------------------- | --------- |
| `v`                 | Start selection                         | ours      |
| `Ctrl+v`            | Toggle rectangle (block) selection      | ours      |
| `y`                 | Yank selection to clipboard and exit    | tmux-yank |
| `q`                 | Exit copy mode                          | tmux      |

| Keys (normal mode) | Action                                       | Source    |
| ------------------ | -------------------------------------------- | --------- |
| `prefix` + `y`     | Copy current shell command line to clipboard | tmux-yank |
| `prefix` + `Y`     | Copy current pane's working directory        | tmux-yank |
| `prefix` + `]`     | Paste tmux buffer                            | tmux      |

## Plugins & config

| Keys           | Action                                        | Source        |
| -------------- | --------------------------------------------- | ------------- |
| `prefix` + `I` | Install plugins listed in tmux.conf (TPM)     | tpm           |
| `prefix` + `U` | Update installed plugins                      | tpm           |
| `prefix` + `R` | Reload tmux config                            | tmux-sensible |
| `prefix` + `:` | tmux command prompt                           | tmux          |

Mouse is enabled: click to focus panes/windows, scroll to move through
history, drag to select-and-copy.
