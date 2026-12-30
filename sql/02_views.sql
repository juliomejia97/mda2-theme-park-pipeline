USE themepark;

-- One row per ride and 5-minute block, with flags. The current block updates every minute
CREATE VIEW ride_history AS
WITH merged AS (
    SELECT park_slug, ride_id, window_start,
           any(ride_name)           AS name,
           any(zone)                AS ride_zone,
           argMaxMerge(last_status) AS status,
           avgMerge(avg_wait)       AS avg_wait_min,
           max(max_wait)            AS max_wait_min,
           argMinMerge(first_wait)  AS first_wait_min,
           argMaxMerge(last_wait)   AS last_wait_min,
           max(last_reading_at)     AS reading_at
    FROM ride_5min
    GROUP BY park_slug, ride_id, window_start
)
SELECT
    m.park_slug AS park_slug, m.ride_id AS ride_id, m.name AS ride_name,
    m.ride_zone AS zone, m.window_start AS window_start, m.status AS status,
    m.avg_wait_min AS avg_wait_min, m.max_wait_min AS max_wait_min,
    m.last_wait_min AS last_wait_min,
    -- a LEFT JOIN without a match returns 0, which would flag every ride above 15 minutes
    if(n.n_obs = 0, NULL, n.p90_wait_min) AS normal_wait_min,
    ifNull(m.status = 'OPERATING' AND m.avg_wait_min >= 15
           AND m.avg_wait_min > normal_wait_min, 0) AS is_congested,
    ifNull(m.status = 'OPERATING'            -- 15 is provisional, B4 sets it
           AND toInt32(m.last_wait_min) - toInt32(m.first_wait_min) >= 15, 0) AS is_spike,
    m.reading_at AS last_reading_at
FROM merged AS m
LEFT JOIN (SELECT * FROM normal_level FINAL) AS n
    ON  n.park_slug = m.park_slug AND n.ride_id = m.ride_id
    AND n.hour_local = toHour(m.window_start, 'Europe/Paris');

-- Question 1, rides
CREATE VIEW ride_now AS
SELECT * FROM ride_history
WHERE last_reading_at > (SELECT max(ingested_at) FROM ride_readings) - INTERVAL 5 MINUTE
ORDER BY window_start DESC
LIMIT 1 BY park_slug, ride_id;

-- Question 1, zones
CREATE VIEW zone_now AS
SELECT park_slug, zone,
       countIf(status = 'OPERATING') AS rides_operating,
       sum(is_congested)             AS rides_congested,
       if(rides_operating = 0, NULL, rides_congested / rides_operating) AS congested_share
FROM ride_now
GROUP BY park_slug, zone;

-- Question 2
CREATE VIEW downtimes AS
WITH
    latest AS (
        SELECT park_slug, max(ingested_at) AS park_latest
        FROM ride_readings GROUP BY park_slug
    ),
    marked AS (          -- marks each status change
        SELECT park_slug, ride_id, ride_name, zone, toString(status) AS st, ingested_at,
               toDate(ingested_at) AS park_day,
               st != lagInFrame(st, 1, '') OVER (
                   PARTITION BY park_slug, ride_id, park_day ORDER BY ingested_at
                   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS changed
        FROM ride_readings FINAL
        WHERE park_open = 1
    ),
    numbered AS (        -- numbers the periods with the same status
        SELECT *, sum(changed) OVER (
                   PARTITION BY park_slug, ride_id, park_day ORDER BY ingested_at
                   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS run_id
        FROM marked
    ),
    runs AS (            -- one row per period
        SELECT park_slug, ride_id, park_day, run_id,
               any(ride_name) AS name, any(zone) AS ride_zone, any(st) AS run_status,
               min(ingested_at) AS run_start, max(ingested_at) AS last_seen
        FROM numbered GROUP BY park_slug, ride_id, park_day, run_id
    ),
    bounded AS (         -- a period ends when the next one starts
        SELECT *, leadInFrame(toNullable(run_start)) OVER (
                   PARTITION BY park_slug, ride_id, park_day ORDER BY run_start
                   ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING) AS next_start
        FROM runs
    )
SELECT
    b.park_slug AS park_slug, b.ride_id AS ride_id, b.name AS ride_name,
    b.ride_zone AS zone, b.run_status AS status, b.run_start AS started_at,
    multiIf(b.next_start IS NOT NULL, b.next_start,
            b.last_seen >= l.park_latest - INTERVAL 2 MINUTE, NULL,  -- ongoing
            b.last_seen) AS ended_at,
    dateDiff('minute', b.run_start, ifNull(b.next_start, b.last_seen)) AS duration_min
FROM bounded AS b
INNER JOIN latest AS l ON l.park_slug = b.park_slug
WHERE b.run_status != 'OPERATING';

-- Question 3
CREATE VIEW forecast_now AS
SELECT
    f.park_slug AS park_slug, f.ride_id AS ride_id, f.ride_name AS ride_name,
    f.zone AS zone, f.issued_at AS issued_at, f.target_at AS target_at,
    f.predicted_wait_min AS predicted_wait_min,
    if(n.n_obs = 0, NULL, n.p90_wait_min) AS normal_wait_min,
    ifNull(f.predicted_wait_min >= 15
           AND f.predicted_wait_min > normal_wait_min, 0) AS will_be_congested,
    f.model_version AS model_version
FROM (SELECT * FROM forecast FINAL
      -- when a day is replayed, ignores forecasts from later
      WHERE issued_at <= (SELECT max(ingested_at) FROM ride_readings)
      ORDER BY target_at DESC LIMIT 1 BY park_slug, ride_id) AS f
LEFT JOIN (SELECT * FROM normal_level FINAL) AS n
    ON  n.park_slug = f.park_slug AND n.ride_id = f.ride_id
    AND n.hour_local = toHour(f.target_at, 'Europe/Paris')
WHERE f.target_at > (SELECT max(ingested_at) FROM ride_readings);  -- hides expired forecasts
