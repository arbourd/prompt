function fish_right_prompt -d "Prints right prompt"
    set -l lines (command git status --porcelain=v2 --branch --ignore-submodules 2>/dev/null)
    or return

    set -l branch (string replace -rf '^# branch\.head ' '' -- $lines)
    set -l ab (string replace -rf '^# branch\.ab \+(\d+) -(\d+)$' '$1 $2' -- $lines)
    set -l files (count (string match -v '#*' -- $lines))

    set -l name $branch
    if test "$branch" = "(detached)"
        set name (command git describe --tags --exact-match HEAD 2>/dev/null
            or command git rev-parse --short HEAD 2>/dev/null)
    end

    set -l git_changed_files
    set -l git_color (set_color cyan)
    if test $files -gt 0
        set git_changed_files (set_color yellow)"$files changed "
        set git_color (set_color red)
    end

    set -l git_symbol
    if test -n "$ab"
        string split ' ' -- $ab | read -l -L ahead behind
        # Pushes can go to a different remote (a fork), so count ahead against it
        if test $ahead -gt 0
            set -l refs (command git for-each-ref --format='%(refname) %(push:remotename) %(ahead-behind:HEAD)' \
                refs/heads/$branch "refs/remotes/*/$branch" 2>/dev/null)
            set -l push (string split -f2 ' ' -- $refs[1])
            set -l ref (string escape --style=regex -- "refs/remotes/$push/$branch")
            set -l pushed (string replace -rf "^$ref \S* \d+ (\d+)\$" '$1' -- $refs)
            and test -n "$push"
            and set ahead $pushed
        end

        switch "$behind $ahead"
            case "0 0"
            case "0 *"
                set git_symbol " ↑"
            case "* 0"
                set git_symbol " ↓"
            case "*"
                set git_symbol " ⥄"
        end
    end

    printf '%s%s%s%s' "$git_changed_files" $git_color $name "$git_symbol"
end
