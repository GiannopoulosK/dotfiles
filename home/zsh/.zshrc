# Setup on a new machine. oh-my-zsh is required; any tool below that isn't
# installed is skipped.
#   sudo dnf install zsh fzf zoxide zsh-autosuggestions zsh-syntax-highlighting
#   sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --keep-zshrc
#   git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.oh-my-zsh/custom/themes/powerlevel10k

# Powerlevel10k instant prompt. Keep at the top: nothing above it may print.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# PATH: set before anything below runs a tool. -U drops duplicates.
typeset -U path
path=("$HOME/.local/bin" "$HOME/.npm-global/bin" $path)

# oh-my-zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
HYPHEN_INSENSITIVE="true"
zstyle ':omz:update' mode reminder
plugins=(sudo history)  # git aliases are defined below
source $ZSH/oh-my-zsh.sh

# nvm (inactive until nvm is installed)
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Tools. Each line is skipped when the tool isn't installed.
(( $+commands[fzf] ))      && source <(fzf --zsh)              # Ctrl+R history, Ctrl+T files, Alt+C cd
(( $+commands[zoxide] ))   && eval "$(zoxide init zsh)"        # z <dir>
(( $+commands[teleproj] )) && eval "$(teleproj init zsh)"
(( $+commands[ng] ))       && source <(ng completion script)   # Angular CLI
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

# Prompt config (run `p10k configure` to regenerate)
[[ -r ~/.p10k.zsh ]] && source ~/.p10k.zsh

# Fedora packages: zsh-autosuggestions, zsh-syntax-highlighting.
# Syntax highlighting must be the very last thing sourced.
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#666666"
[[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
