set -e GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_COMMON_DIR GIT_NAMESPACE
set -gx TERM xterm-256color
set -gx GIT_CONFIG_NOSYSTEM 1
set -gx GIT_CONFIG_GLOBAL /dev/null
set -gx GIT_AUTHOR_NAME test
set -gx GIT_AUTHOR_EMAIL test@example.com
set -gx GIT_COMMITTER_NAME test
set -gx GIT_COMMITTER_EMAIL test@example.com

function _git
    command git $argv >/dev/null 2>&1
end

function _repo
    set -l dir (command mktemp -d "$TMPDIR/repo.XXXXXX")
    _git -C $dir init -b main
    contains -- --empty $argv; or _git -C $dir commit --allow-empty -m init
    echo $dir
end

function _remote
    set -l dir (command mktemp -d "$TMPDIR/remote.XXXXXX")
    _git -C $dir init --bare -b main
    echo $dir
end

function _left -a pwd_color glyph_color glyph
    printf '%s%s %s%s ' (set_color $pwd_color) (prompt_pwd) (set_color $glyph_color) $glyph
end

set -l plain (command mktemp -d "$TMPDIR/plain.XXXXXX")

@test "left: blue path after success" (
    cd $plain; true; fish_prompt
) = (_left blue normal '$')

@test "left: red path after failure" (
    cd $plain; false; fish_prompt
) = (_left red normal '$')

set -l percent $plain/100%done
mkdir $percent
@test "left: path with % prints as is" (
    cd $percent; fish_prompt
) = (_left blue normal '$')

set -l repo (_repo)
touch $repo/file
_git -C $repo add file
@test "left: green glyph with staged changes" (
    cd $repo; fish_prompt
) = (_left blue green '$')

_git -C $repo stash
@test "left: yellow glyph with a stash" (
    cd $repo; fish_prompt
) = (_left blue yellow '$')

touch $repo/staged
_git -C $repo add staged
@test "left: green glyph wins over a stash" (
    cd $repo; fish_prompt
) = (_left blue green '$')

set -l repo (_repo --empty)
touch $repo/file
_git -C $repo add file
@test "left: green glyph with staged changes and no commits" (
    cd $repo; fish_prompt
) = (_left blue green '$')

@test "right: nothing outside a repo" -z (
    cd $plain; fish_right_prompt
)

set -l repo (_repo)
@test "right: clean repo" (
    cd $repo; fish_right_prompt
) = (set_color cyan)main

@test "right: repo with no commits" (
    cd (_repo --empty); fish_right_prompt
) = (set_color cyan)main

touch $repo/new
@test "right: untracked file" (
    cd $repo; fish_right_prompt
) = (set_color yellow)"1 changed "(set_color red)main

_git -C $repo add new
_git -C $repo commit -m new
echo change >$repo/new
touch $repo/other
_git -C $repo add other
@test "right: modified and staged files" (
    cd $repo; fish_right_prompt
) = (set_color yellow)"2 changed "(set_color red)main

set -l repo (_repo)
_git -C $repo switch -c feat/50%
@test "right: branch name with %" (
    cd $repo; fish_right_prompt
) = (set_color cyan)feat/50%

_git -C $repo switch --detach
@test "right: detached HEAD shows short hash" (
    cd $repo; fish_right_prompt
) = (set_color cyan)(command git -C $repo rev-parse --short HEAD)

_git -C $repo tag v1
@test "right: detached HEAD on a tag shows tag" (
    cd $repo; fish_right_prompt
) = (set_color cyan)v1

set -l remote (_remote)
set -l repo (_repo)
_git -C $repo remote add origin $remote
_git -C $repo push -u origin main
@test "right: in sync with upstream" (
    cd $repo; fish_right_prompt
) = (set_color cyan)main

_git -C $repo commit --allow-empty -m ahead
@test "right: ahead of upstream" (
    cd $repo; fish_right_prompt
) = (set_color cyan)"main ↑"

set -l other (command mktemp -d "$TMPDIR/clone.XXXXXX")
_git clone $remote $other
_git -C $other commit --allow-empty -m other
_git -C $other push
_git -C $repo fetch
@test "right: ahead of and behind upstream" (
    cd $repo; fish_right_prompt
) = (set_color cyan)"main ⥄"

_git -C $repo reset --hard origin/main~1
@test "right: behind upstream" (
    cd $repo; fish_right_prompt
) = (set_color cyan)"main ↓"

set -l upstream (_remote)
set -l fork (_remote)
set -l repo (_repo)
_git -C $repo remote add upstream $upstream
_git -C $repo remote add origin $fork
_git -C $repo push -u upstream main
_git -C $repo push origin main
_git -C $repo config remote.pushDefault origin
_git -C $repo commit --allow-empty -m fork

@test "right: fork, not pushed" (
    cd $repo; fish_right_prompt
) = (set_color cyan)"main ↑"

_git -C $repo push
@test "right: fork, pushed" (
    cd $repo; fish_right_prompt
) = (set_color cyan)main

set -l other (command mktemp -d "$TMPDIR/clone.XXXXXX")
_git clone $upstream $other
_git -C $other commit --allow-empty -m upstream
_git -C $other push
_git -C $repo fetch upstream
@test "right: fork, behind upstream and even with push remote" (
    cd $repo; fish_right_prompt
) = (set_color cyan)"main ↓"

_git -C $repo switch -c feature --track upstream/main
_git -C $repo commit --allow-empty -m feature
# Put the feature commit on fork main so using the wrong branch would hide ↑.
_git -C $repo push -f origin feature:main
@test "right: fork, branch never pushed" (
    cd $repo; fish_right_prompt
) = (set_color cyan)"feature ↑"

set -l remote (_remote)
set -l repo (_repo)
_git -C $repo remote add origin $remote
_git -C $repo push -u origin main:release
_git -C $repo config push.default upstream
_git -C $repo commit --allow-empty -m ahead
# Publish to the same-name branch so only counting against the tracked release branch shows ↑.
_git -C $repo push origin main:main
@test "right: push.default upstream uses the tracked branch" (
    cd $repo; fish_right_prompt
) = (set_color cyan)"main ↑"

_git -C $repo commit --allow-empty -m review
_git -C $repo config remote.origin.push refs/heads/main:refs/heads/review
@test "right: push refspec, destination not yet pushed" (
    cd $repo; fish_right_prompt
) = (set_color cyan)"main ↑"

_git -C $repo push
@test "right: push refspec, destination pushed" (
    cd $repo; fish_right_prompt
) = (set_color cyan)main
