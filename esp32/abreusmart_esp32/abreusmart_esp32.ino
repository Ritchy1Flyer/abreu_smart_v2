/*
 * AbreuSmart — Firmware ESP32
 * ─────────────────────────────────────────────────────────
 * Lit la température (DS18B20) et le niveau d'eau (HC-SR04)
 * puis publie les valeurs sur Mosquitto via MQTT.
 *
 * Dépendances (Arduino IDE → Gestionnaire de bibliothèques) :
 *   - PubSubClient  (Nick O'Leary)
 *   - DallasTemperature (Miles Burton)
 *   - OneWire (Jim Studt)
 */

#include <WiFi.h>
#include <PubSubClient.h>
#include "../config.h"
#include "../sensors.h"

// ── Clients ──────────────────────────────────────────────
WiFiClient wifiClient;
PubSubClient mqttClient(wifiClient);

// ── Timing ───────────────────────────────────────────────
unsigned long lastMeasureTime = 0;

// ─────────────────────────────────────────────────────────
// WiFi
// ─────────────────────────────────────────────────────────
void connectWifi()
{
    if (WiFi.status() == WL_CONNECTED)
        return;

    Serial.printf("\n[WiFi] Connexion à %s", WIFI_SSID);
    WiFi.begin(WIFI_SSID, WIFI_PASSWORD);

    int attempts = 0;
    while (WiFi.status() != WL_CONNECTED && attempts < 30)
    {
        delay(500);
        Serial.print(".");
        attempts++;
    }

    if (WiFi.status() == WL_CONNECTED)
    {
        Serial.printf("\n[WiFi] Connecté — IP : %s\n", WiFi.localIP().toString().c_str());
    }
    else
    {
        Serial.println("\n[WiFi] ERREUR — redémarrage dans 10s");
        delay(10000);
        ESP.restart();
    }
}

// ─────────────────────────────────────────────────────────
// MQTT
// ─────────────────────────────────────────────────────────
void connectMqtt()
{
    while (!mqttClient.connected())
    {
        Serial.printf("[MQTT] Connexion à %s:%d...", MQTT_SERVER, MQTT_PORT);

        if (mqttClient.connect(MQTT_CLIENT))
        {
            Serial.println(" OK");
            // Publier un message de présence
            mqttClient.publish(TOPIC_STATUS, "online", true);
        }
        else
        {
            Serial.printf(" ERREUR (code %d), retry dans %ds\n",
                          mqttClient.state(), RECONNECT_DELAY_MS / 1000);
            delay(RECONNECT_DELAY_MS);
        }
    }
}

void publishFloat(const char *topic, float value, int decimals = 1)
{
    char buffer[16];
    dtostrf(value, 1, decimals, buffer);
    bool ok = mqttClient.publish(topic, buffer);
    Serial.printf("[MQTT] %s → %s %s\n", topic, buffer, ok ? "✓" : "✗");
}

// ─────────────────────────────────────────────────────────
// Setup & Loop
// ─────────────────────────────────────────────────────────
void setup()
{
    Serial.begin(115200);
    delay(1000);

    Serial.println("\n╔══════════════════════════╗");
    Serial.println("║   AbreuSmart ESP32 v2    ║");
    Serial.println("╚══════════════════════════╝");

    initSensors();
    connectWifi();

    mqttClient.setServer(MQTT_SERVER, MQTT_PORT);
    mqttClient.setKeepAlive(60);
}

void loop()
{
    // Maintenir les connexions
    if (WiFi.status() != WL_CONNECTED)
        connectWifi();
    if (!mqttClient.connected())
        connectMqtt();
    mqttClient.loop();

    // Mesure toutes les MEASURE_INTERVAL_MS
    unsigned long now = millis();
    if (now - lastMeasureTime >= MEASURE_INTERVAL_MS)
    {
        lastMeasureTime = now;

        float temperature = readTemperature();
        float waterLevel = readWaterLevel();

        Serial.println("─────────────────────────");
        Serial.printf("Température : %.1f°C\n", temperature);
        Serial.printf("Niveau eau  : %.0f%%\n", waterLevel);

        // Publier seulement si les valeurs sont valides
        if (temperature != -999.0f)
        {
            publishFloat(TOPIC_TEMP, temperature, 1);
        }
        if (waterLevel >= 0.0f)
        {
            publishFloat(TOPIC_LEVEL, waterLevel, 0);
        }
    }
}
