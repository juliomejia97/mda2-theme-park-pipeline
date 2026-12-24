# Plan

We finish on **Friday 15 January**. The official deadline is **24 January 2027** (Blackboard), so we keep a week of margin. Tickets come from [spec.md](spec.md); each one is an issue in the GitHub Project.

## Urgent: collect data now

Without a key the API keeps only the last days of history. Every day we wait, the oldest day is gone. Tickets **S1** (start recording live data) and **S2** (download 30 days with a free key) go first and depend on nothing.

## Timeline

| Dates | Stage | Check-in |
| --- | --- | --- |
| 23–24 Dec | Data collection starts, contracts reviewed (S1, S2, C0) | |
| 26–30 Dec | Ingestion, environment check, ClickHouse design, graph and zones, replay tool | 30 Dec |
| 28 Dec – 4 Jan | History preparation, baseline, streaming windows | 4 Jan |
| 4–8 Jan | Flags, forecast model, graph, dashboard, alerts | 8 Jan: **no new features after this** |
| 9–12 Jan | End-to-end test, restart test, demo replay | |
| 11–15 Jan | Slides, videos, roles PDF, final notebook | 15 Jan: submit |

Holidays (24–26 Dec, 31 Dec – 1 Jan, 6 Jan) are kept light.

## Workstreams

| Workstream | What | Owner |
| --- | --- | --- |
| A. Ingestion and storage | NiFi, Kafka, MinIO | to assign |
| B. Streaming and serving | Spark Structured Streaming, ClickHouse, integration tests | to assign |
| C. History and forecast | Spark ML | to assign |
| D. Graph and dashboard | GraphFrames, zones, Grafana | to assign |
| R. Report | Slides, videos, roles PDF | everyone, one coordinator |

## Tickets

Each ticket is an issue on the [Project board](https://github.com/users/juliomejia97/projects/3) ([all issues](https://github.com/juliomejia97/mda2-theme-park-pipeline/issues)). "Needs" lists the tickets that must be merged first; on GitHub they show as "blocked by". Almost every ticket only needs C0: it uses the [contracts](contracts/) and [sample data](../fixtures/), not the work of another ticket. Tickets that write to or read from ClickHouse also need **B0**, which designs the tables ([clickhouse.md](contracts/clickhouse.md)); until then they build their logic with the sample data.

| ID | Ticket | WS | Needs | Due |
| --- | --- | --- | --- | --- |
| C0 | Review and approve contracts and sample data | all | none | 24 Dec |
| S1 | Get a free API key and start recording live data to MinIO | A | none | 24 Dec |
| S2 | Download 30 days of history and opening hours for both parks | A | none | 24 Dec |
| S3 | Check that all services run together in OSBDET (ClickHouse included) | B | none | 27 Dec |
| B0 | Design the ClickHouse tables and what Spark or ClickHouse computes | B | S3 | 29 Dec |
| A1 | NiFi flow: live data every minute, one message per ride, to Kafka | A | C0 | 30 Dec |
| A2 | NiFi flow: history and opening hours into MinIO | A | C0 | 30 Dec |
| B1 | Replay tool: send a recorded day into Kafka at a chosen speed | B | C0 | 30 Dec |
| B2 | First write from Spark to ClickHouse | B | C0, B0 | 30 Dec |
| B3 | Streaming job: 5-minute averages per ride, updated every minute | B | C0, B0 | 4 Jan |
| B4 | Streaming flags: congestion, spikes and downtime with duration | B | C0, B0 | 6 Jan |
| C1 | Turn history into one row per ride per minute (opening hours only) | C | C0 | 2 Jan |
| C2 | Normal level per ride and hour (90th percentile) | C | C0, B0 | 3 Jan |
| C3 | Simple-guess baseline error (wait in 30 min = wait now) | C | C0 | 3 Jan |
| C4 | Train and save the 30-minute forecast model (add neighbours' average wait once D1 is merged) | C | C0 | 8 Jan |
| C5 | Use the saved model in the streaming job | C+B | B0, B3, C4 | 8 Jan |
| D1 | Nearby rides graph and park zones (fills the `zone` column) | D | C0 | 30 Dec |
| D2 | Downtime context: neighbours' waits before and during a ride's downtime | D | C0, B0 | 8 Jan |
| D3 | Grafana dashboard: one panel per business question | D | C0, B0 | 6 Jan |
| D4 | Grafana alerts for spikes and downtime | D | C0, B0 | 8 Jan |
| E1 | Full park day end to end, measure dashboard delay | B | B3, B4, C5, D3 | 10 Jan |
| E2 | Stop and restart the streaming job, check it recovers | B | B3 | 11 Jan |
| E3 | Demo: replay a recorded day through the whole pipeline | B | B1, E1 | 12 Jan |
| R1 | Slide deck (PDF) | all | none | 14 Jan |
| R2 | Team video, 10 minutes maximum, all cameras on | all | R1 | 15 Jan |
| R3 | Individual videos and 1-page roles PDF | each | none | 15 Jan |
| R4 | Final notebook | C | E1 | 14 Jan |

## If we fall behind

Cut in this order: tree model (keep linear regression), neighbours' wait in the model, downtime context (D2). Zones stay: the dashboard needs them.
