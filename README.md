# Plugin for ZSH who display Bun info

Plugin creates a global variable `pr_bun` with the Bun version, shown inside a project that has `bun.lock`, `bun.lockb` or `bunfig.toml` in the current or a parent directory. The version (`bun --version`) is cached per project root and bun binary; the segment is hidden when bun prints no version.

### Example

```sh
PROMPT='$pr_bun ...REST OF PROMPT'
```

## Settings

Set these before the prompt is drawn; they are read on every prompt.

| Variable | Default | Description |
|---|---|---|
| `PR_BUN_SYMBOL` | `` (nf-dev-bun, U+E76F) | Symbol before the Bun version |

## Installation

This plugin depends on [colors](https://github.com/zpm-zsh/colors).

### If you use my [ZPM](https://github.com/zpm-zsh/zpm)

* Add `zpm load zpm-zsh/pr-bun` into your `.zshrc`
