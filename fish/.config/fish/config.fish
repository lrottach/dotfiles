fish_add_path ~/.local/bin

if status is-interactive
    fish_config theme choose dracula_pro_dark

    atuin init fish | source
    starship init fish | source
    zoxide init fish | source
end
