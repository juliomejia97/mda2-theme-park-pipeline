# ClickHouse: what it must hold

The tables are **not decided yet**. Ticket **B0** designs them: table names, engines, sort keys, and which work Spark does and which ClickHouse does. ClickHouse can aggregate data as it arrives (materialized views), so part of the work planned in Spark may move there.

Until B0 is merged, tickets that write to or read from ClickHouse build and check their logic with Spark DataFrames and the [sample data](../../fixtures/), then connect to the tables B0 creates.

## What each part of the pipeline needs

| Data | Written by | Read by | Business question |
| --- | --- | --- | --- |
| Average and maximum wait per ride over the last 5 minutes, refreshed every minute, with status, zone and the congested and spike flags | B3, B4 | D3, D4 | 1 |
| Each downtime or closure of a ride: status, start, end, duration (end empty while ongoing) | B4 | D3, D4 | 2 |
| Normal level per ride and local hour (90th percentile wait, number of values used) | C2 | B4, D3 | 1 |
| Forecast wait in 30 minutes per ride, whether it will be above its normal level, model version | C5 | D3 | 3 |
| For each downtime, each neighbour's average wait in the 30 minutes before and during it | D2 | D3 | 2 (context) |

## Rules the design keeps

- Same identifiers as the [Kafka message](kafka-live-message.md): `park_slug`, `ride_id`, `ride_name`.
- A missing wait stays empty (null), never 0.
- If a laptop cannot reach ClickHouse by 30 December (ticket S6), B0 designs the same data for MariaDB (lab 8.2).

## When B0 is merged

B0 puts the table scripts in [`sql/`](../../sql/) and replaces the first section of this page with the table for each row above.
