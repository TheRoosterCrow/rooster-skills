#!/usr/bin/env bash
# Symlinks the rooster skills into a Claude Code skills directory.
#   ./install.sh [--target DIR] [--uninstall]
# Default target: ~/.claude/skills. Never overwrites something that isn't our symlink.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
TARGET="$HOME/.claude/skills"; UNINSTALL=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --uninstall) UNINSTALL=1; shift ;;
    *) echo "Usage: $0 [--target DIR] [--uninstall]" >&2; exit 1 ;;
  esac
done

mkdir -p "$TARGET"
for dir in "$ROOT"/skills/*/; do
  src="${dir%/}"; name="$(basename "$src")"; link="$TARGET/$name"
  if [[ $UNINSTALL -eq 1 ]]; then
    if [[ -L "$link" && "$(readlink "$link")" == "$src" ]]; then rm "$link"; echo "removed  $name"; fi
    continue
  fi
  if [[ -e "$link" || -L "$link" ]]; then
    if [[ -L "$link" && "$(readlink "$link")" == "$src" ]]; then echo "ok       $name"; else echo "SKIPPED  $name (already exists at $link)"; fi
    continue
  fi
  ln -s "$src" "$link"; echo "linked   $name -> $link"
done
