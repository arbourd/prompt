function __prompt_git_symbol
    set -l branch $argv[1]
    command git for-each-ref --format='%(upstream:track,nobracket)|%(upstream:remotename)|%(push:remotename)' \
        refs/heads/$branch 2>/dev/null | read -l -d '|' track upstream push
    or return

    set -l ahead (string match -r 'ahead (\d+)' -- $track)[2]; or set ahead 0
    set -l behind (string match -r 'behind (\d+)' -- $track)[2]; or set behind 0

    # Pushes can go to a different remote (a fork), so count ahead against it
    if test "$ahead" -gt 0 -a -n "$push" -a "$push" != "$upstream"
        and set -l pushed (command git rev-list --count refs/remotes/$push/$branch..@ 2>/dev/null)
        set ahead $pushed
    end

    switch "$behind $ahead"
        case "0 0"
        case "0 *"
            printf " ↑"
        case "* 0"
            printf " ↓"
        case "*"
            printf " ⥄"
    end
end
