#!/usr/bin/env python3
"""Lit un export du journal Docker JSON sans modifier les données."""
import argparse
import json
from pathlib import Path

parser = argparse.ArgumentParser(description='Lister les audits CRS 942100 dans un journal Docker json-file')
parser.add_argument('journal', type=Path, help='Chemin vers une copie locale du journal JSON Docker')
parser.add_argument('--limit', type=int, default=10, help='Nombre maximal de résultats (défaut : 10)')
args = parser.parse_args()

hits = 0
with args.journal.open(encoding='utf-8', errors='replace') as stream:
    for no, line in enumerate(stream, 1):
        try:
            envelope = json.loads(line)
            message = json.loads(envelope.get('log', ''))
            transaction = message.get('transaction', {})
            rules = [str(m.get('details', {}).get('ruleId')) for m in transaction.get('messages', [])]
            if '942100' not in rules:
                continue
            hits += 1
            print(f"ligne={no} heure={envelope.get('time','?')} HTTP={transaction.get('response', {}).get('http_code','?')} règles={','.join(rules)}")
            if hits >= args.limit:
                break
        except (json.JSONDecodeError, AttributeError, TypeError):
            continue
print(f'Evénements CRS 942100 affichés : {hits}')
