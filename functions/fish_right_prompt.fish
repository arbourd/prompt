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
        if test $ahead -gt 0
            set -l refs (command git for-each-ref --format='%(refname) %(ahead-behind:HEAD) %(push) %(upstream) %(push:remotename) %(upstream:remotename)' \
                refs/heads/$branch "refs/remotes/*/$branch" 2>/dev/null)
            set -l local_ref_fields (string split ' ' -- $refs[1])
            set -l push_ref $local_ref_fields[4]
            # Git can omit %(push) for a fork even when a plain push updates the same-name branch.
            if test -z "$push_ref"; and test -n "$local_ref_fields[6]"; and test "$local_ref_fields[6]" != "$local_ref_fields[7]"
                set push_ref refs/remotes/$local_ref_fields[6]/$branch
            end
            if test -n "$push_ref"; and test "$push_ref" != "$local_ref_fields[5]"
                set -l push_ref_pattern (string escape --style=regex -- $push_ref)
                # Git counts from each ref, so its behind count is how far HEAD is ahead.
                set -l ahead_of_push (string replace -rf "^$push_ref_pattern \d+ (\d+) .*" '$1' -- $refs)
                or set ahead_of_push (command git rev-list --count "$push_ref..HEAD" -- 2>/dev/null)
                and set ahead $ahead_of_push
            end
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
