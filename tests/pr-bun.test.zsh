#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors

local root="$(mktemp -d)"
trap 'command rm -rf "$root"' EXIT
export CALLS="$root/calls" TOOLCHAIN="$root/toolchain"
mkdir -p "$root/bin" "$root/proj/sub" "$root/other"
print -r -- $'#!/bin/sh\necho x >> "$CALLS"\necho 1.2.3' >| "$root/bin/bun"
chmod +x "$root/bin/bun"
: >| "$root/proj/bun.lock"

path=( "$root/bin" $path )
hash -r
cd "$root/proj/sub"
load_plugin pr-bun

run_hooks
assert_match '1\.2\.3' "$(plain "$pr_bun")" 'version shown below a directory with bun.lock'

# A subdirectory of the same project does not run the version command again.
local calls_before=$(wc -l < "$root/calls")
cd "$root/proj"
run_hooks
assert_eq "$calls_before" "$(wc -l < "$root/calls")" 'cd inside a project does not call bun again'

cd "$root/other"
run_hooks
assert_eq '' "$pr_bun" 'hidden outside a bun project'

: >| "$root/other/bunfig.toml"
run_hooks
assert_match '1\.2\.3' "$(plain "$pr_bun")" 'bunfig.toml marks a project'
command rm -f "$root/other/bunfig.toml"
: >| "$root/other/bun.lockb"
run_hooks
assert_match '1\.2\.3' "$(plain "$pr_bun")" 'bun.lockb marks a project'

PR_BUN_SYMBOL='%'
run_hooks
assert_eq 0 "$(plain "$pr_bun" | grep -c '%{')" 'a literal % does not open a prompt escape'
PR_BUN_SYMBOL=X
run_hooks
assert_match 'X' "$(plain "$pr_bun")" 'PR_BUN_SYMBOL set after load takes effect'

print -r -- $'#!/bin/sh\necho boom >&2' >| "$root/bin/bun"
_pr_bun_key=''
cd "$root/proj"
run_hooks
assert_eq '' "$pr_bun" 'hidden when bun prints no version'
assert_eq '' "$(_pr_bun 2>&1)" 'stderr of bun is not shown'

harness_finish
