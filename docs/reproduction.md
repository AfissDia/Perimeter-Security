# Reproduction des tests

Ce guide concerne le laboratoire. Il ne constitue pas une procédure de déploiement en production.

## 1. Conditions de départ

Le dépôt contient une configuration Docker reconstituée, pas un export complet des machines virtuelles. Les configurations pfSense, NetBird et Wazuh doivent être adaptées à l'environnement. Les tests ont été exécutés sur un poste Windows de 16 Go de RAM et plusieurs VM VirtualBox, en phases successives.

Pour le WAF, disposer d'un hôte Linux avec Docker Engine, Docker Compose et assez d'espace pour les images. Ne pas publier Juice Shop directement sur Internet.

## 2. Démarrer le WAF

Depuis la racine du dépôt :

```bash
cd config/docker
docker compose config -q
docker compose up -d
docker compose ps
```

Le service `juice-shop` doit rester non publié sur l'hôte. Le service `waf` publie `127.0.0.1:8080`. En cas de redémarrage en boucle, lire `docker compose logs --tail=40 waf` avant toute recréation du réseau.

## 3. Vérifier la détection applicative

Dans un terminal sur le même hôte :

```bash
curl -I --max-time 8 http://127.0.0.1:8080/
curl -s -o /dev/null -w 'HTTP %{http_code}\n' \
  --get --data-urlencode "id=1' OR '1'='1" \
  http://127.0.0.1:8080/
```

Une requête normale renvoyait `200` et la requête SQLi de test `403` dans l'environnement d'origine. Ces réponses sont à vérifier dans toute nouvelle installation. Pour examiner les messages :

```bash
docker compose logs --tail=50 waf
```

Les identifiants OWASP CRS observés dans la démonstration étaient `942100` (SQLi) et `949110` (seuil de blocage).

## 4. Collecte Wazuh

L'agent Wazuh était installé sur le serveur Ubuntu. Il suivait le fichier JSON Docker du conteneur WAF, ce qui a permis de déclencher une règle locale du Manager (ID `100501`, niveau 10).

Retrouver le fichier du conteneur :

```bash
sudo docker inspect p5-waf --format '{{.LogPath}}'
```

Comparer le chemin à l'entrée `<localfile>` dans `/var/ossec/etc/ossec.conf`. Le chemin contient l'ID du conteneur ; **il change après `docker compose down` puis `up`**. La configuration doit être mise à jour après toute recréation. Une procédure stable par montage de journaux doit être testée avant de la déclarer opérationnelle.

Le fragment d'agent est dans [`../config/wazuh/agent-localfile-example.xml`](../config/wazuh/agent-localfile-example.xml). La règle du Manager est dans [`../config/wazuh/local_rules-snippet.xml`](../config/wazuh/local_rules-snippet.xml).

## 5. Vérification du SOC

Sur le Manager :

```bash
sudo systemctl is-active wazuh-manager wazuh-indexer wazuh-dashboard
sudo /var/ossec/bin/agent_control -l
sudo grep '"id":"100501"' /var/ossec/logs/alerts/alerts.json | tail -n 1
```

Dans Threat Hunting, filtrer la période du test, le nom de l'agent et `rule.id: 100501` selon les champs disponibles dans l'interface. La capture de démonstration est conservée dans [`../evidence/wazuh-threat-hunting-100501.png`](../evidence/wazuh-threat-hunting-100501.png).

## 6. NetBird et pfSense

Le peer NetBird Ubuntu utilisait le groupe `P5-Servers` ; les clients autorisés étaient dans `P5-Employees`. La politique autorisait le port TCP 8080. Ces valeurs sont des exemples de laboratoire, pas une politique prête pour la production. Le fichier [`../config/docker/compose.netbird.override.example.yaml`](../config/docker/compose.netbird.override.example.yaml) illustre la publication sous une adresse NetBird existante. **Ne pas appliquer l'override si le peer n'est pas connecté et si l'adresse n'est pas présente localement.**

Pour pfSense/Suricata, le dépôt ne contient pas d'export complet de la VM. La règle locale ICMP peut servir de référence de test, mais elle doit être confrontée à la configuration exportée depuis pfSense.

## 7. Arrêt

```bash
cd config/docker
docker compose down
```

Ne pas ajouter `-v` sans avoir vérifié les volumes persistants. Une nouvelle création du WAF invalidera le chemin de journaux Docker précédemment enregistré dans l'agent Wazuh.
