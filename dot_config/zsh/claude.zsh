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

_claude_pids() {
    : "List pids of running Claude Code processes (sessions, agent views, daemon, workers)."
    ps -axo pid=,command= | awk '$2 ~ /(^|\/)claude$/ || $2 ~ /\/claude\/versions\/[0-9.]+$/ {print $1}'
}

creset() {
    : "Stop every Claude Code session, daemon and leftover worker in every profile. Conversations are kept."
    local cfg id
    local -a pids
    for cfg in ~/.claude ~/.claude-work ~/.claude-personal ~/.claude-demo; do
        [[ -d $cfg ]] || continue
        for id in $(CLAUDE_CONFIG_DIR=$cfg \claude agents --json 2>/dev/null \
                        | jq -r '.[] | select(.kind == "background") | .id' 2>/dev/null); do
            echo "${cfg:t}: stopping $id"
            CLAUDE_CONFIG_DIR=$cfg \claude stop "$id" >/dev/null 2>&1
        done
        echo "${cfg:t}: $(CLAUDE_CONFIG_DIR=$cfg \claude daemon stop --any 2>&1 | tail -1)"
    done

    # Detached workers and open sessions outlive `daemon stop`; end them directly.
    sleep 1
    pids=($(_claude_pids))
    if (( ${#pids} )); then
        echo "ending ${#pids} leftover process(es): ${pids[*]}"
        kill "${pids[@]}" 2>/dev/null
        sleep 2
    fi

    pids=($(_claude_pids))
    if (( ${#pids} )); then
        echo "still running: ${pids[*]} (kill -9 to force)" >&2
        return 1
    fi
    echo "All Claude Code processes stopped."
}
