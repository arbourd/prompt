function fish_right_prompt -d "Prints right prompt"
    if set -l branch_name (__prompt_git_branch_name)
        set -l git_symbol (__prompt_git_symbol $branch_name)
        set -l git_color
        set -l git_modified_files (__prompt_git_modified_files)
        set -l git_changed_files

        if __prompt_git_changed
            set git_color (set_color red)
        else
            set git_color (set_color cyan)
        end

        if test "$git_modified_files" -gt 0
            set git_changed_files (set_color yellow)"$git_modified_files changed "
        end

        printf '%s%s%s%s' "$git_changed_files" $git_color $branch_name "$git_symbol"
    end
end
