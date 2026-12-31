#!/usr/bin/env bash
set -euo pipefail

# Change this to your Obsidian vault path
VAULT="$HOME/Git/library"

# Read clipboard
TEXT=$(xclip -selection clipboard -o)

# Ignore empty clipboard
[ -n "$TEXT" ] || exit 1

# Generate unique note name
NAME="Clipboard $(date '+%Y-%m-%d %H-%M-%S')"
FILE="$VAULT/$NAME.md"

# Create note
mkdir -p "$VAULT"
printf '%s\n' "$TEXT" > "$FILE"

# Open the new note
xdg-open "obsidian://open?vault=$(basename "$VAULT")&file=$(basename "$NAME" | sed 's/ /%20/g')" >/dev/null 2>&1 &

# Focus Obsidian window
xdotool search --class obsidian windowactivate --sync windowraise
