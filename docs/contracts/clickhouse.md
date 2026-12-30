# Contract: ClickHouse tables

Owner: Platform (B0). Scripts: [`sql/`](../../sql/).

**Spark cleans, ClickHouse calculates, Grafana shows.** Spark writes one row per ride every minute. ClickHouse turns those rows into 5-minute averages, congestion, spikes and stops. Grafana only reads the finished answers.

![Inside ClickHouse: Spark fills three tables, ClickHouse calculates the 5-minute averages, and Grafana reads the views](../img/clickhouse-flow.png)

- **Blue lines:** the path of the data, from left to right.
- **Dashed lines:** the comparison with the normal level, which decides if a ride is congested.
- **Not in the picture:** `downtime_context`, which D2 fills and Grafana reads directly, and `ride_history`, the same data as `ride_now` over time.

The full pipeline is in [architecture.md](../architecture.md). There is a [dark version](../img/clickhouse-flow-dark.png) and an [editable source](../img/clickhouse-flow.html).

## Which table do I use?

**Tables you write**

| Ticket | Table | One row per | Engine | Sort key |
| --- | --- | --- | --- | --- |
| B3 | `ride_readings` | ride and minute | ReplacingMergeTree | `park_slug, ride_id, ingested_at` |
| C2 | `normal_level` | ride and local hour | ReplacingMergeTree | `park_slug, ride_id, hour_local` |
| C5 | `forecast` | ride and target time | ReplacingMergeTree | `park_slug, ride_id, target_at` |
| D2 | `downtime_context` | stop and neighbour ride | ReplacingMergeTree | `park_slug, ride_id, started_at, neighbour_id` |

ClickHouse fills `ride_5min` by itself with a materialized view: a query that runs each time new rows arrive. Its engine is AggregatingMergeTree and its sort key is `park_slug, ride_id, window_start`. Nobody writes to it or reads it directly.

**Views you read**

| Need | View | Calculated by | Read by | Question |
| --- | --- | --- | --- | --- |
| Each ride now: status, average and maximum wait, normal level, congested and spike flags | `ride_now` | ClickHouse | D3, D4 | 1 |
| Each zone now: share of congested rides | `zone_now` | ClickHouse | D3 | 1 |
| The same ride data over time, for charts | `ride_history` | ClickHouse | D3 | 1 |
| Each stop: status, start, end, duration (end empty while ongoing) | `downtimes` | ClickHouse | D3, D4 | 2 |
| Neighbours' waits before and during a stop | `downtime_context FINAL` | Spark (D2) | D3 | 2 |
| Forecast in 30 minutes, normal level at that time, congested or not | `forecast_now` | Spark predicts, ClickHouse compares | D3 | 3 |

The exact columns are in [`01_tables.sql`](../../sql/01_tables.sql) and [`02_views.sql`](../../sql/02_views.sql).

## Example: Buzz Lightyear, 27 December

Spark writes one row per minute:

| `ingested_at` (UTC) | `status` | `standby_wait_min` |
| --- | --- | --- |
| 16:10:05 | OPERATING | 40 |
| 16:11:05 | OPERATING | 40 |
| 16:12:05 | OPERATING | 45 |
| 16:13:05 | OPERATING | 45 |
| 16:14:06 | DOWN | empty |

ClickHouse puts them in the 16:10 block: average **42.5**, maximum **45**, last status **DOWN**.

The ride opened again at 16:21, so `downtimes` shows one stop from 16:14 to 16:21: **7 minutes**.

## Rules for writers

1. **Only rides.** No shows or restaurants. The Kafka message does not say the type, so B3 keeps only the `ride_id` values in [rides_zones.csv](../../fixtures/rides_zones.csv). The same join adds `zone`.
2. **Empty is not 0.** A missing wait is null. 0 means there is no queue.
3. **Times are in UTC.** Grafana shows them in Paris time. Only `hour_local` is a Paris hour.
4. **Four statuses only:** `OPERATING`, `DOWN`, `CLOSED`, `REFURBISHMENT`. With any other value ClickHouse rejects the whole insert, so check it first.
5. **`park_open`** is 1 during `OPERATING` hours in the schedule. Extra hours count as closed, as in C1.
6. **`forecast`:** `issued_at` is the `ingested_at` of the reading used, and `target_at` is 30 minutes later.
7. **Connect as the user `pipeline`**, which has a setting that avoids counting a repeated batch twice.

## Questions from the team

**Do I need to remove duplicates?** No. The views return one row per ride, or per ride and block. If you read a table directly, add `FINAL` after its name.

**What if Spark sends the same batch twice?** ClickHouse ignores the copy if it is identical. For that, B3 keeps the same checkpoint, writes with `coalesce(1)` and adds no column with the current time.

**Does a stop include its zone?** Yes, `downtimes` has `zone`.

**Does the forecast say what time it is for?** Yes: `issued_at`, `target_at` and the normal level it was compared with.

**When does the average change?** Every minute, inside a fixed 5-minute block (16:10 to 16:14, then 16:15 to 16:19). At the start of a block it uses only one reading.

## Good to know

- A stop starts at the first reading where we see it. If the pipeline starts when a ride is already down, the duration is too short.
- Show the wait only when `status = 'OPERATING'`. A ride that has just stopped keeps its average until the block ends.
- A spike can stay on for several minutes. D4 sends one alert per spike.
- The spike threshold (15 minutes) is provisional. B4 decides it.
- Before replaying a day that is already loaded, empty the live tables. If not, the averages can count a reading twice:
  ```bash
  docker exec clickhouse clickhouse-client --multiquery -q "TRUNCATE TABLE themepark.ride_readings; TRUNCATE TABLE themepark.ride_5min; TRUNCATE TABLE themepark.forecast"
  ```
- If a laptop cannot reach ClickHouse (S6), MariaDB needs a different version of these scripts.
