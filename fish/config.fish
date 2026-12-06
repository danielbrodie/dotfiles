# Fish Shell Configuration

# ---------------------------------------------------------
# Environment
# ---------------------------------------------------------
set -gx EDITOR nvim
set -gx COLORTERM truecolor
set -gx LANG en_US.UTF-8
set -gx CLAUDE_CODE_NO_FLICKER 1
# Homebrew never removes dependencies on its own; run `brew autoremove` on
# purpose. 2026-11-27: `brew uninstall gemini-cli` auto-removed node.
set -gx HOMEBREW_NO_AUTOREMOVE 1

# PATH additions
# Homebrew (macOS) -- only add if present
test -d /opt/homebrew/bin; and fish_add_path /opt/homebrew/bin
test -d /opt/homebrew/sbin; and fish_add_path /opt/homebrew/sbin
fish_add_path $HOME/.local/bin
fish_add_path $HOME/go/bin

# ---------------------------------------------------------
# Prompt: Starship
# ---------------------------------------------------------
starship init fish | source

# ---------------------------------------------------------
# SSH: fix TERM for remote machines that don't know ghostty
# ---------------------------------------------------------
if set -q SSH_CONNECTION
    set -gx TERM xterm-256color
end

# ---------------------------------------------------------
# Abbreviations (expand inline, show real command in history)
# ---------------------------------------------------------
abbr -a gs git status
abbr -a gd git diff
abbr -a gc git commit
abbr -a gp git push
abbr -a gl git log --oneline --graph --decorate
abbr -a ll ls -la
abbr -a la ls -A
abbr -a ta tmux attach -t
abbr -a tls tmux ls
abbr -a tns tmux new -s
abbr -a tkill tmux kill-session -t
abbr -a t tmux new -As main  # attach to or create the 'main' session

# git worktrees
abbr -a gwt git worktree
abbr -a gwtl git worktree list
abbr -a gwta git worktree add
abbr -a gwtr git worktree remove

# ---------------------------------------------------------
# Greeting: suppress the default welcome message
# ---------------------------------------------------------
set -g fish_greeting

# ---------------------------------------------------------
# FZF integration
# ---------------------------------------------------------
fzf --fish | source

# ---------------------------------------------------------
# Zoxide integration (use 'z' to jump to directories)
# ---------------------------------------------------------
zoxide init fish | source

# ---------------------------------------------------------
# mise: per-repo tool versions, env, and tasks (mise.toml)
# ---------------------------------------------------------
if command -q mise
    mise activate fish | source
end

# ---------------------------------------------------------
# fnox: auto-load secrets only in a local interactive shell
# ---------------------------------------------------------
if command -q fnox
    if status is-interactive; and not set -q SSH_TTY
        fnox activate fish | source
    else
        fnox activate fish --no-hook-env | source
    end
end

if status is-interactive
    # Commands to run in interactive sessions can go here
end

# OrbStack (macOS/Windows) -- only source if present
test -f ~/.orbstack/shell/init2.fish; and source ~/.orbstack/shell/init2.fish

# Floor for the open-file soft limit. launchd's default (256) starves codex, whose
# MCP stdio servers leak pipe fds (openai/codex#26984). Backstop for shells that
# arrive under a low limit, e.g. over ssh.
if test (ulimit -n) != unlimited; and test (ulimit -n) -lt 8192
    ulimit -n 8192
end

# pip may only install into a virtualenv, never into Homebrew/system Python, even
# with --break-system-packages. Scripts declare deps inline (PEP 723) and run via
# `uv run`; projects use pyproject + uv. (fleet-wide rule, 2026-09-22)
set -gx PIP_REQUIRE_VIRTUALENV 1
