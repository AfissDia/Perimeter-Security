#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMPOSE="$ROOT/config/docker/compose.yaml"

if ! command -v docker >/dev/null 2>&1 || ! docker compose version >/dev/null 2>&1; then
  echo "Docker Compose est indisponible sur cet hôte." >&2
  exit 2
fi

printf 'Conteneurs du laboratoire :\n'
docker compose -f "$COMPOSE" ps

printf '\nInterface réseau :\n'
if command -v ip >/dev/null 2>&1; then ip -br addr; else echo 'Commande ip indisponible'; fi

printf '\nAgent Wazuh (si installé) :\n'
if systemctl list-unit-files wazuh-agent.service --no-legend 2>/dev/null | grep -q wazuh-agent; then
  systemctl is-active wazuh-agent || echo 'Agent Wazuh non actif'
else
  echo 'Agent Wazuh non installé sur cet hôte'
fi

printf '\nEspace libre :\n'
df -h /
