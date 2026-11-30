_c_run() {
    # $1 = profile (work|personal), rest = passthrough to claude
    local profile=$1; shift
    local cfg
    case $profile in
        work)     cfg=~/.claude-work     ;;
        personal) cfg=~/.claude-personal ;;
    esac
    CLAUDE_CONFIG_DIR=$cfg \claude "$@"
}

# Default Profile (same as Work)
c()     {
    : "Spawn claude with the default profile (work)."
    _c_run work     "$@";
}
alias cc='c --continue'
alias 'c!'='c --dangerously-skip-permissions'
alias 'cc!'='cc --dangerously-skip-permissions'

# Personal Profile
cpers() {
    : "Spawn with the personal (aeriondyseti) profile."
    _c_run personal "$@";
}
alias ccpers='cpers --continue'
alias 'cpers!'='cpers --dangerously-skip-permissions'
alias 'ccpers!'='ccpers --dangerously-skip-permissions'

# Work Profile
cwork() {
    : "Spawn with the work (favor) profile."
    _c_run work "$@"
}
alias ccwork='cwork --continue'
alias 'cwork!'='cwork --dangerously-skip-permissions'
alias 'ccwork!'='ccwork --dangerously-skip-permissions'

# Special-cased wrappers — these don't fit the dispatcher cleanly.
chelp() {
    : "Spawn claude with the helper system prompt (work profile)."
    CLAUDE_CONFIG_DIR=~/.claude-work \claude --system-prompt-file <(helper-prompt) "$@"
}
alias cchelp='chelp --continue'
alias 'chelp!'='chelp --dangerously-skip-permissions'
alias 'cchelp!'='cchelp --dangerously-skip-permissions'

ask-claude() {
    : "Ask claude a single question without entering the TUI (read-only tools, work profile)."
    if [ -z "$*" ]; then
        echo "Usage: ask-claude '<question>'" >&2
        return 1
    fi
    CLAUDE_CONFIG_DIR=~/.claude-work \claude -p "$*" \
        --allowedTools "Read,Grep,Glob" \
        --disallowedTools "Write,Edit,Bash"
}
alias ask='ask-claude'

alias cagents='CLAUDE_CONFIG_DIR=~/.claude-work \claude agents'

# creset (stop everything, all profiles) lives in functions.zsh — shared with the personal profile.
