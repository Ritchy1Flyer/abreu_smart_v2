#pragma once

#include <OneWire.h>
#include <DallasTemperature.h>
#include "../config.h"

// ── DS18B20 — Température ─────────────────────────────────
OneWire oneWire(ONE_WIRE_BUS);
DallasTemperature tempSensor(&oneWire);

void initSensors()
{
    tempSensor.begin();

    // HC-SR04
    pinMode(TRIG_PIN, OUTPUT);
    pinMode(ECHO_PIN, INPUT);

    Serial.println("[Capteurs] Initialisation OK");
    Serial.printf("[Capteurs] DS18B20 trouvés : %d\n", tempSensor.getDeviceCount());
}

// Retourne la température en °C, ou -999 en cas d'erreur
float readTemperature()
{
    tempSensor.requestTemperatures();
    float temp = tempSensor.getTempCByIndex(0);
    if (temp == DEVICE_DISCONNECTED_C)
    {
        Serial.println("[Capteurs] ERREUR DS18B20 déconnecté");
        return -999.0f;
    }
    return temp;
}

// Retourne le niveau d'eau en %, ou -1 en cas d'erreur
float readWaterLevel()
{
    // Impulsion TRIG
    digitalWrite(TRIG_PIN, LOW);
    delayMicroseconds(2);
    digitalWrite(TRIG_PIN, HIGH);
    delayMicroseconds(10);
    digitalWrite(TRIG_PIN, LOW);

    // Mesure durée echo (timeout 30ms)
    long duration = pulseIn(ECHO_PIN, HIGH, 30000);
    if (duration == 0)
    {
        Serial.println("[Capteurs] ERREUR HC-SR04 timeout");
        return -1.0f;
    }

    // Distance en cm (vitesse son ≈ 0.034 cm/µs)
    float distanceCm = (duration * 0.034f) / 2.0f;

    // Le capteur est au-dessus du réservoir.
    // Plus la distance est grande → niveau d'eau bas.
    float waterHeightCm = RESERVOIR_HEIGHT_CM - distanceCm;
    waterHeightCm = constrain(waterHeightCm, 0.0f, RESERVOIR_HEIGHT_CM);

    float percentage = (waterHeightCm / RESERVOIR_HEIGHT_CM) * 100.0f;
    return percentage;
}
