#!/usr/bin/env zsh

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

: ${PR_BUN_SYMBOL:=''}

if (( $+functions[zpm] )); then
  zpm load zpm-zsh/colors
  zpm load zpm-zsh/helpers
fi

typeset -g pr_bun=''
typeset -g _pr_bun_key=''
typeset -g _pr_bun_version=''

function _pr_bun() {
  pr_bun=''

  (( $+commands[bun] )) || return 0
  is-recursive-exist bun.lock bun.lockb bunfig.toml || return 0

  # The version is looked up again only when the directory or the bun binary changes.
  local key="$PWD|${commands[bun]}"
  if [[ $key != "$_pr_bun_key" ]]; then
    _pr_bun_version=$(command bun --version)
    _pr_bun_key=$key
  fi

  pr_bun=" %{${c[yellow]}${c[bold]}%}${PR_BUN_SYMBOL//\%/%%}%{${c[reset]}%} %{${c[yellow]}${c[bold]}%}$_pr_bun_version%{${c[reset]}%}"
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _pr_bun
add-zsh-hook precmd _pr_bun
_pr_bun
