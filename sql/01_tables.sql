CREATE DATABASE IF NOT EXISTS themepark;
USE themepark;

-- Written by B3: one row per ride and minute
CREATE TABLE ride_readings (
    park_slug         LowCardinality(String),
    ride_id           String,
    ride_name         String,
    zone              LowCardinality(String),
    status            Enum8('OPERATING' = 1, 'DOWN' = 2, 'CLOSED' = 3, 'REFURBISHMENT' = 4),
    park_open         UInt8,                 -- 1 during OPERATING hours
    standby_wait_min  Nullable(UInt16),      -- null = no data, 0 = no queue
    source_updated_at DateTime('UTC'),
    ingested_at       DateTime('UTC')
) ENGINE = ReplacingMergeTree
ORDER BY (park_slug, ride_id, ingested_at)
SETTINGS non_replicated_deduplication_window = 1000;  -- drops a batch that Spark retries

-- Filled by the materialized view: partial results per ride and window
CREATE TABLE ride_5min (
    park_slug       LowCardinality(String),
    ride_id         String,
    window_start    DateTime('UTC'),         -- 16:10 holds the readings from 16:10 to 16:14
    ride_name       String,
    zone            LowCardinality(String),
    avg_wait        AggregateFunction(avg, Nullable(UInt16)),
    max_wait        SimpleAggregateFunction(max, Nullable(UInt16)),
    first_wait      AggregateFunction(argMin, Nullable(UInt16), DateTime('UTC')),
    last_wait       AggregateFunction(argMax, Nullable(UInt16), DateTime('UTC')),
    last_status     AggregateFunction(argMax, Enum8('OPERATING' = 1, 'DOWN' = 2, 'CLOSED' = 3, 'REFURBISHMENT' = 4), DateTime('UTC')),
    last_reading_at SimpleAggregateFunction(max, DateTime('UTC'))
) ENGINE = AggregatingMergeTree
ORDER BY (park_slug, ride_id, window_start)
SETTINGS non_replicated_deduplication_window = 1000;  -- the view below also needs it

CREATE MATERIALIZED VIEW ride_5min_mv TO ride_5min AS
SELECT
    r.park_slug AS park_slug,
    r.ride_id   AS ride_id,
    toStartOfFiveMinutes(r.ingested_at) AS window_start,
    r.ride_name AS ride_name,
    r.zone      AS zone,
    avgState(r.standby_wait_min)                   AS avg_wait,
    max(r.standby_wait_min)                        AS max_wait,
    argMinState(r.standby_wait_min, r.ingested_at) AS first_wait,
    argMaxState(r.standby_wait_min, r.ingested_at) AS last_wait,
    argMaxState(r.status, r.ingested_at)           AS last_status,
    max(r.ingested_at)                             AS last_reading_at
FROM ride_readings AS r
GROUP BY park_slug, ride_id, window_start, ride_name, zone;

-- Written by C2
CREATE TABLE normal_level (
    park_slug    LowCardinality(String),
    ride_id      String,
    hour_local   UInt8,                      -- Paris hour, 0 to 23
    p90_wait_min Float32,
    n_obs        UInt32
) ENGINE = ReplacingMergeTree
ORDER BY (park_slug, ride_id, hour_local);

-- Written by C5
CREATE TABLE forecast (
    park_slug          LowCardinality(String),
    ride_id            String,
    ride_name          String,
    zone               LowCardinality(String),
    issued_at          DateTime('UTC'),      -- ingested_at of the reading used
    target_at          DateTime('UTC'),      -- issued_at + 30 minutes
    predicted_wait_min Float32,
    model_version      LowCardinality(String)
) ENGINE = ReplacingMergeTree(issued_at)
ORDER BY (park_slug, ride_id, target_at);

-- Written by D2
CREATE TABLE downtime_context (
    park_slug           LowCardinality(String),
    ride_id             String,
    ride_name           String,
    started_at          DateTime('UTC'),
    ended_at            DateTime('UTC'),
    neighbour_id        String,
    neighbour_name      String,
    avg_wait_before_min Nullable(Float32),   -- 30 minutes before
    avg_wait_during_min Nullable(Float32)
) ENGINE = ReplacingMergeTree
ORDER BY (park_slug, ride_id, started_at, neighbour_id);
