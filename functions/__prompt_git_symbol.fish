function __prompt_git_symbol
    command git rev-list --count --left-right @{upstream}...@ 2>/dev/null | read behind ahead

    switch "$behind $ahead"
        case " " "0 0"
        case "0 *"
            printf " ↑"
        case "* 0"
            printf " ↓"
        case "*"
            printf " ⥄"
    end
end
