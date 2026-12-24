# Theme Park Congestion Pipeline

MDA II group project, IE University. Deadline: 24 January 2027 (internal: 15 January).

## Project description

We help the operations team of Disneyland Paris see which rides are congested now, which are down, which will be congested in 30 minutes, and where visitors go when a ride breaks down. Public waiting times from the [ThemeParks.wiki API](https://api.themeparks.wiki/docs/v1/) flow every minute through NiFi, Kafka, Spark (Structured Streaming, ML and GraphFrames) and ClickHouse into a Grafana dashboard, all in the OSBDET virtual machine.

![Pipeline](docs/img/architecture.png)

## Documents

| Document | What it answers |
| --- | --- |
| [Specification](docs/spec.md) | What we build and why, business questions, Definition of Done |
| [Architecture](docs/architecture.md) | How the pieces fit, one paragraph per stage |
| [Plan](docs/plan.md) | Timeline, workstreams, ticket list |
| [Contracts](docs/contracts/) | Data formats shared between components |
| [Sample data](fixtures/README.md) | Real API samples to build and test each ticket |

## How to take a ticket

1. Open the [Project board](https://github.com/users/juliomejia97/projects) and pick a ticket in **Todo** from your workstream. If the issue shows "Blocked", it needs another ticket first.
2. Assign it to yourself and move it to **In progress**.
3. Create a branch from `main`: `<ticket-id>-short-name`, for example `a1-nifi-live-flow`.
4. Build it using the [contracts](docs/contracts/) and the [sample data](fixtures/).
5. Open a pull request that says `Closes #<issue number>`, with evidence (screenshot or output). Move the ticket to **Review**.
6. A teammate reviews and approves. Merge into `main`; the ticket moves to **Done**.

`main` is protected: every change goes through a pull request with one approval. Never commit the API key; put it in `.env` (see `.env.example`).

## How to run the project

> To be completed as tickets are merged.

1. **Start OSBDET** and its services: _placeholder, ticket S3_.
2. **Set the API key:** copy `.env.example` to `.env` and paste the key.
3. **Create the ClickHouse tables:** run [docs/contracts/clickhouse-tables.sql](docs/contracts/clickhouse-tables.sql). _Exact command: ticket B2_.
4. **Start ingestion:** import the NiFi flows from [nifi/](nifi/). _Tickets A1, A2_.
5. **Prepare history and train the model:** run the notebooks in [notebooks/](notebooks/). _Tickets C1 to C4_.
6. **Start the streaming job:** _tickets B3, B4, C5_.
7. **Open the dashboard:** import [grafana/](grafana/). _Tickets D2, D3_.
8. **Demo without a live park:** replay a recorded day. _Ticket B1, E3_.

## Repository layout

```
docs/            specification, architecture, plan, contracts
fixtures/        small real samples for building and testing
data/backfill/   downloaded API history (training data)
nifi/            NiFi flow exports
notebooks/       Spark notebooks (history, model, streaming, graph)
scripts/         helper scripts (recorder, replay)
sql/             database scripts
grafana/         dashboard exports
deliverables/    slides, roles PDF
```
