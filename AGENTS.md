# AGENTS.md

Personal dotfiles (bash, macOS primary, some Linux/i3 leftovers). Installed by symlinking, not copying.

## Install / wiring

- `make` (= `bin usr dotfiles etc`) uses `sudo`; `etc`/`usr` targets are
  Linux-oriented (dmidecode, X11). On macOS prefer `make dotfiles`.
- `make dotfiles` symlinks every root `.*` file into `$HOME`, and each root
  `functions_<name>` to `~/.functions_<name>` (note the added leading dot).
- A new `functions_<name>` file is NOT loaded automatically: add `source
  ${HOME}/.functions_<name>` to the list near the end of `.functions`.
- Load order: `.bash_profile` -> `.bashrc` ->
  `~/.{bash_prompt,aliases,functions,path,dockerfunc,extra,exports}`. `.extra`
  is private/untracked.
- Anything under `config/` must be linked explicitly in the `dotfiles` target of
  `Makefile` (e.g. `config/opencode/opencode.json` ->
  `~/.config/opencode/opencode.json`, `config/claude/settings.json` ->
  `~/.claude/settings.json`).
- The OpenWork desktop app (OpenCode GUI) reads
  `~/.config/opencode/opencode.json`, i.e. `config/opencode/opencode.json`
  here, so its providers and MCP servers need no separate setup. Changes
  made in OpenWork's settings write through the symlink into this repo;
  review them with `git diff`, and keep workspace-only settings in a
  workspace `opencode.json`.
- Agent skills are not kept here; they live in repository `skills`
  (`~/git/skills`) and are installed with `task link` there.
- Bash completions go in `config/bash_completion.d/`.
- `gitignore` (no dot) is hard-linked to `~/.gitignore` as the global gitignore;
  `.gitignore` is this repo's own.

## Checks

- `make test` runs shellcheck over every shell-type file via Docker
  (`jess/shellcheck`). Requires Docker running.
- Quick local alternative: `shellcheck <file>`.
- Follow existing style: tabs for indentation, `# shellcheck source=/dev/null`
  before dynamic `source`, header comment with Usage/Dependencies on functions
  (see `functions_jira`).

## Commits

- Short imperative-past messages, e.g. `Added agent skill sql-export`, `Updated
  .gitignore`.

