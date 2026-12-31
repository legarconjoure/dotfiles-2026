if status is-interactive
    # Commands to run in interactive sessions can go here
    atuin init fish | source
end


# Added by LM Studio CLI (lms)
set -gx PATH $PATH /Users/vince/.lmstudio/bin
# End of LM Studio CLI section

source /Users/vince/.safe-chain/scripts/init-fish.fish # Safe-chain Fish initialization script

# >>> Magnitude CLI PATH >>>
fish_add_path --path --move --prepend "$HOME/.magnitude/bin"
# <<< Magnitude CLI PATH <<<
