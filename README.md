# AtlasCloud | Sécurité périmétrique

![pfSense](https://img.shields.io/badge/pfSense-Firewall-212121)
![Suricata](https://img.shields.io/badge/Suricata-IDS%2FIPS-EF7622)
![ModSecurity](https://img.shields.io/badge/ModSecurity-WAF-red)
![OWASP](https://img.shields.io/badge/OWASP-CRS-blue)
![NetBird](https://img.shields.io/badge/NetBird-ZTNA-FF6B35)
![Wazuh](https://img.shields.io/badge/Wazuh-SIEM-1793D1)
![Wireshark](https://img.shields.io/badge/Wireshark-Network_Analysis-1679A7)

Projet de groupe réalisé à La Plateforme_ en 2026. Le laboratoire reproduit une partie du système d’information d’une entreprise SaaS fictive afin de tester le filtrage réseau, la protection des applications Web, les accès distants et la supervision des événements de sécurité.

Les tests ont été menés dans VirtualBox, sur un poste de 16 Go de mémoire. Les différentes briques n’ont pas toutes fonctionné simultanément : pfSense et Suricata ont été testés dans une première phase, puis Ubuntu et Wazuh dans une seconde.

## Architecture du laboratoire

```mermaid
flowchart LR
    U[Poste Windows] -->|NetBird, TCP 8080| WAF[Nginx + ModSecurity]
    FW[pfSense + Suricata] ---|SOC-NET| UB[Ubuntu 192.168.100.10]
    UB --> WAF
    WAF -->|Réseau Docker| JS[OWASP Juice Shop]
    UB -->|Agent Wazuh, TCP 1514| SOC[Wazuh 192.168.100.20]
    SOC --> DASH[Manager / Indexer / Dashboard]
```

Ce diagramme réunit les composants du PoC. Les scénarios pfSense et Wazuh ont été exécutés à des moments distincts en raison des ressources disponibles. Les configurations et les diagrammes détaillés sont conservés dans [`config/`](config/) et [`diagrams/`](diagrams/).

| Composant | Rôle | Adresse ou accès utilisé |
| --- | --- | --- |
| pfSense CE 2.9.0 et Suricata | Filtrage réseau, IDS et IPS | `192.168.100.1/24` |
| Ubuntu Server | Docker, WAF et agent Wazuh | `192.168.100.10/24` |
| Nginx, ModSecurity et OWASP CRS | Filtrage HTTP devant Juice Shop | `8080/TCP` |
| NetBird | Accès distant limité par groupe | Peer Ubuntu `100.76.144.250` pendant les tests |
| Wazuh 4.14.9 | Collecte et analyse des événements | `192.168.100.20/24` |

## Tests et résultats

### Suricata : détection puis blocage ICMP

Une signature locale `1000001` a d’abord généré des alertes en mode IDS. Le passage en IPS a ensuite permis d’observer le blocage des paquets ICMP entre Ubuntu et pfSense.

![Blocage ICMP visible dans Suricata](evidence/suricata-ips-drop.png)

### ModSecurity : protection de Juice Shop

Une requête normale vers l’application renvoie `HTTP 200`. Une requête de test contenant une injection SQL est refusée avec `HTTP 403`. Les journaux d’audit ont identifié la règle CRS `942100` et la règle de blocage `949110`, avec un score d’anomalie de 8 pour un seuil de 5.

![Test du WAF : requêtes HTTP 200 et HTTP 403](evidence/waf-tests-http-200-403.png)

![Réponse HTTP 403 du WAF](evidence/waf-blocage-http-403.png)

### NetBird : autorisation ciblée et révocation

La politique `P5-Allow-WAF` autorisait le groupe `P5-Employees` à accéder au port `8080` du groupe `P5-Servers`. Le port SSH `22` n’était pas accessible par ce tunnel. La désactivation de la politique supprimait également l’accès HTTP testé.

![Accès HTTP au WAF via NetBird](evidence/netbird-acces-http-8080.png)

![Test du refus SSH sur le réseau NetBird](evidence/netbird-refus-ssh-22.png)

### Wazuh : centralisation de l’alerte SQLi

L’agent `001` installé sur Ubuntu a collecté les journaux JSON du conteneur WAF. Une règle personnalisée `100501`, de niveau 10, a été déclenchée par le motif `942100`. Deux événements sont visibles dans *Threat Hunting*.

![Wazuh Threat Hunting : alerte 100501 de niveau 10](evidence/wazuh-threat-hunting-100501.png)

## Configurations et reproduction

Le [rapport technique](rapport.md) décrit les commandes, les réglages, les tests et les incidents rencontrés. Le [guide de reproduction](docs/reproduction.md) et les [scripts](scripts/) complètent cette documentation.

Certaines configurations du dossier [`config/`](config/) ont été reconstruites à partir des manipulations et ne constituent pas encore des exports exacts des machines, notamment le `compose.yaml` et la signature Suricata. Elles doivent être vérifiées sur les VM avant une reproduction stricte.

Pour contrôler la syntaxe des fichiers du dépôt, sur Linux :

```bash
bash scripts/validate-repo.sh
```

La configuration Docker de référence peut être examinée avec `docker compose config -q`. Elle est destinée à un laboratoire isolé : OWASP Juice Shop est volontairement vulnérable et ne doit pas être publié directement sur Internet.

## Limites

La chaîne **WAF vers Wazuh** a été observée de bout en bout. La centralisation des événements Suricata et NetBird dans Wazuh n’a pas été démontrée. La règle `100501`, fondée sur une recherche textuelle, doit également être affinée pour un usage opérationnel.

Le contrôle d’accès a été validé avec le service de gestion NetBird hébergé ; un plan de contrôle local faisait partie de la cible envisagée, mais n’a pas été déployé. Les analyses de risques, le budget et la migration proposés dans [`docs/`](docs/) ne correspondent pas à un déploiement en production.

Les images et logiciels de tiers restent soumis à leurs licences respectives. La licence du dépôt s’applique aux travaux originaux qui y figurent.
