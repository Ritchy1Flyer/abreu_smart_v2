# AbreuSmart — Monorepo IoT Poulailler

Système complet de monitoring pour abreuvoirs de poulailler : mesure de **température** et **niveau d'eau** en temps réel, avec alertes automatiques, historique, et application mobile Flutter.

```
ESP32 (WiFi) ──MQTT──► Mosquitto ──► Backend Python ──► TimescaleDB
                            │
                            └──────────────────────────► Flutter App
```

---

## Contenu du monorepo

```
abreusmart/
├── docker-compose.yml       # Lance tout le backend en une commande
├── .env                     # Variables d'environnement (ne pas committer)
│
├── esp32/                   # Code embarqué Arduino
│   ├── abreusmart_esp32.ino # Sketch principal
│   ├── config.h             # ← Configurer WiFi, IP MQTT, GPIO ici
│   └── sensors.h            # Lecture DS18B20 + HC-SR04
│
├── mosquitto/               # Container : broker MQTT
│   └── mosquitto.conf
│
├── backend/                 # Container : API Python FastAPI
│   ├── main.py              # Point d'entrée + cycle de vie
│   ├── mqtt_listener.py     # Mosquitto → TimescaleDB (pont)
│   ├── db.py                # Pool de connexions asyncpg
│   ├── routes/
│   │   ├── history.py       # GET /api/history
│   │   ├── alerts.py        # GET /api/alerts
│   │   └── config.py        # GET+POST /api/config
│   ├── Dockerfile
│   └── requirements.txt
│
├── database/                # Container : TimescaleDB
│   └── init.sql             # Schéma initial (auto-exécuté au démarrage)
│
├── flutter_app/             # Application mobile Android/iOS
│   ├── pubspec.yaml
│   └── lib/
│       ├── core/            # Couleurs, constantes (IPs à configurer)
│       ├── models/          # SensorModel, AlertModel
│       ├── services/        # MqttService, ApiService
│       ├── providers/       # SensorProvider (état global)
│       └── views/           # Dashboard, Alertes, Historique, Réglages
│
└── docs/architecture/       # Diagrammes PlantUML
    ├── 01_architecture_globale.puml
    ├── 02_flux_donnees.puml
    ├── 03_structure_flutter.puml
    ├── 04_docker_architecture.puml
    └── 05_monorepo_structure.puml
```

---

## Prérequis

| Outil                   | Version       | Usage              |
| ----------------------- | ------------- | ------------------ |
| Docker + Docker Compose | ≥ 24 / ≥ 2.20 | Backend, MQTT, DB  |
| Flutter SDK             | ≥ 3.10        | Application mobile |
| Arduino IDE             | ≥ 2.0         | Firmware ESP32     |
| VS Code                 | Dernière      | Éditeur principal  |

### Extensions VS Code recommandées

