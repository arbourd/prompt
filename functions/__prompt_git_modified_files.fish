function __prompt_git_modified_files
    count (command git status --porcelain --ignore-submodules 2>/dev/null)
end
