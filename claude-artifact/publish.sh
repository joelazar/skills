#!/usr/bin/env bash
# Publish a local HTML/Markdown file as a claude.ai artifact through Claude Code.
# Claude Code turns the Artifact tool off in `claude -p`; the undocumented
# CLAUDE_CODE_ARTIFACT=1 turns it back on as the built-in `claude-artifacts`
# MCP server (verified on Claude Code 2.1.337).
set -uo pipefail

MODEL="${CLAUDE_ARTIFACT_MODEL:-sonnet}"
URL_RE='https://claude\.ai/(code/)?artifact/[A-Za-z0-9_-]+'

usage() {
    cat >&2 <<'EOF'
Usage: publish.sh <file.html|file.md> [--title <title>] [--update <artifact-url>]

Prints the artifact URL. --update republishes to an existing URL instead of
creating a new artifact.
EOF
    exit 2
}

die() {
    echo "ERROR: $*" >&2
    exit 1
}

parse_args() {
    FILE="" TITLE="" UPDATE_URL=""
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --title) [[ $# -ge 2 ]] || usage; TITLE="$2"; shift 2 ;;
            --update) [[ $# -ge 2 ]] || usage; UPDATE_URL="$2"; shift 2 ;;
            -h|--help) usage ;;
            -*) die "unknown flag: $1" ;;
            *) [[ -z "$FILE" ]] || usage; FILE="$1"; shift ;;
        esac
    done
    [[ -n "$FILE" ]] || usage
    [[ -f "$FILE" ]] || die "no such file: $FILE"
    FILE="$(cd "$(dirname "$FILE")" && pwd)/$(basename "$FILE")"
}

build_prompt() {
    local target="as a new private artifact"
    [[ -n "$UPDATE_URL" ]] && target="as a new version of the existing artifact $UPDATE_URL"
    local title_clause="Choose a short descriptive title."
    [[ -n "$TITLE" ]] && title_clause="Title it exactly: $TITLE"
    printf 'Publish the file %s %s, byte for byte as-is. %s Reply with only the artifact URL.' \
        "$FILE" "$target" "$title_clause"
}

publish() {
    command -v claude >/dev/null || die "claude not on PATH"
    local out
    # Run from the file's directory so Read needs no extra approval.
    out="$(cd "$(dirname "$FILE")" && \
        CLAUDE_CODE_ARTIFACT=1 CLAUDE_CODE_ARTIFACT_AUTO_OPEN=0 \
        claude -p --model "$MODEL" --no-session-persistence \
            --allowedTools "mcp__claude-artifacts__*,Read" -- "$(build_prompt)" 2>&1)"
    local url
    url="$(grep -oE "$URL_RE" <<<"$out" | tail -1)"
    if [[ -z "$url" ]]; then
        grep -v '^Warning' <<<"$out" >&2
        die "no artifact URL in Claude Code's reply"
    fi
    echo "$url"
}

parse_args "$@"
publish
