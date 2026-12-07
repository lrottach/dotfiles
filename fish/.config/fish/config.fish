fish_add_path ~/.local/bin

if status is-interactive
    # Theme: Dracula Pro (dark) for fish syntax highlighting and starship
    fish_config theme choose dracula_pro_dark
    set -gx STARSHIP_CONFIG ~/.config/starship/starship_dark.toml

    atuin init fish | source
    starship init fish | source
    zoxide init fish | source
end
