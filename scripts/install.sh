#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
dest="$HOME/.agents/skills"
check=0
adopt=0
names=(product-requirements architecture-design cross-platform-plan cross-verification)
usage() {
  echo "Usage: bash scripts/install.sh [--check] [--adopt-identical] [--dest PATH]"
}
while [[ $# -gt 0 ]]; do
  case "$1" in
    --check) check=1; shift ;;
    --adopt-identical) adopt=1; shift ;;
    --dest) [[ $# -ge 2 && -n "$2" ]] || { usage >&2; exit 2; }; dest="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
[[ -n "$dest" ]] || exit 2

same_link() {
  [[ -L "$1" && -d "$1" && "$(cd "$1" && pwd -P)" == "$2" ]]
}
# Preflight ALL targets first so expected conflicts never cause a partial install.
for name in "${names[@]}"; do
  from="$root/skills/$name"
  target="$dest/$name"
  [[ -f "$from/SKILL.md" && -f "$from/agents/openai.yaml" ]] || { echo "Missing skill: $from" >&2; exit 1; }
  if same_link "$target" "$from"; then
    echo "Already linked: $name"
  elif [[ ! -e "$target" && ! -L "$target" ]]; then
    echo "Ready to link: $name"
  elif [[ $adopt -eq 1 && -d "$target" && ! -L "$target" ]] && diff -qr -x .DS_Store "$from" "$target" >/dev/null; then
    echo "Ready to back up and adopt identical directory: $name"
  else
    echo "Conflict: $target (not overwritten). Review it first; use --adopt-identical only for identical directories." >&2
    exit 1
  fi
done
[[ $check -eq 0 ]] || { echo "Check passed; no changes made."; exit 0; }
mkdir -p "$dest"
backup=""
for name in "${names[@]}"; do
  from="$root/skills/$name"
  target="$dest/$name"
  same_link "$target" "$from" && continue
  if [[ -e "$target" || -L "$target" ]]; then
    [[ $adopt -eq 1 && -d "$target" && ! -L "$target" ]] && diff -qr -x .DS_Store "$from" "$target" >/dev/null || { echo "New conflict: $target" >&2; exit 1; }
    if [[ -z "$backup" ]]; then
      # Keep backups outside the skills scanning directory.
      backup_root="$(dirname "$dest")/skill-backups"
      mkdir -p "$backup_root"
      backup="$(mktemp -d "$backup_root/codex-workflow-skills.XXXXXX")"
    fi
    mv "$target" "$backup/$name"
    if ! ln -s "$from" "$target"; then
      [[ ! -e "$target" && ! -L "$target" ]] && mv "$backup/$name" "$target"
      exit 1
    fi
  else
    ln -s "$from" "$target"
  fi
  echo "Linked: $target"
done
[[ -z "$backup" ]] || echo "Preserved originals: $backup"
echo "Installed four workflow skills. No other skills or settings changed."
