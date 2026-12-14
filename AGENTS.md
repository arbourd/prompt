# AGENTS.md

Capture `$status` in the first command of `fish_prompt` to preserve the exit status of the previous command.

If prompt output changes, add or update a case in `tests/prompt.fish` for each affected state.

## Validation

If a file in `functions/` or `tests/` changes, run `fishtape tests/*.fish` from the repository root.

If a file in `functions/` changes, run this smoke test from the repository root.

```fish
fish --no-config -c 'set -p fish_function_path "$PWD/functions"; false; fish_prompt; echo; fish_right_prompt' | cat -v
```

Make sure that the left prompt starts with `^[[31m` (red).
Make sure that the right prompt shows a Git branch or revision.

If Fisher installation changes, follow the installation and smoke test steps in [CI](.github/workflows/ci.yml).

## Performance

If a change adds or removes a Git call, benchmark each affected prompt state.

1. Extract the base commit into a temporary directory.
2. Set `$base` to that directory.
3. Set `$repo` to the repository root.
4. Run this command from a Git repository in each affected state.

   ```sh
   hyperfine -N -w 10 -r 200 \
     -n base "fish --no-config -c 'set -p fish_function_path $base/functions; fish_right_prompt'" \
     -n new "fish --no-config -c 'set -p fish_function_path $repo/functions; fish_right_prompt'"
   ```

5. Report the mean and spread before and after the change for each affected state.
