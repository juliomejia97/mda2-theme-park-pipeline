# Theme Park Congestion Pipeline

MDA II group project, IE University. Deadline: 24 January 2027 (internal: 14 January).

## Project description

We help the operations team of Disneyland Paris see which rides are congested now, which are down, which will be congested in 30 minutes, by ride and by park zone. Public waiting times from the [ThemeParks.wiki API](https://api.themeparks.wiki/docs/v1/) flow every minute through NiFi, Kafka, Spark (Structured Streaming, ML and GraphFrames) and ClickHouse into a Grafana dashboard, in the OSBDET virtual machine, with ClickHouse next to it on the same laptop.

![Pipeline](docs/img/architecture.png)

## Documents

| Document | What it answers |
| --- | --- |
| [Specification](docs/spec.md) | What we build and why, business questions, Definition of Done |
| [Architecture](docs/architecture.md) | How the pieces fit, one paragraph per stage |
| [Plan](docs/plan.md) | Roles, timeline and gates, ticket list |
| [Runbook](docs/runbook.md) | What we did in each ticket and how to repeat it |
| [Video scripts](docs/recording-script.md) | Script cards, individual video and team video |
| [Contracts](docs/contracts/) | Data formats shared between components |
| [Sample data](fixtures/README.md) | Real API samples to build and test each ticket |

## How to take a ticket

1. Open the [Project board](https://github.com/users/juliomejia97/projects/3) and pick a ticket in **Todo** from the view of your [role](docs/plan.md#roles). If the issue shows "Blocked", it needs another ticket first.
2. Assign it to yourself and move it to **In progress**.
3. Create a branch from `main`: `<ticket-id>-short-name`, for example `a1-nifi-live-flow`.
4. Build it using the [contracts](docs/contracts/) and the [sample data](fixtures/).
5. Open a pull request that says `Closes #<issue number>`, with evidence (screenshot or output). Add your entry to the [runbook](docs/runbook.md). Move the ticket to **Review**.
6. A teammate reviews and approves. Merge into `main`; the ticket moves to **Done**.

`main` is protected: every change goes through a pull request with one approval. Never commit the API key; put it in `.env` (see `.env.example`).

## How to run the project

> To be completed as tickets are merged.

1. **Start OSBDET** and its services: _placeholder, ticket S3_.
2. **Set the API key:** copy `.env.example` to `.env` and paste the key.
3. **Create the ClickHouse tables** (ticket B0, on the laptop, with Docker running). What each table holds: [contract](docs/contracts/clickhouse.md).
   1. In `.env`, set `CLICKHOUSE_PASSWORD` to a password of your choice, without spaces, quotes or `$`.
   2. From the repo folder, start ClickHouse and wait about 10 seconds. Use the same terminal for the next points:
      ```bash
      source .env
      docker run -d --name clickhouse -p 8123:8123 -v clickhouse_data:/var/lib/clickhouse -e CLICKHOUSE_DEFAULT_ACCESS_MANAGEMENT=1 -e CLICKHOUSE_PASSWORD="$CLICKHOUSE_PASSWORD" clickhouse/clickhouse-server:25.8
      ```
   3. Create the tables, the views and the user that Spark and Grafana use:
      ```bash
      docker exec -i clickhouse clickhouse-client --multiquery < sql/01_tables.sql
      docker exec -i clickhouse clickhouse-client --multiquery < sql/02_views.sql
      docker exec clickhouse clickhouse-client --multiquery -q "CREATE USER pipeline IDENTIFIED BY '$CLICKHOUSE_PASSWORD' SETTINGS deduplicate_blocks_in_dependent_materialized_views = 1; GRANT SELECT, INSERT ON themepark.* TO pipeline;"
      ```
   4. Check that there are 11 names (5 tables, 1 materialized view and 5 views):
      ```bash
      docker exec clickhouse clickhouse-client -q "SHOW TABLES FROM themepark"
      ```
   5. Optional: add the sample rows and see each answer. Big Thunder Mountain appears as congested and Buzz Lightyear as down.
      ```bash
      docker exec -i clickhouse clickhouse-client --multiquery --format PrettyCompact < sql/03_sample_rows.sql
      ```
   6. To start again from zero, delete everything with `docker rm -f clickhouse && docker volume rm clickhouse_data`, then repeat from point 2.
4. **Start ingestion:** import the NiFi flows from [nifi/](nifi/).
   - **History and opening hours** (ticket A2): import [nifi/themepark_daily_history.json](nifi/themepark_daily_history.json) as a new Process Group. Keys are never exported, so after importing:
     1. Create the `themepark` bucket in MinIO, if it does not exist.
     2. In **Controller Services**, fill in the MinIO keys in `MiniO Credentials` and enable it.
     3. In `Get History`, add the property `x-api-key` with your own API key, with **Sensitive Value** set to **Yes**.
     4. Keep `Backfill 30 Days History` and `Backfill Schedule` **disabled**. They only download the past: to use one, update its list, enable it, use **Run Once** and disable it again.
     5. Start the Process Group. Once a day, for both parks, it saves yesterday's history (`raw/history/`) and updates this month's opening hours (`raw/schedule/`, one file per month).
   - **Live data to Kafka** (tickets S1, A1): import [nifi/themepark_live.json](nifi/themepark_live.json) as a new Process Group. MinIO and Kafka must be running. Keys are never exported, so after importing:
     1. Create the `themepark` bucket in MinIO, if it does not exist.
     2. In **Controller Services**, fill in the MinIO keys in `MiniO Credentials`. Then enable it and `Kafka Connection`.
     3. Start the Process Group. Every minute, for both parks, it saves the full answer in MinIO (`raw/live/`) and sends one message per ride to the Kafka topic `themepark.live`. Shows and restaurants stay only in MinIO.
     4. Check the messages in a terminal in OSBDET (Ctrl+C to stop):
        ```
        /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic themepark.live
        ```
     5. Stop the Process Group when you finish. After a restart of the virtual machine, start the services again and check that the flow is running.
5. **Prepare history and train the model:** run the notebooks in [notebooks/](notebooks/). _Tickets C1 to C4_.
6. **Start the streaming job:** _tickets B3, B4, C5_.
7. **Open the dashboard:** import [grafana/](grafana/). _Tickets D3, D4_.
8. **Demo without a live park:** replay a recorded day. _Ticket B1, E3_.

## Repository layout

```
docs/            specification, architecture, plan, contracts
fixtures/        small real samples for building and testing
data/backfill/   downloaded API history (training data)
data/live/       live recordings, one file per park and minute
nifi/            NiFi flow exports
notebooks/       Spark notebooks (history, model, streaming, graph)
scripts/         helper scripts (recorder, replay)
sql/             database scripts
grafana/         dashboard exports
deliverables/    slides, roles PDF
```
