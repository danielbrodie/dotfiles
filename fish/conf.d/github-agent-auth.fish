# Export GitHub CLI auth to agent processes launched from an interactive shell.
# Codex tool subprocesses cannot reliably read gh's macOS Keychain item, but
# gh uses GH_TOKEN directly when it is inherited from the launch environment.
if status is-interactive; and test -x /opt/homebrew/bin/gh; and not set -q GH_TOKEN
    set -l github_agent_token (/opt/homebrew/bin/gh auth token 2>/dev/null)
    if test -n "$github_agent_token"
        set -gx GH_TOKEN "$github_agent_token"
    end
end
