# AtlasCloud : s├®curit├® p├®rim├®trique

Projet de groupe r├®alis├® ├á La Plateforme_ en octobre et novembre 2026. Le sujet porte sur la refonte de la s├®curit├® p├®rim├®trique dÔÇÖune entreprise SaaS fictive. JÔÇÖai particip├® ├á la mise en place dÔÇÖun laboratoire VirtualBox pour tester le filtrage r├®seau, la protection dÔÇÖune application Web, les acc├¿s distants et la supervision des alertes.

## Environnement

| Composant | R├┤le | Configuration du laboratoire |
| --- | --- | --- |
| pfSense CE 2.9.0 | Pare-feu et routage ; Suricata IDS/IPS | LAN `192.168.100.1/24` |
| Ubuntu Server | H├┤te Docker et agent Wazuh | `192.168.100.10/24` |
| OWASP Juice Shop | Application Web de test | Port 3000, r├®seau Docker interne |
| Nginx, ModSecurity, OWASP CRS | WAF plac├® devant Juice Shop | Port HTTP 8080 |
| NetBird | Acc├¿s distant contr├┤l├® par groupe | Peer Ubuntu `100.76.144.250` lors des tests |
| Wazuh 4.14.9 | Collecte, analyse et consultation des alertes | `192.168.100.20/24` |

Le laboratoire a fonctionn├® sur un poste disposant de 16 Go de RAM. Les essais pfSense/Suricata et Wazuh ont ├®t├® r├®alis├®s en phases distinctes pour rester dans les limites mat├®rielles.

Les sch├®mas sont disponibles dans [`diagrams/`](diagrams/).

## Tests effectu├®s

| Sc├®nario | R├®sultat observ├® | Preuve |
| --- | --- | --- |
| D├®tection ICMP avec Suricata | Alerte sur la r├¿gle locale SID `1000001` | [Capture IDS](evidence/suricata-ids-icmp.png) |
| Blocage ICMP avec Suricata en IPS | Ping refus├® apr├¿s activation du blocage | [Capture IPS](evidence/suricata-ips-drop.png) |
| Acc├¿s normal ├á Juice Shop | HTTP `200` ├á travers le WAF | [Tests HTTP](evidence/waf-tests-http-200-403.png) |
| Injection SQL de test | HTTP `403` ; r├¿gles CRS `942100` et `949110` | [Blocage 403](evidence/waf-blocage-http-403.png) |
| Acc├¿s distant NetBird | TCP 8080 autoris├® ; SSH sur le tunnel non autoris├® ; acc├¿s r├®voqu├® en d├®sactivant la politique | [HTTP 8080](evidence/netbird-acces-http-8080.png) et [SSH 22](evidence/netbird-refus-ssh-22.png) |
| D├®tection centralis├®e | Alerte Wazuh `100501`, niveau 10, li├®e ├á lÔÇÖagent Ubuntu | [Threat Hunting](evidence/wazuh-threat-hunting-100501.png) |

Les commandes, configurations et r├®sultats sont expliqu├®s dans le [rapport technique](rapport.md). Les captures montrent les r├®sultats des tests ; le d├®tail des r├¿gles CRS `942100` et `949110` a ├®galement ├®t├® v├®rifi├® dans les journaux JSON ModSecurity, dont aucun export brut nÔÇÖest fourni dans ce dossier.

## Utiliser le d├®p├┤t

Les fichiers dans [`config/`](config/) documentent la configuration du PoC. Certains ont ├®t├® **reconstitu├®s ├á partir des manipulations** et ne sont pas encore des exports exacts des machines virtuelles, notamment `config/docker/compose.yaml` et la r├¿gle Suricata.

Pour essayer la configuration reconstitu├®e sur un h├┤te Linux disposant de Docker et du plugin Compose (apr├¿s v├®rification des param├¿tres) :

```bash
cd config/docker
docker compose config -q
docker compose up -d
docker compose ps
```

Depuis la racine du d├®p├┤t, sur le m├¬me h├┤te :

```bash
bash scripts/test-waf.sh
```

Le script v├®rifie les r├®ponses HTTP 200 et 403. Juice Shop est volontairement vuln├®rable : ne pas exposer ce laboratoire sur Internet. Voir la [proc├®dure d├®taill├®e](docs/reproduction.md) et les [points restant ├á v├®rifier](docs/a-completer.md).

## Contenu

- [`rapport.md`](rapport.md) : ├®tapes de r├®alisation, commandes et r├®sultats.
- [`config/`](config/) : configurations de r├®f├®rence et exemples.
- [`scripts/`](scripts/) : v├®rification du WAF et du d├®p├┤t.
- [`diagrams/`](diagrams/) : sch├®mas Mermaid.
- [`evidence/`](evidence/) : captures des tests.
- [`docs/`](docs/) : reproduction, risques, architecture cible, plan de migration et budget ; [contr├┤les avant publication](docs/publication.md).
- [`presentation/`](presentation/) : supports de pr├®sentation conserv├®s comme archives du projet.

## Limites

La centralisation **WAF ÔåÆ Wazuh** a ├®t├® valid├®e, mais pas celle des ├®v├®nements Suricata et NetBird. La r├¿gle Wazuh `100501` recherche une cha├«ne dans le journal Docker ; elle doit ├¬tre affin├®e pour un usage op├®rationnel. LÔÇÖemplacement du journal Docker d├®pend de lÔÇÖidentifiant du conteneur et doit ├¬tre revu apr├¿s une recr├®ation.

Le contr├┤le dÔÇÖacc├¿s a ├®t├® test├® avec la gestion NetBird h├®berg├®e. Cette configuration ne r├®pond donc pas ├á lÔÇÖexigence dÔÇÖun plan de contr├┤le enti├¿rement local. LÔÇÖarchitecture cible, le calendrier de migration et le budget sur 18 mois sont des propositions, non des d├®ploiements ou des devis valid├®s.

Les logiciels et captures de tiers conservent leurs licences et droits respectifs. La licence MIT couvre seulement les fichiers originaux du d├®p├┤t. Les configurations reconstitu├®es ne remplacent pas les exports r├®els des VM.
