# Vérifications restant à faire sur les machines

Le nettoyage documentaire, les liens, les scripts Bash et les extraits XML ont fait l'objet d'un contrôle hors ligne. Les tests de laboratoire n'ont pas été rejoués dans cette révision.

## Configurations exactes

- [ ] Comparer `config/docker/compose.yaml` à `~/projet5-waf/compose.yaml` sur Ubuntu.
- [ ] Relever les digest des images Docker réellement utilisées.
- [ ] Exporter les paramètres pfSense et la règle Suricata SID `1000001`, sans secrets.
- [ ] Documenter les paramètres de la politique NetBird `P5-Allow-WAF` sans identifiants.
- [ ] Comparer la règle Wazuh `100501` et les paramètres de collecte avec le Manager et l'agent.

## Vérifications d'exécution

- [ ] Rejouer les tests HTTP 200/403 sur le WAF déployé.
- [ ] Vérifier la détection Wazuh après recréation du conteneur WAF.
- [ ] Tester une méthode de collecte avec un chemin de journal stable.
- [ ] Rejouer les contrôles NetBird sans ouvrir de ports supplémentaires.

## Extensions non validées dans le PoC

- [ ] Centraliser les événements Suricata et ZTNA dans Wazuh.
- [ ] Évaluer un plan de contrôle ZTNA autohébergé.
- [ ] Compléter les livrables d'architecture de production si leur remise intégrale est requise.
- [ ] Valider les estimations de budget auprès de fournisseurs et documenter les hypothèses CAPEX/OPEX.

Pour le contrôle éditorial et la sécurité de publication, voir [publication.md](publication.md).
