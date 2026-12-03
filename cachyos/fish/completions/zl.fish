complete -c zl -f
complete -c zl -n __fish_is_first_arg -a ls -d 'List the layouts'
complete -c zl -n __fish_is_first_arg -a save -d 'Save a running session as a layout'
complete -c zl -n __fish_is_first_arg -a '(path basename -E ~/.config/zellij/layouts/*.kdl)'
complete -c zl -n '__fish_seen_subcommand_from save; and __fish_is_nth_token 2' -a '(path basename -E ~/.config/zellij/layouts/*.kdl)'
complete -c zl -n '__fish_seen_subcommand_from save; and __fish_is_nth_token 3' -a '(zellij list-sessions --short 2>/dev/null)'
