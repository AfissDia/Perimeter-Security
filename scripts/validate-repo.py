#!/usr/bin/env python3
"""Contrôles statiques du dépôt, sans connexion ni exécution des services."""
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
errors = []
required = [
    'README.md', 'rapport.md', 'docs/reproduction.md',
    'config/docker/compose.yaml', 'config/wazuh/local_rules-snippet.xml',
    'evidence/wazuh-threat-hunting-100501.png',
]
for name in required:
    if not (ROOT / name).is_file() or (ROOT / name).stat().st_size == 0:
        errors.append(f'Fichier absent ou vide : {name}')

for name in ['config/wazuh/local_rules-snippet.xml', 'config/wazuh/agent-localfile-example.xml']:
    try:
        ET.parse(ROOT / name)
    except (ET.ParseError, OSError) as exc:
        errors.append(f'XML invalide : {name} ({exc})')

# Vérifie les chemins Markdown relatifs. Les URL externes ne sont pas testées.
pattern = re.compile(r'(?<!!)\[[^\]]+\]\(([^)]+)\)')
for md in ROOT.rglob('*.md'):
    content = md.read_text(encoding='utf-8')
    for link in pattern.findall(content):
        link = link.split('#', 1)[0].split('?', 1)[0].strip()
        if not link or link.startswith(('https://', 'http://', 'mailto:', '#')):
            continue
        target = (md.parent / link).resolve()
        if not target.is_relative_to(ROOT.resolve()) or not target.exists():
            errors.append(f'Lien absent : {md.relative_to(ROOT)} -> {link}')

try:
    import yaml
    doc = yaml.safe_load((ROOT / 'config/docker/compose.yaml').read_text(encoding='utf-8'))
    if not isinstance(doc, dict) or set(doc.get('services', {})) != {'waf', 'juice-shop'}:
        errors.append('Services Compose attendus non retrouvés.')
except ImportError:
    print('PyYAML non installé : analyse YAML ignorée')
except Exception as exc:
    errors.append(f'YAML invalide : {exc}')

for err in errors:
    print('ERREUR :', err, file=sys.stderr)
if errors:
    sys.exit(1)
print('Structure, liens Markdown et XML : OK')
print('Ces contrôles ne prouvent pas le fonctionnement des VM.')
