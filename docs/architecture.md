# Architecture

The pipeline follows the five stages from class. Blue lines carry live data every minute. Dashed lines run in advance: loading history and training the model. GraphFrames has no lines because it is not part of the flow: it runs once and its result is a CSV file.

![Pipeline: ThemeParks.wiki to NiFi, Kafka and MinIO, Spark Streaming, Spark ML and GraphFrames, ClickHouse and Grafana](img/architecture.png)

Everything runs inside the OSBDET virtual machine. How to start it: [setup-osbdet.md](setup-osbdet.md).

A dark version is in [img/architecture-dark.png](img/architecture-dark.png). The editable source is [img/architecture.html](img/architecture.html).

## Stages

**1. Sources.** The ThemeParks.wiki API gives, for each ride, its status (operating, down, closed) and its standby waiting time. It also gives park opening hours and a history of past changes. It is public and free; a free key gives 30 days of history.

**2. Ingestion.** Apache NiFi asks the API for the live state of each park once a minute. It splits the answer into one message per ride and sends them to Kafka. A second NiFi flow saves history and opening hours as files in MinIO.

**3. Storage.** Apache Kafka keeps the live messages in order, so Spark can read them as a stream. MinIO keeps files: raw API answers, the cleaned history, the ride map and the trained model.

**4. Processing.** Spark Structured Streaming reads Kafka, cleans the messages, keeps only rides and adds the zone of each one. Spark ML learns from history how waits evolve and forecasts each ride's wait 30 minutes ahead; the streaming job loads that model and scores every update. GraphFrames connects rides that are close to each other, using the API coordinates. The positions do not change, so it runs once and saves the zone of each ride in a CSV file ([rides_zones.csv](../fixtures/rides_zones.csv)). It does not write to ClickHouse or send data to Spark: the jobs that need a zone read the file. The [specification](spec.md#proposed-solution) explains what we use the graph for.

**5. Serving.** ClickHouse receives one row per ride every minute. It computes the average wait of each ride in 5-minute blocks and flags rides that are congested, spiking or down. Grafana reads those results and shows the operations dashboard, with one panel per business question and alerts for spikes and downtime.

## Contracts between components

Each arrow in the diagram has a written contract, so teams can build their part with the sample data before the previous part exists.

| Between | Contract | Sample data |
| --- | --- | --- |
| NiFi → Kafka → Spark | [kafka-live-message.md](contracts/kafka-live-message.md) | [fixtures/kafka/](../fixtures/kafka/) |
| NiFi → MinIO → Spark | [minio-layout.md](contracts/minio-layout.md) | [data/backfill/](../data/backfill/), [fixtures/live/](../fixtures/live/) |
| Spark → ClickHouse → Grafana | [clickhouse.md](contracts/clickhouse.md) | [03_sample_rows.sql](../sql/03_sample_rows.sql) |
| Ride map (zones, coordinates) | [ride-zone.md](contracts/ride-zone.md) | [fixtures/rides_zones.csv](../fixtures/rides_zones.csv) |
| Graph | [graph.md](contracts/graph.md) | built from the ride map |
