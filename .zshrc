
# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/opt/anaconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/opt/anaconda3/etc/profile.d/conda.sh" ]; then
        . "/opt/anaconda3/etc/profile.d/conda.sh"
    else
        export PATH="/opt/anaconda3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"
export PATH="/opt/homebrew/lib/ruby/gems/3.4.0/bin:$PATH"
export PATH="/opt/homebrew/opt/ruby/bin:/opt/homebrew/lib/ruby/gems/3.4.0/bin:$HOME/.local/share/gem/ruby/3.4.0/bin:$PATH"
eval "$(oh-my-posh init zsh --config ~/themes.json)"
export TERM=xterm-256color
source $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# bun completions
[ -s "/Users/christian/.bun/_bun" ] && source "/Users/christian/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

bindkey '^I' autosuggest-accept
alias ls="eza --icons"
alias ll="eza -lah --icons"
alias la="eza -a --icons"

eval "$(zoxide init zsh)"

cdf() {
  local query="$1"
  local dir

  if [[ -n "$query" ]]; then
    dir="$(fd "$query" -t d | fzf --query "$query")"
  else
    dir="$(fd -t d | fzf)"
  fi

  [[ -n "$dir" ]] && cd "$dir"
}

cff() {
  local query="$1"
  local file

  if [[ -n "$query" ]]; then
    file="$(fd "$query" -t f | fzf --query "$query")"
  else
    file="$(fd -t f | fzf)"
  fi

  [[ -n "$file" ]] && cd "$(dirname "$file")"
}

alias fd='fd --hidden --follow --exclude .git'

alias mv="mv -i"

alias mkdir="mkdir -p"

alias df="df -h"

PATH=$PATH:/usr/local/opt/riscv-gnu-toolchain/bin

alias lg="lazygit"

alias claude="claude --dangerously-skip-permissions"
alias cc="claude --dangerously-skip-permissions"
alias ccr="claude --resume"

alias gdb=riscv64-elf-gdb

alias mq="make qemu"

alias sshn="ssh cs144@192.168.64.3"

# Start the CS144 VM in UTM (then: ssh cs144@192.168.64.3)
alias bootn='/Applications/UTM.app/Contents/MacOS/utmctl start "CS144 2026 ARM GNU/Linux VM"'
