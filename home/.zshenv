## Cursor and Claude Code agent (non-interactive) environment bootstrap
#
# Cursor and Claude Code run many Agent shell commands in a non-interactive
# zsh context (so `.zshrc` is not reliably sourced). `.zshenv` *is* sourced
# for `zsh -c`, so we use it to make direnv-based env vars available to Agent
# commands.
#
# Keep this block lightweight: `.zshenv` runs for *every* zsh invocation.
if [[ -n "${CURSOR_AGENT-}" || -n "${CLAUDECODE-}" ]]; then
  eval "$(direnv export zsh 2>/dev/null)"
  # direnv's own zsh hook returns early in non-interactive shells, so a `cd`
  # inside an Agent command would not load the new directory's `.envrc`. zsh
  # still runs `chpwd_functions` on `cd` there, so reload on every `cd`.
  _agent_direnv_chpwd() { eval "$(direnv export zsh 2>/dev/null)" }
  chpwd_functions+=(_agent_direnv_chpwd)
fi

# Claude Code Desktop sets CLAUDE_CODE_ENTRYPOINT=claude-desktop (vs. e.g.
# "cli" for terminal sessions). Unset GITHUB_TOKEN there only, since Desktop
# sessions shouldn't inherit it.
if [[ "${CLAUDE_CODE_ENTRYPOINT-}" == "claude-desktop" ]]; then
  unset GITHUB_TOKEN
fi

## Static environment variables
#
# These live here rather than in `.zshrc` because non-interactive shells
# (`zsh -c ...`, e.g. agent/tool invocations) never source `.zshrc`, and
# several shell functions and commands depend on them.
#
# Keep these cheap: `.zshenv` runs for *every* zsh invocation. Anything that
# forks a subprocess (e.g. `PYTHON_PATH`) stays in `.zshrc`.
export GIT_PROJECTS_WORKDIR="$HOME/git"
export DOTFILES="$GIT_PROJECTS_WORKDIR/dotfiles"
export PY_SCRIPTS="$DOTFILES/scripts/python"
export EDITOR="cursor"
export GITHUB_USERNAME="DevonFulcher"
export CURRENT_ORG="dbt_labs"

# Per-machine flags such as IS_PERSONAL (untracked; see README). Only this file
# is sourced here, not the rest of ./secrets, so tokens stay out of
# non-interactive shells.
[[ -r "$DOTFILES/secrets/machine.sh" ]] && source "$DOTFILES/secrets/machine.sh"
