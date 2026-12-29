# Vérifications avant publication

Cette procédure ne nécessite pas le démarrage des machines virtuelles.

## Contrôle local

Depuis la racine du dépôt :

```bash
bash scripts/validate-repo.sh
```

Les liens Markdown, la présence des fichiers importants et la syntaxe des extraits XML sont contrôlés localement. `docker compose config -q` n'est exécuté que si Docker Compose est disponible. L'absence de Docker n'est pas considérée comme une validation du déploiement.

## Vérification de confidentialité

Avant de publier, examiner manuellement :

- les images de `evidence/`, notamment les barres de navigateur, les interfaces d'administration et les identifiants visibles ;
- les documents de `presentation/` et le rapport Word conservé à la racine ;
- les noms d'utilisateurs, adresses e-mail, accès locaux et chemins personnels ;
- l'historique Git, qui peut conserver des fichiers supprimés du répertoire courant.

Le dépôt ne doit contenir ni tokens NetBird ni mots de passe Wazuh, ni clés privées, ni exports de configuration contenant des secrets. Les exemples d'adresses IP de laboratoire ne constituent pas des paramètres de production.

## Intégrité technique

Les fichiers `config/docker/compose.yaml` et `config/suricata/icmp-test.rules` ont été reconstruits à partir des manipulations. Ils restent à comparer aux originaux des machines. Les captures témoignent des résultats obtenus, mais ne permettent pas de reconstituer intégralement les configurations.

Avant une reproduction stricte : relever les digest des images Docker, comparer les fichiers d'origine, tester le déploiement, et valider à nouveau les règles WAF et Wazuh.
