# Ideas

## Consolidate the shared Claude shell helpers

Claude helpers are split across three places today:

- `dot_config/zsh/claude.zsh`: work profile only (`c`, `cpers`, `cwork`, `chelp`, `cagents`, `ask-claude`).
- `dot_config/zsh/functions.zsh.tmpl`, personal-only block: older `c`, `cc`, `chelp`, `ask-claude`, still with the `/color` suffix that was dropped on work.
- `dot_config/zsh/functions.zsh.tmpl`, shared section: `creset` and `_claude_pids`.

Idea: make `claude.zsh` a template that every non-server profile gets, with the profile
list (work: `~/.claude-work` + `~/.claude-personal`; personal: `~/.claude`) as the only
branch. Move `creset` and `ask-claude` into it, and delete the personal-only block.

## Clean up the chezmoi files

- `CLAUDE.md` still describes the pre-chezmoi `setup.sh` layout; rewrite it for the repo as it is.
- `aliases.zsh.tmpl` has a stale comment saying `c`/`cc` live in `functions.zsh`.
- Decide what belongs in `local.zsh` (unmanaged: AWS, Redis, Kubecfg, `fvx`) versus the
  work branch of the templates, and write the rule down.
- `local.zsh` has two "AWS" headers and an indented `fvx` block.
- The Testcontainers socket override is set in both `dot_zshenv` and `env.zsh.tmpl`; keep one.
- Installers keep appending to `.zshrc` / `.zprofile` (Antigravity, LM Studio, ghost-complete);
  check `chezmoi status` now and then so live edits do not pile up again.
- Uncommitted `dot_config/oh-my-posh/config.toml` change and an untracked `.serena/` folder
  (ignore or commit).

## Install the Antigravity CLI (agy) on Windows

`run_once_before_install-packages.sh.tmpl` installs `agy` on macOS (Homebrew) and Ubuntu (the vendor
installer), but new Windows machines get none. Add it to `run_once_before_install-winpackages.ps1.tmpl`
(winget or the vendor installer).
