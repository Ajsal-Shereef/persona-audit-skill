#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_BASE="${HOME}/.claude"

if [[ "${1:-}" == "--project" ]]; then
  if [[ -z "${2:-}" ]]; then
    echo "Usage: ./install.sh [--project /path/to/repo]" >&2
    exit 1
  fi
  TARGET_BASE="$(cd "$2" && pwd)/.claude"
elif [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  echo "Usage:"
  echo "  ./install.sh                        # Install globally into ~/.claude"
  echo "  ./install.sh --project /path/to/app # Install into a specific repo's .claude/"
  exit 0
fi

mkdir -p "${TARGET_BASE}/skills" "${TARGET_BASE}/commands"
rm -rf "${TARGET_BASE}/skills/persona-audit"
cp -R "${SCRIPT_DIR}/skills/persona-audit" "${TARGET_BASE}/skills/persona-audit"
cp "${SCRIPT_DIR}/commands/persona-audit.md" "${TARGET_BASE}/commands/persona-audit.md"

echo "Installed persona-audit skill to:"
echo "  - ${TARGET_BASE}/skills/persona-audit"
echo "  - ${TARGET_BASE}/commands/persona-audit.md"
echo ""
echo "Run '/persona-audit' in Claude Code to start a 3-phase persona audit."
