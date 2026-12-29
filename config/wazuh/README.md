# Intégration Wazuh

Ces fichiers sont des exemples issus du PoC. Le fragment `local_rules-snippet.xml` correspond à la règle utilisée lors des tests (ID 100501, niveau 10). Le fichier `agent-localfile-example.xml` n'est pas un `ossec.conf` complet.

La méthode effectivement utilisée consistait à suivre le fichier `*-json.log` du conteneur `p5-waf`. Ce chemin contient l'ID Docker : après une recréation, il faut retrouver le nouveau chemin avec `docker inspect` et corriger la configuration de l'agent.

L'architecture plus pérenne serait de monter un répertoire dédié d'audit ModSecurity dans l'hôte et de faire lire ce chemin stable par l'agent. **Cette modification n'a pas été validée dans le laboratoire** et ne figure pas comme configuration prête à déployer dans ce dépôt.

La règle 100501 est un test simple qui recherche `942100` dans le champ `log` de l'enveloppe Docker. Elle ne constitue pas un parseur complet des événements ModSecurity et doit être améliorée avant un usage opérationnel.
