export PATH="$HOME/.local/bin:$PATH"
# BEGIN ANSIBLE MANAGED BLOCK - YAZI
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}
# END ANSIBLE MANAGED BLOCK - YAZI

. "$HOME/.atuin/bin/env"

[[ -f ~/.bash-preexec.sh ]] && source ~/.bash-preexec.sh
eval "$(atuin init bash)"

. "$HOME/.local/bin/env"

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/vince/.lmstudio/bin"
# End of LM Studio CLI section

source /Users/vince/.safe-chain/scripts/init-posix.sh # Safe-chain bash initialization script

# >>> juliaup initialize >>>

# !! Contents within this block are managed by juliaup !!

case ":$PATH:" in
    *:"${HOME}/.juliaup/bin":*)
        ;;

    *)
        export PATH="${HOME}/.juliaup/bin"${PATH:+:${PATH}}
        ;;
esac
# Tab completion for juliaup and julia channel selection
[ -f "${HOME}/.julia/juliaup/completions/bash.sh" ] && source "${HOME}/.julia/juliaup/completions/bash.sh"

# <<< juliaup initialize <<<

# >>> Magnitude CLI PATH >>>
case "$PATH" in
  "$HOME/.magnitude/bin"|"$HOME/.magnitude/bin":*) ;;
  *) export PATH="$HOME/.magnitude/bin:$PATH" ;;
esac
# <<< Magnitude CLI PATH <<<
