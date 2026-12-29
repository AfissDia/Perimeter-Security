#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${WAF_URL:-http://127.0.0.1:8080/}"
if [[ ! "$BASE_URL" =~ ^http://(127\.0\.0\.1|localhost)(:[0-9]+)?(/.*)?$ ]]; then
  echo 'Par sécurité, ce test est limité au WAF local (127.0.0.1 ou localhost).' >&2
  exit 2
fi

printf 'Test WAF : %s\n' "$BASE_URL"
normal="$(curl --silent --show-error --output /dev/null --max-time 8 --write-out '%{http_code}' "$BASE_URL")"
printf 'Requête normale : HTTP %s\n' "$normal"
sqli="$(curl --silent --show-error --output /dev/null --max-time 8 --write-out '%{http_code}' --get --data-urlencode "id=1' OR '1'='1" "$BASE_URL")"
printf 'Injection SQL de test : HTTP %s\n' "$sqli"
if [[ "$normal" != '200' || "$sqli" != '403' ]]; then
  printf 'Résultat inattendu. Examiner les journaux du WAF.\n' >&2
  exit 1
fi
printf 'Résultat attendu : HTTP 200 puis HTTP 403.\n'
