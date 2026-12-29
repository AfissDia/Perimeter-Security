#!/usr/bin/env bash
set -euo pipefail

if ! command -v docker >/dev/null 2>&1; then
  echo 'Docker est indisponible.' >&2
  exit 2
fi

log_path="$(docker inspect -f '{{.LogPath}}' p5-waf)"
if [[ -z "$log_path" ]]; then
  echo 'Aucun chemin de journal : vérifier le pilote de journalisation.' >&2
  exit 1
fi

printf 'Fichier journal Docker du WAF : %s\n' "$log_path"
ls -lh "$log_path"
printf 'Occurrences du texte 942100 : '
grep -c '942100' "$log_path" || test "$?" -eq 1
printf '\nCe chemin change si le conteneur est recréé.\n'
