-- One small example per table, to check that everything works.
-- Real: Big Thunder Mountain at 14:00 UTC on 21 December (fixtures/kafka/).
-- Invented: the stop of Buzz Lightyear, the normal level, the forecast and the downtime context.
-- Do not run it on a database with real results.
USE themepark;

INSERT INTO normal_level VALUES
    ('disneyland-park', '852d957c-382e-4afb-bb74-70c9a79055df', 15, 45, 100);

INSERT INTO ride_readings VALUES
    ('disneyland-park', '852d957c-382e-4afb-bb74-70c9a79055df', 'Big Thunder Mountain', 'Frontierland',
     'OPERATING', 1, 60, '2026-12-21 13:59:17', '2026-12-21 14:00:05'),
    ('disneyland-park', '03992704-698d-474b-a721-a5ac3498edb9', 'Buzz Lightyear Laser Blast', 'Discoveryland',
     'DOWN', 1, NULL, '2026-12-21 13:59:17', '2026-12-21 14:00:05');

INSERT INTO forecast VALUES
    ('disneyland-park', '852d957c-382e-4afb-bb74-70c9a79055df', 'Big Thunder Mountain', 'Frontierland',
     '2026-12-21 14:00:05', '2026-12-21 14:30:05', 50, 'sample');

INSERT INTO downtime_context VALUES
    ('disneyland-park', '03992704-698d-474b-a721-a5ac3498edb9', 'Buzz Lightyear Laser Blast',
     '2026-12-21 13:00:05', '2026-12-21 13:20:05',
     'f0525c25-4ea2-49b7-aab5-150b27658fb6', 'Orbitron®', 35, 45);

SELECT 'ride_now' AS view, ride_name, status, avg_wait_min, normal_wait_min, is_congested FROM ride_now ORDER BY ride_name;
SELECT 'zone_now' AS view, zone, rides_operating, rides_congested FROM zone_now ORDER BY zone;
SELECT 'downtimes' AS view, ride_name, status, started_at, ended_at FROM downtimes;
SELECT 'forecast_now' AS view, ride_name, target_at, predicted_wait_min, will_be_congested FROM forecast_now;
SELECT 'downtime_context' AS table, ride_name, neighbour_name, avg_wait_before_min, avg_wait_during_min FROM downtime_context FINAL;
