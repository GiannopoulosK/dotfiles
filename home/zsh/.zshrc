# Setup on a new machine. Any tool below that isn't installed is skipped.
#   sudo dnf install zsh fzf zoxide starship zsh-autosuggestions zsh-syntax-highlighting

# PATH: set before anything below runs a tool. -U drops duplicates.
typeset -U path
path=("$HOME/.local/bin" "$HOME/.npm-global/bin" $path)

# History: shared between terminals, timestamps, no duplicates. Commands that
# start with a space are not saved.
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=10000
setopt extended_history hist_expire_dups_first hist_ignore_dups \
       hist_ignore_space hist_verify share_history
alias history='fc -l 1'  # the whole history, not the last 16

# Directories: type a folder's name to cd into it; cd keeps a stack of recent
# folders (d lists it, 1-9 jump back).
setopt auto_cd auto_pushd pushd_ignore_dups pushdminus
alias -g ...='../..'
alias -g ....='../../..'
alias -- -='cd -'
alias d='dirs -v | head -n 10'
for i in {1..9}; do alias "$i"="cd -$i"; done; unset i

# Completion: a menu you can move through; case- and -/_-insensitive. The cache
# is rebuilt once a day; other days compinit trusts it, which is much faster.
zmodload zsh/complist
autoload -Uz compinit
() {
  setopt local_options extended_glob
  local dump=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump
  mkdir -p ${dump:h}
  if [[ ! -s $dump || -n $dump(#qN.mh+24) ]]; then
    compinit -d $dump && touch $dump
  else
    compinit -C -d $dump
  fi
}
unsetopt menu_complete flow_control
setopt auto_menu complete_in_word always_to_end
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]-_}={[:upper:][:lower:]_-}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path ${XDG_CACHE_HOME:-$HOME/.cache}/zsh/compcache

# Keys (emacs mode): Up/Down search history for what you've typed so far;
# Home, End, Delete, Ctrl+Left/Right and Shift+Tab work; Ctrl+X Ctrl+E edits
# the command in $EDITOR.
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line
bindkey '^[OH' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[OF' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[3;5~' kill-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[Z' reverse-menu-complete
bindkey '^X^E' edit-command-line
bindkey ' ' magic-space

# Terminal title: the folder, or the running command.
_title_precmd()  { print -Pn '\e]0;%~\a' }
_title_preexec() { print -rn -- $'\e]0;'"${1[1,60]}"$'\a' }
autoload -Uz add-zsh-hook
add-zsh-hook precmd _title_precmd
add-zsh-hook preexec _title_preexec

# Misc
setopt interactive_comments long_list_jobs multios
alias ls='ls --color=tty'
alias l='ls -lah'
alias la='ls -lAh'
alias ll='ls -lh'
alias md='mkdir -p'
alias grep='grep --color=auto --exclude-dir={.git,.venv,venv,node_modules,.idea}'

# nvm (inactive until nvm is installed)
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Tools. Each line is skipped when the tool isn't installed.
(( $+commands[fzf] ))      && source <(fzf --zsh)              # Ctrl+R history, Ctrl+T files, Alt+C cd
(( $+commands[zoxide] ))   && eval "$(zoxide init zsh)"        # z <dir>
(( $+commands[teleproj] )) && eval "$(teleproj init zsh)"
# Angular CLI completion. `ng completion script` takes about 0.5 s (it starts
# Node), so its output is cached and rebuilt only when the CLI is updated.
if (( $+commands[ng] )); then
  _ng_comp=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/ng-completion.zsh
  [[ -s $_ng_comp && $_ng_comp -nt ${commands[ng]:A} ]] || ng completion script >| $_ng_comp 2>/dev/null
  source $_ng_comp
  unset _ng_comp
fi
[[ -r ~/.local/share/streamwarp/completions.zsh ]] && source ~/.local/share/streamwarp/completions.zsh

# Git
alias gs='git status'
alias gst='git status -sb'
alias gf='git fetch'                 # prunes too: fetch.prune is on in git config
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit'
alias gp='git push'
alias gpf='git push --force'
alias gpfl='git push --force-with-lease'
alias gpl='git pull'
alias gsw='git switch'
alias gb='git branch'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate --all'
alias gca='git commit --amend'
alias gfix='git commit --fixup'      # gfix <commit>, then gri <commit>~ squashes it in
alias gri='git rebase -i'
alias glast='git log -1 HEAD'
alias gunstage='git restore --staged'
alias gundo='git reset --soft HEAD~1'

# Other aliases
alias c="clear"
alias e="exit"

mkcd() {
  mkdir -p -- "$1" && cd -- "$1"
}

# Prompt: starship, configured in ~/.config/starship.toml
(( $+commands[starship] )) && eval "$(starship init zsh)"

# Fedora packages: zsh-autosuggestions, zsh-syntax-highlighting.
# Syntax highlighting must be the very last thing sourced.
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#666666"
[[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
