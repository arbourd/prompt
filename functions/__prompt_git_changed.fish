function __prompt_git_changed
    ! command git diff-index --quiet HEAD 2>/dev/null \
        || count (command git ls-files --others --exclude-standard) >/dev/null
end
