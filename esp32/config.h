#ifndef CONFIG_H
#define CONFIG_H

// ── WiFi ──────────────────────────────────────────────────
// Assure-toi que ton point d'accès téléphone est en 2.4GHz
#define WIFI_SSID "TheMaintainer"
#define WIFI_PASSWORD "12345678"

// ── MQTT ──────────────────────────────────────────────────
// L'IP de ton PC sur le réseau du téléphone (vu via ifconfig)
#define MQTT_SERVER "10.102.204.248"
#define MQTT_PORT 1883
#define MQTT_CLIENT "esp32_abreusmart_01"

// Topics MQTT (Conformes au README)
#define TOPIC_TEMP "poulailler/temperature"
#define TOPIC_LEVEL "poulailler/niveau_eau"
#define TOPIC_STATUS "poulailler/status"

// ── Capteurs (Pins) ───────────────────────────────────────
// DS18B20 : N'oublie pas la résistance 4.7k entre D4 et 3.3V
#define ONE_WIRE_BUS 4

// HC-SR04 : VCC sur VIN (5V) et Echo protégé sur D14
#define TRIG_PIN 12
#define ECHO_PIN 14

// Paramètre réservoir (Distance entre capteur et fond vide)
#define RESERVOIR_HEIGHT_CM 30.0f

// ── Timing ────────────────────────────────────────────────
#define MEASURE_INTERVAL_MS 10000
#define RECONNECT_DELAY_MS 5000

#endif