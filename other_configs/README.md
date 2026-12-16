# other_configs

Snapshot copies (not symlinks) of my other configs, laid out like `~`
so each folder can later be installed with GNU Stow: `stow -d other_configs -t ~ tmux`.

| Folder | Files | Goes to |
|---|---|---|
| tmux  | `.tmux.conf`, `.tmux/scripts/sysstat.sh` (status bar CPU/mem/temp) | `~` |
| zsh   | `.zshrc`, `.aliases`, `.config/zsh/fzf.zsh` | `~` |
| kitty | `.config/kitty/kitty.conf`, `current-theme.conf` | `~` |
| git   | `.gitconfig` | `~` |

Needs: oh-my-zsh, tpm (`~/.tmux/plugins/tpm`), fzf, fd, bat, rg, zoxide, JetBrainsMono Nerd Font.
