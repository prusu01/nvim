# fzf: fuzzy history (Ctrl-R), file names (Ctrl-T), cd into folder (Alt-C), search inside files (Alt-G / rgf)
command -v fzf >/dev/null || return

# file lists come from fd: fast, includes dotfiles, skips .git and gitignored files
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS='--height 60% --layout reverse --border --info inline'

export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :300 {}' --bind 'ctrl-/:toggle-preview'"

export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'ls -la --color=always {} | head -100'"

source <(fzf --zsh)

# rgf [text]: live ripgrep search inside files (regex, smart case).
# Enter opens the match in nvim at that line; Ctrl-O opens it and comes back to the list.
rgf() {
  local reload='reload:rg --column --color=always --smart-case --hidden --glob "!.git" -- {q} || :'
  fzf --disabled --ansi --query "$*" \
      --bind "start:$reload" --bind "change:$reload" \
      --bind 'enter:become:nvim {1} +{2}' \
      --bind 'ctrl-o:execute:nvim {1} +{2}' \
      --delimiter : --prompt 'rg> ' \
      --preview 'bat --color=always --style=numbers --highlight-line {2} {1}' \
      --preview-window 'up,60%,+{2}+3/3,~1'
}

# Alt-G: run rgf
rgf-widget() { BUFFER="rgf"; zle accept-line }
zle -N rgf-widget
bindkey '^[g' rgf-widget
