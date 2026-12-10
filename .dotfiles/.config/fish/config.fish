# ~/.config/fish/config.fish - shipped by whr-init into <whr-repo>/config/; edit it there; whr-config update brings new versions.
# The whr abbreviations, prompt and zoxide are in whr.fish (conf.d/whr.fish).
set -g fish_greeting ""

if status is-interactive
    # fzf key bindings: Ctrl-R history, Ctrl-T files, Alt-C directories
    if type -q fzf
        fzf --fish | source
    end
end

# your own settings below
