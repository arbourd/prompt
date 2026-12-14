# AGENTS.md

In `fish_prompt`, capture `$status` in the first command to preserve the status of the previous user command.

When you change a file in `functions/`, run this smoke test from the repository root.

```fish
fish --no-config -c 'set -p fish_function_path "$PWD/functions"; false; fish_prompt; echo; fish_right_prompt'
```

After `false`, expect a red path on the left and a Git branch or revision on the right.

Git state tests use a temporary directory. For cases that require Git, initialize a repository there.
For each affected state, compare the prompt text and colors with the expected output for that state.

For Fisher installation changes, follow the install and prompt steps in [CI](.github/workflows/ci.yml).