- `Flutter` + `Dart`
- `Docker`
- `PlantUML` (preview des diagrammes)
- `YAML`
- `REST Client` (tester l'API sans Postman)

---

## Démarrage rapide

### Étape 1 — Cloner et configurer

```bash
git clone https://github.com/Ritchy1Flyer/abreu_smart_v2.git
cd abreu_smart_v2

# Créer le fichier d'environnement
cp .env .env.local   # optionnel, modifier selon besoins
```

### Étape 2 — Démarrer le backend (Docker)

```bash
# Depuis la racine du projet
docker-compose up --build

# Vérifier que tout tourne
docker-compose ps
```

Les services accessibles :

| Service            | URL                          |
| ------------------ | ---------------------------- |
| Mosquitto MQTT     | `localhost:1883`             |
| Backend API        | `http://localhost:8000`      |
| API Docs (Swagger) | `http://localhost:8000/docs` |
| TimescaleDB        | `localhost:5432`             |

### Étape 3 — Configurer et flasher l'ESP32

Ouvrir `esp32/config.h` et modifier :

```cpp
#define WIFI_SSID     "YOUR_WIFI_SSID"
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"
#define MQTT_SERVER   "192.168.1.10"  // IP locale de votre machine
```

Câblage des capteurs :

| Composant    | Pin ESP32 |
| ------------ | --------- |
| DS18B20 DATA | GPIO 4    |
| HC-SR04 TRIG | GPIO 12   |
| HC-SR04 ECHO | GPIO 14   |
| DS18B20 VCC  | 3.3V      |
| HC-SR04 VCC  | 5V        |
| GND (tout)   | GND       |

Bibliothèques Arduino à installer (Gestionnaire de bibliothèques) :

- `PubSubClient` — Nick O'Leary
- `DallasTemperature` — Miles Burton
- `OneWire` — Jim Studt

Flasher via Arduino IDE : ouvrir `esp32/abreusmart_esp32.ino`, sélectionner la carte **ESP32 Dev Module**, puis **Upload**.

### Étape 4 — Configurer et lancer Flutter

Ouvrir `flutter_app/lib/core/app_constants.dart` :

```dart
// Adapter selon ton contexte de développement :
static const String mqttHost   = '10.0.2.2';         // Émulateur Android
// static const String mqttHost = 'localhost';         // iOS Simulator
// static const String mqttHost = '192.168.1.10';      // Vrai téléphone WiFi

static const String apiBaseUrl = 'http://10.0.2.2:8000';
```

```bash
cd flutter_app
flutter pub get
flutter run
```

---

## Topics MQTT

| Topic                    | Publié par | Format               | Exemple    |
| ------------------------ | ---------- | -------------------- | ---------- |
| `poulailler/temperature` | ESP32      | float string         | `"28.3"`   |
| `poulailler/niveau_eau`  | ESP32      | float string (0–100) | `"65"`     |
| `poulailler/status`      | ESP32      | string               | `"online"` |

---

## API REST

| Méthode | Endpoint                | Description                                |
| ------- | ----------------------- | ------------------------------------------ |
| GET     | `/health`               | Santé du service                           |
| GET     | `/api/history?hours=24` | Historique des mesures (agrégé par 15 min) |
| GET     | `/api/latest`           | Dernière mesure                            |
| GET     | `/api/alerts?limit=50`  | Liste des alertes                          |
| PATCH   | `/api/alerts/{id}/read` | Marquer une alerte comme lue               |
| DELETE  | `/api/alerts`           | Supprimer les alertes lues                 |
| GET     | `/api/config`           | Lire les seuils                            |
| POST    | `/api/config`           | Sauvegarder les seuils                     |

Exemple de corps POST `/api/config` :

```json
{
  "temp_min": 20.0,
  "temp_max": 28.0,
  "level_min": 20.0
}
```

---

## Logique d'alertes

Les alertes sont générées à **deux niveaux** :

**Dans le Backend** (alerte permanente en DB) : le `mqtt_listener.py` compare chaque mesure aux seuils stockés dans `config` et insère une alerte dans la table `alerts` si le seuil est dépassé. Les doublons sont évités sur une fenêtre de 5 minutes.

**Dans Flutter** (alerte locale instantanée) : le `sensor_provider.dart` compare chaque valeur MQTT reçue aux seuils configurés localement et crée une alerte en mémoire immédiatement, sans attendre le backend. Cela garantit une notification instantanée même si la connexion REST est lente.

| Capteur     | Avertissement         | Critique                  |
| ----------- | --------------------- | ------------------------- |
| Température | Hors plage [min, max] | ± 3°C au-delà de la plage |
| Niveau eau  | < seuil min           | < seuil min ÷ 2           |

---

## Schéma de la base de données

```sql
measurements (time, device_id, temperature, water_level)
  → hypertable TimescaleDB, index sur (device_id, time DESC)

alerts (id, time, device_id, title, message, level, is_read)
  → level IN ('info', 'warning', 'danger')

config (key, value, updated_at)
  → clés : temp_min, temp_max, level_min
```

---

## Données simulées (mode développement)

Si Docker n'est pas démarré, l'application Flutter fonctionne quand même :

- `MqttService` tente une reconnexion automatique toutes les 5 secondes
- `ApiService` retourne des données mockées réalistes en cas d'erreur réseau

Cela permet de travailler sur l'UI sans avoir besoin de l'infrastructure complète.

---

## Diagrammes d'architecture

Les fichiers `.puml` dans `docs/architecture/` se visualisent avec :

- Extension **PlantUML** dans VS Code → `Ctrl+Shift+P` → `PlantUML: Preview`
- En ligne : [plantuml.com](https://www.plantuml.com/plantuml)
- CLI : `java -jar plantuml.jar docs/architecture/*.puml`

---

## Commandes utiles

```bash
# Démarrer tout le backend
docker-compose up --build

# Arrêter (conserver les données)
docker-compose down

# Arrêter et supprimer les données
docker-compose down -v

# Voir les logs du backend
docker-compose logs -f backend

# Tester Mosquitto manuellement
docker exec -it abreusmart_mosquitto \
  mosquitto_pub -h localhost -t poulailler/temperature -m "25.5"

# Connexion directe à TimescaleDB
docker exec -it abreusmart_db \
  psql -U abreuuser -d abreusmart -c "SELECT * FROM measurements LIMIT 5;"

# Flutter — lancer sur émulateur
cd flutter_app && flutter run

# Flutter — build APK release
cd flutter_app && flutter build apk --release
```

---

## Dépannage

**Flutter : `Connection refused` sur MQTT**
→ Vérifier que Docker tourne : `docker-compose ps`
→ Vérifier l'IP dans `app_constants.dart`
→ Sur Android physique : utiliser l'IP LAN de ta machine, pas `10.0.2.2`

**ESP32 : pas de connexion MQTT**
→ Vérifier le WiFi et l'IP dans `config.h`
→ Vérifier que le port 1883 est accessible : `telnet 192.168.X.X 1883`

**Backend : `could not connect to server`**
→ TimescaleDB démarre lentement, attendre 10–15s après `docker-compose up`
→ Vérifier : `docker-compose logs timescaledb`

**Pas de données dans l'historique**
→ L'ESP32 publie-t-il ? Vérifier le moniteur série Arduino
→ Le backend reçoit-il ? `docker-compose logs backend`

---

## Licence

Projet éducatif — libre d'utilisation et de modification.
