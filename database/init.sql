-- ── Extension TimescaleDB ────────────────────────────────
CREATE EXTENSION IF NOT EXISTS timescaledb;

-- ── Table des mesures capteurs ────────────────────────────
CREATE TABLE IF NOT EXISTS measurements (
    time        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    device_id   TEXT        NOT NULL DEFAULT 'esp32_01',
    temperature DOUBLE PRECISION,
    water_level DOUBLE PRECISION
);

-- Convertir en hypertable (optimisé séries temporelles)
SELECT create_hypertable('measurements', 'time', if_not_exists => TRUE);

-- Index pour les requêtes fréquentes
CREATE INDEX IF NOT EXISTS idx_measurements_device
    ON measurements (device_id, time DESC);

-- ── Table des alertes ─────────────────────────────────────
CREATE TABLE IF NOT EXISTS alerts (
    id          SERIAL PRIMARY KEY,
    time        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    device_id   TEXT        NOT NULL DEFAULT 'esp32_01',
    title       TEXT        NOT NULL,
    message     TEXT,
    level       TEXT        NOT NULL DEFAULT 'warning'
                CHECK (level IN ('info', 'warning', 'danger')),
    is_read     BOOLEAN     NOT NULL DEFAULT FALSE
);

-- ── Table de configuration / seuils ──────────────────────
CREATE TABLE IF NOT EXISTS config (
    key         TEXT PRIMARY KEY,
    value       TEXT NOT NULL,
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Valeurs par défaut
INSERT INTO config (key, value) VALUES
    ('temp_min',   '20'),
    ('temp_max',   '28'),
    ('level_min',  '20')
ON CONFLICT (key) DO NOTHING;

-- ── Vue pratique : dernière mesure par device ─────────────
CREATE OR REPLACE VIEW latest_measurements AS
    SELECT DISTINCT ON (device_id)
        device_id, time, temperature, water_level
    FROM measurements
    ORDER BY device_id, time DESC;
