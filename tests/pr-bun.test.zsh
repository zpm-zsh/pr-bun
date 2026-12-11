#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors
load_plugin helpers

local root="$(mktemp -d)"
trap 'command rm -rf "$root"' EXIT
mkdir -p "$root/bin" "$root/proj/sub" "$root/other"
print -r -- $'#!/bin/sh\necho 1.2.3' >| "$root/bin/bun"
chmod +x "$root/bin/bun"
: >| "$root/proj/bun.lock"

path=( "$root/bin" $path )
hash -r
cd "$root/proj/sub"
load_plugin pr-bun

run_hooks
assert_match '1\.2\.3' "$(plain "$pr_bun")" 'version shown below a directory with bun.lock'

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

harness_finish
