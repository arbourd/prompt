# AGENTS.md

In `fish_prompt`, capture `$status` in the first command to preserve the status of the previous user command.

If prompt output changes, add or update a case in `tests/prompt.fish` for each affected state.

## Validation

If a file in `functions/` changes, run the smoke test from the repository root.

```fish
fish --no-config -c 'set -p fish_function_path "$PWD/functions"; false; fish_prompt; echo; fish_right_prompt'
```

Make sure that the left prompt shows a red path and the right prompt shows a Git branch or revision.

If fishtape is missing, install it with `fisher install jorgebucaran/fishtape`.
Run the tests from the repository root before reporting completion.

```fish
fishtape tests/*.fish
```

If Fisher installation changes, follow the installation and smoke test steps in [CI](.github/workflows/ci.yml).
