import os
import asyncio
import logging
import paho.mqtt.client as mqtt
from db import get_pool

logger = logging.getLogger("mqtt_listener")

MQTT_HOST   = os.getenv("MQTT_HOST", "mosquitto")
MQTT_PORT   = int(os.getenv("MQTT_PORT", 1883))
CLIENT_ID   = "backend_listener"

# Dernières valeurs reçues (pour les écrire ensemble)
_last: dict = {"temperature": None, "water_level": None}
_main_loop: asyncio.AbstractEventLoop | None = None

# ── Callbacks MQTT ────────────────────────────────────────────────────────

def on_connect(client, userdata, flags, rc, properties=None):
    if rc == 0:
        logger.info("MQTT connecté à %s:%s", MQTT_HOST, MQTT_PORT)
        client.subscribe("poulailler/#", qos=1)
    else:
        logger.error("Échec connexion MQTT, code %s", rc)

def on_message(client, userdata, msg):
    topic   = msg.topic
    payload = msg.payload.decode("utf-8").strip()
    try:
        value = float(payload)
    except ValueError:
        return

    if topic == "poulailler/temperature":
        _last["temperature"] = value
        logger.debug("Température reçue : %.1f°C", value)
    elif topic == "poulailler/niveau_eau":
        _last["water_level"] = value
        logger.debug("Niveau eau reçu : %.0f%%", value)

    # Dès qu'on a les deux valeurs, on insère en base
    if _last["temperature"] is not None and _last["water_level"] is not None:
        if _main_loop is None or _main_loop.is_closed():
            logger.error("Boucle asyncio indisponible, insertion ignorée")
            return
        asyncio.run_coroutine_threadsafe(
            _insert_measurement(_last["temperature"], _last["water_level"]),
            _main_loop,
        )

def on_disconnect(client, userdata, rc, properties=None):
    logger.warning("MQTT déconnecté (code %s), reconnexion...", rc)

# ── Écriture en base ──────────────────────────────────────────────────────

async def _insert_measurement(temperature: float, water_level: float):
    try:
        pool = await get_pool()
        async with pool.acquire() as conn:
            await conn.execute(
                """
                INSERT INTO measurements (temperature, water_level)
                VALUES ($1, $2)
                """,
                temperature, water_level,
            )
            # Vérifier les seuils et créer des alertes si besoin
            await _check_thresholds(conn, temperature, water_level)
    except Exception as e:
        logger.error("Erreur insertion DB : %s", e)

async def _check_thresholds(conn, temperature: float, water_level: float):
    rows = await conn.fetch("SELECT key, value FROM config")
    cfg  = {r["key"]: float(r["value"]) for r in rows}

    alerts = []
    if temperature > cfg.get("temp_max", 28):
        alerts.append(("Température haute", f"{temperature:.1f}°C > {cfg['temp_max']}°C", "warning"))
    if temperature < cfg.get("temp_min", 20):
        alerts.append(("Température basse", f"{temperature:.1f}°C < {cfg['temp_min']}°C", "warning"))
    if water_level < cfg.get("level_min", 20) / 2:
        alerts.append(("Niveau eau critique", f"{water_level:.0f}% — remplissage urgent", "danger"))
    elif water_level < cfg.get("level_min", 20):
        alerts.append(("Niveau eau bas", f"{water_level:.0f}% < {cfg['level_min']}%", "warning"))

    for title, message, level in alerts:
        # Évite les doublons dans les 5 dernières minutes
        existing = await conn.fetchval(
            """
            SELECT COUNT(*) FROM alerts
            WHERE title=$1 AND time > NOW() - INTERVAL '5 minutes'
            """,
            title,
        )
        if existing == 0:
            await conn.execute(
                "INSERT INTO alerts (title, message, level) VALUES ($1, $2, $3)",
                title, message, level,
            )
            logger.warning("Alerte créée : %s", title)

# ── Démarrage ─────────────────────────────────────────────────────────────

def start_mqtt_listener():
    global _main_loop
    _main_loop = asyncio.get_running_loop()

    client = mqtt.Client(
        client_id=CLIENT_ID,
        callback_api_version=mqtt.CallbackAPIVersion.VERSION2,
    )
    client.on_connect    = on_connect
    client.on_message    = on_message
    client.on_disconnect = on_disconnect

    client.connect_async(MQTT_HOST, MQTT_PORT, keepalive=60)
    client.loop_start()
    logger.info("Listener MQTT démarré")
    return client
