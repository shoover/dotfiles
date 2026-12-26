# .zshrc linked from dotfiles. Add local overrides to ~/.zshrc.local.

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

plugins=(git)

source $ZSH/oh-my-zsh.sh

# User configuration

# robbyrussell's directory and git info, with input on its own line after a
# single-character prompt colored by the last exit status.
PROMPT="%{$fg[cyan]%}%4~%{$reset_color%}"
PROMPT+=' $(git_prompt_info)'
PROMPT+=$'\n'"%(?:%{$fg_bold[green]%}:%{$fg_bold[red]%})%1{➜%}%{$reset_color%} "

if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='nano'
else
  export EDITOR='emacsclient'
fi

# Interactive git checkout. Thanks, Julia Evans.
alias gcoi='git checkout $(git branch | fzf | sed "s/^[* ] //")'

alias m="make"
alias j="just"
alias jb="just build"
alias jt="just test"

# Run commands, stream their output to the terminal as usual, and put the
# whole transcript (stdout+stderr) on the clipboard when done. Commands run
# in a subshell, so cd/exports inside don't leak. Returns the commands'
# exit status.
#   pbtee 'cmd1; cmd2'        # or a single-quoted multiline block
#   pbtee <<'EOF' ... EOF     # commands on stdin
pbtee() {
  local script
  if (( $# )); then
    script="$*"
  else
    script=$(cat)
  fi
  [[ -n "$script" ]] || { echo "pbtee: no commands given" >&2; return 2; }
  local log
  log=$(mktemp "${TMPDIR:-/tmp}/pbtee.XXXXXX") || return
  ( set -o pipefail; ( eval "$script" ) 2>&1 | tee "$log" )
  local rc=$?
  pbcopy < "$log"
  rm -f "$log"
  return $rc
}

eval "$(direnv hook zsh)"

# wt (macos/bin/wt) can remove the worktree this shell is in. A script cannot
# change this shell's directory, so move to the main checkout when that happens;
# otherwise direnv's prompt hook fails with "Getwd failed". The main checkout is
# read first because git cannot find it once the worktree is gone.
wt() {
  local main
  main=$(git worktree list --porcelain 2>/dev/null | awk '/^worktree / { print substr($0, 10); exit }')
  command wt "$@"
  local exit_status=$?
  if [[ ! -d $PWD ]]; then
    cd "$main" && echo "wt: moved to $main"
  fi
  return $exit_status
}

# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)

# fnm
FNM_PATH="/opt/homebrew/opt/fnm/bin"
if [ -d "$FNM_PATH" ]; then
    eval "$(fnm env --use-on-cd --shell zsh)"
fi

# Local overrides
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
