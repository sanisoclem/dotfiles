function zl --description 'Start or attach to the zellij session of a layout, list the layouts with zl ls, or save a session as its layout with zl save'
    switch "$argv[1]"
        case ls
            argparse --max-args 1 -- $argv; or return
            __zl_list
        case save
            argparse --max-args 3 -- $argv; or return
            __zl_save $argv[2..3]
        case '*'
            argparse --min-args 1 --max-args 1 -- $argv; or return
            __zl_open $argv[1]
    end
end

function __zl_open --argument-names name
    ~/.config/scripts/zellij-layout-sessions $name; or return
    if set -q ZELLIJ
        zellij action switch-session $name
    else
        zellij attach $name
    end
end

function __zl_list
    set -l running (__zl_running_sessions)
    for name in (path basename -E ~/.config/zellij/layouts/*.kdl)
        if contains -- $name $running
            echo "$name (running)"
        else
            echo $name
        end
    end
end

function __zl_save --argument-names name session
    test -n "$session"; or set session $ZELLIJ_SESSION_NAME
    if test -z "$session"
        echo 'zl save: name a session, or run it inside one' >&2
        return 1
    end
    set -l running (__zl_running_sessions)
    if not contains -- $session $running
        echo "zl save: no running zellij session named $session" >&2
        return 1
    end
    test -n "$name"; or set name $session
    set name (string replace -r '\.kdl$' '' -- $name)

    set -l dump (zellij --session $session action dump-layout); or return
    if not set -q dump[1]
        echo "zl save: zellij gave no layout for $session yet, try again in a moment" >&2
        return 1
    end
    set -l file ~/.config/zellij/layouts/$name.kdl
    test -f $file; and cp $file $file.bak
    printf '%s\n' (__zl_add_swap_layouts (__zl_tidy_dump $dump)) >$file
    echo "Saved $session to $file"

    if not contains -- $name $running
        zellij --session $session action rename-session $name; and echo "Renamed session $session to $name"
    end
end

function __zl_running_sessions
    zellij list-sessions --no-formatting 2>/dev/null | string match -v '*EXITED*' | string replace -r ' \[Created .*' ''
end

function __zl_tidy_dump --description 'Start the dumped commands at once, and point downloaded plugins back at their config aliases'
    set -l skip_to ''
    for line in $argv
        if test -n "$skip_to"
            test "$line" = "$skip_to"; and set skip_to ''
            continue
        end
        string match -q -- '*start_suspended true' $line; and continue
        set -l plugin (string match -rg '^(\s+)plugin location="([^"]+)"' -- $line)
        if set -q plugin[2]; and set -l alias_name (__zl_plugin_alias $plugin[2])
            printf '%splugin location="%s"\n' $plugin[1] $alias_name
            string match -q -- '*{' $line; and set skip_to "$plugin[1]}"
            continue
        end
        printf '%s\n' $line
    end
end

function __zl_add_swap_layouts --description 'Give a dumped layout the compact swap layouts when its session had none'
    if string match -qr '^\s*swap_(tiled|floating)_layout ' -- $argv
        printf '%s\n' $argv
        return
    end
    set -l layout_end (contains --index -- '}' $argv)
    printf '%s\n' $argv[1..(math $layout_end - 1)]
    zellij setup --dump-swap-layout compact | string replace -r '^(?=.)' '    '
    printf '%s\n' $argv[$layout_end..-1]
end

function __zl_plugin_alias --argument-names location --description 'Print the one alias the zellij config gives a downloaded plugin'
    string match -q 'zellij:*' -- $location; and return 1
    set -l pattern '^    (\S+) location="'(string escape --style=regex -- $location)'".*'
    set -l names (sed -n '/^plugins {/,/^}/p' ~/.config/zellij/config.kdl | string replace -rf -- $pattern '$1')
    test (count $names) -eq 1; and echo $names
end
