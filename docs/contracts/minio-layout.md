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

## How the data moves through MinIO

1. **Raw:** NiFi saves the API answers in `raw/`, without changes.
2. **Curated:** C1 reads `raw/history/` and `raw/schedule/`, and saves the clean table as Parquet in `curated/series_1min/`. C2, C3, C4 and D2 read that table and do not repeat the cleaning.
3. **Model:** C4 trains with `curated/series_1min/` and saves the model in `models/forecast_30min/`. C5 loads it in the streaming job and writes the forecasts to ClickHouse.

The repo copy in `data/backfill/` has the same content as `raw/`, but its paths are different: no `park=` in the folder name, and the files end in `.json.gz`. A notebook may read either one and must say which. Its result always goes to MinIO.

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

## Input columns of the forecast model (C4, C5)

The first model uses four columns. C4 and C5 must use the same names, types and meaning.

| Column | Type | In training (C4) | In the live job (C5) |
| --- | --- | --- | --- |
| `ride_id` | string | from `series_1min` | from the Kafka message |
| `hour_local` | int | from `series_1min` | Paris hour of `ingested_at` |
| `weekday` | int, 1 = Monday | from `series_1min` | Paris weekday of `ingested_at` |
| `standby_wait_min` | int | from `series_1min` | from the Kafka message |

- **What the model learns to predict:** `standby_wait_min` of the same ride 30 minutes later. It exists only in training.
- **Rows used:** only status `OPERATING` with a wait that is not null. Never replace a null with 0.
- **Weekday in Spark:** use `weekday() + 1`. `dayofweek()` starts on Sunday.
- **Optional inputs:** recent waits and neighbours' waits are not in the first model. If C4 adds one, update this table and tell Streaming before C5.

## `curated/ride_p90` columns

`park_slug`, `ride_id`, `hour_local`, `p90_wait_min` (double), `n_obs` (long).

Copies of the raw history already downloaded are in [data/backfill/history/](../../data/backfill/history/) (gzipped, same content as the API answer).
