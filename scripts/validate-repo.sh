#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

for script in "$ROOT"/scripts/*.sh; do bash -n "$script"; done
printf 'Scripts Bash : syntaxe OK\n'

python3 "$ROOT/scripts/validate-repo.py"

if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  docker compose -f "$ROOT/config/docker/compose.yaml" config -q
  printf 'Docker Compose : analyse OK\n'
else
  printf 'Docker Compose non disponible : analyse Docker non effectuée\n'
fi
