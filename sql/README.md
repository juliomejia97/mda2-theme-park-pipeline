# SQL

Scripts that create the ClickHouse tables. Run them in this order; the commands are in step 3 of the [README](../README.md#how-to-run-the-project).

| File | What it does |
| --- | --- |
| `01_tables.sql` | Creates the five tables, and the materialized view that calculates the 5-minute results |
| `02_views.sql` | Creates the five views that Grafana reads |
| `03_sample_rows.sql` | Optional. Adds one small example per table and shows the result. Use it only on an empty database |

What each table means: [docs/contracts/clickhouse.md](../docs/contracts/clickhouse.md).
