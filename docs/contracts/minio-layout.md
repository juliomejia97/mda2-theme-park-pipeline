# Contract: MinIO folders

Owners: Data (raw), Forecast (curated, models). Bucket: `themepark`.

| Path | Content | Written by | Read by |
| --- | --- | --- | --- |
| `raw/live/park=<slug>/date=<YYYY-MM-DD>/<HHmmss>.json` | Raw `/live` answer, one file per poll | S1 recorder, A1 | C1 |
| `raw/history/park=<slug>/<YYYY-MM-DD>.json` | Raw `/history?date=` answer, one park-day per file | S2, A2 | C1, D2 |
| `raw/schedule/park=<slug>/<YYYY-MM>.json` | Raw `/schedule/<YYYY>/<MM>` answer, one park-month per file. The current month is overwritten once a day | S2, A2 | C1, B3 (`park_open`) |
| `curated/series_1min/` | Parquet, one row per ride per minute, park opening hours only | C1 | C2, C3, C4, D2 |
| `curated/ride_p90/` | Parquet, 90th percentile wait per ride and hour. C2 also writes it to `normal_level` in ClickHouse, which is the copy the dashboard uses | C2 | nobody yet |
| `reference/rides_zones.csv` | Ride map, see [ride-zone.md](ride-zone.md) | D1 | B3, C4, D2 |
| `models/forecast_30min/` | Saved Spark ML `PipelineModel` | C4 | C5 |

`<slug>` is `disneyland-park` or `adventure-world`. Times in `raw/live` file names are UTC. Days and months in `raw/history` and `raw/schedule` are park days, in Paris time. Opening hours inside `raw/schedule` include the Paris offset (`+01:00`), so convert them to UTC when reading.

## `curated/series_1min` columns

| Column | Type | Meaning |
| --- | --- | --- |
| `park_slug` | string | park |
| `ride_id` | string | ride |
| `minute_utc` | timestamp | minute, UTC |
| `hour_local` | int | hour in Paris time, 0 to 23 |
| `weekday` | int | 1 = Monday, 7 = Sunday |
| `status` | string | last known status at that minute |
| `standby_wait_min` | int, nullable | last known standby wait |

## `curated/ride_p90` columns

`park_slug`, `ride_id`, `hour_local`, `p90_wait_min` (double), `n_obs` (long).

Copies of the raw history already downloaded are in [data/backfill/history/](../../data/backfill/history/) (gzipped, same content as the API answer).
