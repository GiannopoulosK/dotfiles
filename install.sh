#!/usr/bin/env bash
# Symlink every package in home/ into $HOME with GNU Stow, and every agent
# skill in skills/ into the agents' skill folders.
#   ./install.sh                link all packages and all skills
#   ./install.sh ruff git       link only these packages
#   ./install.sh skills         link only the skills
#   ./install.sh -n [...]       dry run (show what would happen)
# Linking the claude package also registers its hooks in ~/.claude/settings.json.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

# Where agents look for skills. Add another agent's folder here.
skill_targets=("$HOME/.claude/skills")

dry_run=false
flags=(--restow --verbose=1 --dir=home --target="$HOME" --no-folding)
if [[ "${1:-}" == "-n" ]]; then
    dry_run=true
    flags+=(--simulate)
    shift
fi

link_skills=false
packages=()
if (($#)); then
    for arg in "$@"; do
        if [[ "$arg" == skills ]]; then link_skills=true; else packages+=("$arg"); fi
    done
else
    link_skills=true
    mapfile -t packages < <(find home -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
fi

if ((${#packages[@]})); then
    if ! command -v stow >/dev/null; then
        echo "GNU Stow not found. Install it: sudo dnf install stow" >&2
        exit 1
    fi
    # Stow refuses to overwrite real files; it reports a conflict instead.
    # Move the existing file into the package (or delete it), then rerun.
    stow "${flags[@]}" "${packages[@]}"
    if $dry_run; then
        echo "Would link: ${packages[*]}"
    else
        echo "Linked: ${packages[*]}"
    fi
fi

# Claude Code hooks. ~/.claude/settings.json stays out of this repo (it holds
# machine-specific settings), so instead of linking it, add each hook entry
# to it. Entries already there are left alone; nothing else in it changes.
register_claude_hook() {
    local event=$1 matcher=$2 command=$3
    local settings="$HOME/.claude/settings.json"
    if [[ -f "$settings" ]] && jq -e --arg e "$event" --arg c "$command" \
        '.hooks[$e][]?.hooks[]? | select(.command == $c)' "$settings" >/dev/null; then
        echo "already registered hook: $event $matcher"
        return
    fi
    if $dry_run; then
        echo "would register hook: $event $matcher -> $command"
        return
    fi
    mkdir -p "${settings%/*}"
    [[ -s "$settings" ]] || echo '{}' >"$settings"
    local tmp
    tmp=$(mktemp)
    jq --arg e "$event" --arg m "$matcher" --arg c "$command" \
        '.hooks[$e] += [{matcher: $m, hooks: [{type: "command", command: $c, timeout: 10}]}]' \
        "$settings" >"$tmp"
    cat "$tmp" >"$settings"  # write in place: keeps the file's permissions
    rm -f "$tmp"
    echo "registered hook: $event $matcher"
}

if [[ " ${packages[*]} " == *" claude "* ]]; then
    if command -v jq >/dev/null; then
        # Sets the "Last Modified:" line of .repo_state/*.txt after Claude edits them.
        # shellcheck disable=SC2016  # $HOME must reach settings.json unexpanded
        register_claude_hook PostToolUse 'Edit|Write|MultiEdit' \
            '"$HOME/.claude/hooks/repo-state-stamp.sh" 2>/dev/null || true'
    else
        echo "jq not found, so Claude hooks were not registered. Install it: sudo dnf install jq" >&2
    fi
fi

# One symlink per skill (not the whole folder), so skills that live only on
# this machine or come from plugins can sit next to these ones.
if $link_skills; then
    for target in "${skill_targets[@]}"; do
        $dry_run || mkdir -p "$target"
        for skill in "$PWD"/skills/*/; do
            skill=${skill%/}
            dest="$target/${skill##*/}"
            if [[ -L "$dest" && "$(readlink "$dest")" == "$skill" ]]; then
                echo "already linked $dest"
                continue
            elif [[ -e "$dest" && ! -L "$dest" ]]; then
                echo "CONFLICT: $dest exists and is not a symlink; move it into skills/ or delete it" >&2
                continue
            fi
            if $dry_run; then
                echo "would link $dest -> $skill"
            else
                ln -sfn "$skill" "$dest"
                echo "linked $dest -> $skill"
            fi
        done
    done
fi
