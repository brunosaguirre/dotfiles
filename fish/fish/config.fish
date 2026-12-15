source /usr/share/cachyos-fish-config/cachyos-config.fish

# Starship prompt
starship init fish | source

# overwrite greeting (silences fastfetch from cachyos-config)
function fish_greeting
end

# Adding path manually
set -gx PATH $HOME/.npm-global/bin $PATH
set -gx PATH $HOME/.local/bin $PATH
# API keys are NOT in this repo. They live in ~/.config/fish/secrets.fish
# (chmod 600, outside the stow tree). Copy secrets.fish.example to create it.
if test -f ~/.config/fish/secrets.fish
    source ~/.config/fish/secrets.fish
end
# Start tmux automatically on tty2 and tty3
if status is-login; and status is-interactive; and not set -q TMUX
    set -l current_tty (tty)
    if test "$current_tty" = "/dev/tty2" -o "$current_tty" = "/dev/tty3"
        exec tmux new-session -A -s (basename $current_tty)
    end
end
