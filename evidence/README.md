# Captures des tests

Les images ont été sélectionnées parmi les captures réalisées pendant le laboratoire. Elles illustrent des tests précis et ne constituent pas une exportation exhaustive des journaux.

| Fichier | Ce que montre la capture |
| --- | --- |
| `suricata-ids-icmp.png` | Alertes ICMP enregistrées en mode IDS (SID 1000001). |
| `suricata-ips-drop.png` | Événements ICMP marqués DROP dans Suricata. |
| `juice-shop-application.png` | Interface de l'application OWASP Juice Shop. |
| `waf-tests-http-200-403.png` | Tests curl, réponse HTTP 200 et blocage HTTP 403. |
| `waf-blocage-http-403.png` | Page HTTP 403 affichée dans le navigateur. |
| `netbird-acces-http-8080.png` | Accès HTTP 200 via l'adresse du peer NetBird. |
| `netbird-refus-ssh-22.png` | Test de connexion SSH TCP 22 non autorisée via NetBird. |
| `wazuh-agent-actif.png` | Agent Ubuntu p5-client-01 enregistré et actif dans Wazuh. |
| `wazuh-threat-hunting-100501.png` | Deux alertes Wazuh 100501 de niveau 10 associées à p5-client-01. |

Les contrôles de révocation NetBird et les règles ModSecurity 942100/949110 ont été vérifiés durant les manipulations, mais leurs journaux bruts ne figurent pas dans les captures conservées ici. Le scénario de blocage en mode IPS a également été vérifié par un échec du ping, non représenté séparément dans ce dossier.

Avant publication, vérifier les éventuelles informations personnelles ou internes visibles dans les captures.
