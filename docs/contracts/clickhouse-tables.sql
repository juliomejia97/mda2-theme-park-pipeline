-- Contract: ClickHouse tables read by Grafana.
-- Owner: workstream B. Readers: workstream D (Grafana).
-- If ClickHouse is not available in OSBDET, create the same tables in MariaDB (lab 8.2).

CREATE DATABASE IF NOT EXISTS themepark;

-- One row per ride per sliding 5-minute window (updated every minute). Business questions 1 and 2.
CREATE TABLE IF NOT EXISTS themepark.live_metrics
(
    window_start     DateTime,
    window_end       DateTime,
    park_slug        String,
    ride_id          String,
    ride_name        String,
    zone             String,
    status           String,              -- last status in the window
    avg_wait_min     Nullable(Float32),
    max_wait_min     Nullable(UInt16),
    p90_wait_min     Nullable(Float32),   -- normal level for this hour
    is_congested     UInt8,               -- avg_wait_min > p90_wait_min
    is_spike         UInt8,
    inserted_at      DateTime DEFAULT now()
)
ENGINE = MergeTree
ORDER BY (park_slug, ride_id, window_end);

-- One row per downtime or closure period. Business question 2.
CREATE TABLE IF NOT EXISTS themepark.ride_status_events
(
    park_slug        String,
    ride_id          String,
    ride_name        String,
    status           String,              -- DOWN, CLOSED, REFURBISHMENT
    started_at       DateTime,
    ended_at         Nullable(DateTime),  -- null while still ongoing
    duration_min     Nullable(Float32),
    inserted_at      DateTime DEFAULT now()
)
ENGINE = MergeTree
ORDER BY (park_slug, ride_id, started_at);

-- One row per ride per scoring. Business question 3.
CREATE TABLE IF NOT EXISTS themepark.forecasts
(
    made_at              DateTime,
    target_time          DateTime,        -- made_at + 30 minutes
    park_slug            String,
    ride_id              String,
    ride_name            String,
    predicted_wait_min   Float32,
    p90_wait_min         Nullable(Float32),
    will_be_congested    UInt8,
    model_version        String,
    inserted_at          DateTime DEFAULT now()
)
ENGINE = MergeTree
ORDER BY (park_slug, ride_id, made_at);

-- Normal level per ride and hour, loaded from curated/ride_p90.
CREATE TABLE IF NOT EXISTS themepark.ride_p90
(
    park_slug        String,
    ride_id          String,
    hour_local       UInt8,
    p90_wait_min     Float32,
    n_obs            UInt32
)
ENGINE = ReplacingMergeTree
ORDER BY (park_slug, ride_id, hour_local);

-- One row per (downed ride, neighbour) pair and downtime event. Context for business question 2 (ticket D2).
CREATE TABLE IF NOT EXISTS themepark.ride_spillover
(
    park_slug               String,
    down_ride_id            String,
    down_ride_name          String,
    neighbour_ride_id       String,
    neighbour_ride_name     String,
    distance_m              Float32,
    down_started_at         DateTime,
    neighbour_wait_before   Nullable(Float32),  -- average in the 30 min before downtime
    neighbour_wait_during   Nullable(Float32),  -- average during downtime
    inserted_at             DateTime DEFAULT now()
)
ENGINE = MergeTree
ORDER BY (park_slug, down_ride_id, down_started_at);
