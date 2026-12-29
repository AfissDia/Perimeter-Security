# Audit documentaire du dépôt

**Base examinée :** archive `AtlasCloud-Projet5-Depot-Revu-Sans-Soutenance.zip`, documentation et captures fournies avec ce dépôt, ainsi que le sujet `M1-05_Securite_perimetrique.pdf`.

## Modifications documentaires

1. README simplifié : suppression des badges et des expressions promotionnelles ; séparation du travail réalisé et des propositions de production.
2. Procédure de reproduction documentée pour le WAF, la collecte Wazuh et les tests locaux.
3. Ajout d'une vérification de syntaxe des scripts shell et d'une notice des preuves.
4. Nettoyage de la checklist : suppression des urgences devenues obsolètes après la soutenance du 2 novembre 2026.
5. Conservation des configurations historiques, avec mention explicite des fichiers reconstitués.
6. Relecture du README et du rapport : formulations raccourcies, références aux captures corrigées et retrait d’une affirmation erronée sur la mise à jour automatique des chemins Docker.

## Points non certifiés

- `config/docker/compose.yaml` n'a pas été comparé au fichier réel de la VM Ubuntu.
- La configuration complète pfSense et les paramètres internes de Suricata n'ont pas été exportés depuis la VM.
- Les règles NetBird présentes dans l'interface d'administration n'ont pas été exportées.
- Le suivi du journal Docker dépend de l'ID du conteneur actuel.
- Le script de test WAF et la reproduction du déploiement n'ont pas été réexécutés dans cet environnement.
- Les captures doivent être examinées une à une pour vérifier la présence éventuelle d'adresses e-mail, d'identifiants ou d'autres informations à masquer.
- Les versions d'images `latest` restent non figées ; reproduire exactement la démonstration demande de relever leurs digest SHA-256.

## Écarts connus avec le sujet

- Contrôle ZTNA NetBird externe alors que le sujet demande un laboratoire sans cloud.
- Centralisation WAF → Wazuh démontrée ; Suricata → Wazuh et NetBird → Wazuh non démontrées.
- Headscale et Authelia non déployés.
- Budget estimatif non validé par devis fournisseurs.
- Les documents préparés ne remplacent pas automatiquement le dossier d'architecture de 50 à 80 pages ni la présentation de direction de 20 diapositives demandés par le sujet.

## Vérifications avant publication publique

- Examiner les images et les présentations pour retirer toute donnée personnelle ou sensible.
- Relire les chemins absolus, les identifiants, les mots de passe et les captures de consoles.
- Comparer les fichiers de configuration au lab réel ; corriger les divergences.
- Tester toutes les commandes dans une VM de test, pas sur une machine de production.
- Vérifier les droits sur les images tierces et les logiciels cités.

## Dernière révision hors ligne

Les scripts ont été renforcés et un contrôle statique du dépôt a été ajouté (`scripts/validate-repo.py`). La source et la règle Wazuh restent documentées comme fragments de configuration, non comme exports complets des machines. Les éléments en attente sur les VM figurent dans [`a-completer.md`](a-completer.md).
