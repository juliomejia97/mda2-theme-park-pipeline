# Theme Park Congestion Pipeline: Specification

Team MDA II · Last updated 2026-12-27 · Status: agreed, in implementation

This is the single design the team implements. Tickets in [plan.md](plan.md) come from this document.

## TL;DR

We build a pipeline that tells the operations team of Disneyland Paris which rides are congested now, which are down, and which will be congested in 30 minutes, by ride and by park zone. It reads public waiting times from the [ThemeParks.wiki API](https://api.themeparks.wiki/docs/v1/) every minute and shows the answers on one Grafana dashboard. It uses the tools from class: NiFi, Kafka, MinIO, Spark Structured Streaming, Spark ML, GraphFrames, ClickHouse and Grafana. Everything runs inside the OSBDET virtual machine.

## Problem

Park operations teams react to long queues and ride breakdowns after the queues have already grown. Waiting times exist for every ride, but they arrive as a stream of separate snapshots. Nobody turns them into a simple view of where the park is filling up, which rides are down, or what the next half hour looks like.

The problem belongs to two people: the park operations manager and the person responsible for each ride. Example: Between 27 November and 25 December 2026, Big Thunder Mountain was available 89.3% of the time, with 41 stops and almost 40 hours down (preliminary).

## Business questions

The project succeeds when an operations manager can answer these from one dashboard, with data less than 2 minutes old:

1. Which rides and park zones are congested now, compared with their normal level for that hour?
2. Which rides are down or closed, and for how long?
3. Which rides will cross their congestion level in the next 30 minutes?

Success criteria:

- The dashboard shows new data within 2 minutes of our pipeline receiving it.
- Alerts for sudden queue increases and ride downtime appear without anyone running a query.
- The 30-minute forecast is more accurate than the simple guess "the wait in 30 minutes equals the wait now", measured in minutes of error on days the model never saw.
### Business Context and Indicators per ride

| Indicator | Formula | Available now? | Big Thunder Mountain (preliminary) |
| --- | --- | --- | --- |
| Availability | minutes operating ÷ (minutes operating + minutes down) × 100, during opening hours | Yes | 89.3% (27 Nov to 25 Dec) |
| Queue pressure | minutes with a wait above its normal level ÷ minutes operating with a posted wait × 100 | Yes | 31% (19 to 25 Dec) |
| Satisfaction | positive answers ÷ all answers × 100 | No, phase 2 | No data |

The normal level is the 90th percentile of the ride's wait for that hour, taken here from the 22 days before 19 December. The wait is the one posted by the park, an estimate in steps of 5 minutes.

### Decisions it supports

- **With 30 minutes of warning:** guide visitors to rides that are close, similar and have shorter queues.
- **When a ride goes down:** offer the visitors affected a limited number of passes to skip the line at another ride.
- **Every week:** plan preventive maintenance first for rides with more operating hours and more stops.

### Phase 2 (proposal, not built in this project)

A visitor app with push notifications, free ride photos, coupons for partner parks and a short rating that gives the satisfaction indicator.

## Definitions

| Term | Meaning |
| --- | --- |
| Parks | Disneyland Park and Disney Adventure World (Disneyland Paris). Same time zone as us, so live data flows while we work. |
| Congested ride | Its average standby wait in the current 5-minute block is above its own 90th percentile for that hour of the day, and is at least 15 minutes. Without the minimum, a change from 5 to 10 minutes would count as congestion. |
| Zone | Group of rides close to each other, found by the graph from the API coordinates (see below). Named by hand from the park map. |
| Congested zone | Share of the zone's operating rides that are congested. |
| Down | Status `DOWN` during park opening hours. `CLOSED` and `REFURBISHMENT` are reported separately. A ride closed at night is not an incident. |
| Spike | A sudden increase of the standby wait within one 5-minute block (threshold set in ticket B4). |
| Data age | Time from our ingestion to the dashboard. The API caches its data for 60 seconds, so we do not control the age at the source. |

## Proposed solution

The pipeline follows the five stages from class. See [architecture.md](architecture.md) for the diagram and one paragraph per stage.

1. **Sources.** ThemeParks.wiki REST API: live waits and status, park hours, and history.
2. **Ingestion.** NiFi asks the API for live data every minute and sends one message per ride to Kafka. A second flow saves history and park hours to MinIO.
3. **Storage.** Kafka holds the live stream. MinIO holds raw files, history and the trained model.
4. **Processing.**
    - Spark Structured Streaming cleans the live messages, keeps only rides and adds the zone. ClickHouse then computes the 5-minute averages, updated every minute, and flags congestion, spikes and downtime.
    - Spark ML learns from history to forecast each ride's wait 30 minutes ahead. The streaming job loads the saved model and scores every update.
    - GraphFrames links rides that are close to each other, using only the coordinates the API gives. The graph has three uses:
        - **Zones (question 1):** groups of connected rides become the park zones for the dashboard.
        - **Forecast (question 3):** the average wait of a ride's neighbours is an optional input of the model. C4 adds it only if it lowers the error.
        - **Downtime context (question 2):** how the waits of neighbouring rides change when a ride goes down.
5. **Serving.** Results go to ClickHouse. Grafana reads ClickHouse and shows one panel per business question, plus alerts.

### Data we have

- **History:** the API keeps 7 days without a key (in practice 6 full days were available) and 30 days with a free key. The repo already holds the days we could download in [`data/backfill/`](../data/backfill/). Ticket S2 extends it to 30 days with the key.
- **Our own recording:** from ticket S1 on, we save every live response, which gives us a recorded day for the demo. The training data is frozen on 3 January (F1) and the demo day, 8 January, on 9 January (F2), so everyone gets the same numbers.
- **Ride map:** the API gives coordinates for all 51 rides of the two parks, but no zone. The graph groups them into zones ([`fixtures/rides_zones.csv`](../fixtures/rides_zones.csv)).

### How we work in parallel

Every component talks to the others through fixed **contracts** in [`docs/contracts/`](contracts/): the message format in Kafka, the folders in MinIO and the ride map. The ClickHouse tables are in [their own contract](contracts/clickhouse.md). Real sample data in [`fixtures/`](../fixtures/) follows those contracts. Each ticket can be built and checked with the samples, without waiting for the component before it.

### Out of scope

- Visitor headcount: the API gives waiting times, not people counts.
- OpenStreetMap or any other map source: the graph uses only the API coordinates and straight-line distance.
- The WebSocket feed: it needs a key, and polling every minute is enough.
- Commercial use or re-publishing the API data.

## Definition of Done

**A ticket is done when:**

1. Its "Done when" conditions are met, with evidence in the pull request (screenshot, output or query result).
2. It works with the sample data in `fixtures/`, and with real data if it touches live data.
3. It follows the contracts. Changing a contract needs its own pull request, approved by the contract owner and announced to the team.
4. It runs on a teammate's laptop following the steps written in the ticket, notebook or pull request.
5. It is merged into `main` through a pull request reviewed by one teammate. No API key or personal data is committed.
6. It has an entry in the [runbook](runbook.md) and a [script card](recording-script.md#script-card).
7. The assignee wrote it and can explain it (the brief penalises AI acting as a team member).

**The project is done when** (internal date 14 January, official deadline 24 January 2027):

- An operations manager can answer the three business questions from the Grafana screen.
- The pipeline ran end to end for a full park day, and a recorded day can be replayed for the demo.
- All five of us ran it on our own laptop and got the same numbers.
- The deliverables from the brief are submitted: notebook, slide deck (PDF), team video of 10 minutes at most, individual videos, and the 1-page roles PDF.

## Risks

| Risk | What we do |
| --- | --- |
| Christmas crowds differ from the training days, so the model misses | Report errors for holiday and normal days separately |
| Waits change rarely, so the simple guess is hard to beat | Also report the error on periods where the wait changed |
| 30 days are too few for a stable 90th percentile per hour | Pool neighbouring hours |
| A laptop stops and we lose live data | One collector runs on a machine that stays on; history fills gaps a few days later |
| OSBDET cannot run all services together | Checked in ticket S3; train the model separately from the live run |
| ClickHouse does not run in someone's OSBDET | Follow the [setup guide](setup-osbdet.md). If it still fails, fall back to MariaDB, as in lab 8.2, with a new version of the tables |
| We fall behind | Cut in this order: tree model, neighbour-wait input of the model, downtime context. Zones stay. |

## API facts

- [API reference](https://api.themeparks.wiki/docs/v1.yaml): 300 requests per minute; history 7 days without a key, 30 with a free key; history calls limited to 60 per hour without a key and 600 with one; one history call covers one park for one day.
- Live data is cached for 60 seconds. The [terms page](https://www.themeparks.wiki/terms) suggests polling no more than every 5 minutes; one call per park per minute is far below the rate limit, but the two pages differ.
