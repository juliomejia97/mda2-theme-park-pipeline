# Plan

We submit on **Thursday 14 January**. The official deadline is **24 January 2027** (Blackboard), so we keep ten days of margin. Tickets come from [spec.md](spec.md); each one is an issue in the GitHub Project.

## Roles

Each ticket has one role, and each role has one owner. Everyone presents the whole pipeline in the individual video, so all five need to understand all of it.

| Role | Owner | What | Busiest days |
| --- | --- | --- | --- |
| Data | [@raissabmpimentel](https://github.com/raissabmpimentel) | Collect the park data, freeze it and replay it | 26–30 Dec, 3–4 Jan, 8–9 Jan |
| Streaming | [@gerardfernandezdepaco](https://github.com/gerardfernandezdepaco) | Live job: clean readings, flags and forecasts | 6–10 Jan |
| Forecast | [@BarbaraZV](https://github.com/BarbaraZV) | Learn what is normal and predict the next 30 minutes | 3–7 Jan, 10–11 Jan |
| Dashboard and story | [@fernandosoto71984-gif](https://github.com/fernandosoto71984-gif) | Business story, zones, dashboard, slides and team video | 26–27 Dec, 3–8 Jan, 12–13 Jan |
| Platform (anchor) | [@juliomejia97](https://github.com/juliomejia97) | Repo, ClickHouse, full tests, and help when someone is blocked | 26–30 Dec, 9–12 Jan |

## Timeline and gates

The next stage starts when all five say yes to the gate.

| Dates | Stage | Gate: each person can say |
| --- | --- | --- |
| 26–27 Dec | Business problem, contracts, data collection, repo and services | **G1, 27 Dec:** I accept the plan and my role is on the board |
| 28–30 Dec | Ingestion, ClickHouse, graph and zones | **G2, 30 Dec:** my laptop runs every service together and reaches ClickHouse |
| 3–8 Jan | Frozen training data, streaming, normal levels, forecast, dashboard, alerts | **G3, 8 Jan:** my tickets are merged and I reviewed a teammate's. **No new features after this** |
| 9–12 Jan | Full test, restart test, demo replay, notebook, slides | **G4, 12 Jan:** I ran everything from the README and my numbers match |
| 12–14 Jan | Individual videos, team video, submission | **G5, 14 Jan:** I approve the final files |

No work on 24–25 December or from 31 December to 2 January.

## Two data freezes

Everyone works on the same files, so everyone gets the same numbers.

- **Training data (F1, 3 Jan):** we pick the training and test dates, copy the files once and publish their checksums.
- **Demo day (F2, 9 Jan):** we record **8 January** in full and freeze it. The model never sees it. Record it on two computers, in case one stops.

## Tickets

Each ticket is an issue on the [Project board](https://github.com/users/juliomejia97/projects/3) ([all issues](https://github.com/juliomejia97/mda2-theme-park-pipeline/issues)). The board has one view per role, with the tickets of that role and the ones for everyone.

"Needs" lists the tickets that must be merged first; on GitHub they show as "blocked by". While you wait, build your logic with the [contracts](contracts/) and the [sample data](../fixtures/).

| ID | Ticket | Role | Needs | Dates |
| --- | --- | --- | --- | --- |
| R0 | Business problem and story, agreed by the team | Dashboard and story | none | 26 Dec – 27 Dec |
| C0 | Review and approve contracts and sample data | Everyone | none | 26 Dec – 27 Dec |
| S1 | Get a free API key and start recording live data to MinIO | Data | none | 26 Dec – 27 Dec |
| S2 | Download 30 days of history and opening hours for both parks | Data | none | 26 Dec – 27 Dec |
| S5 | Make the GitHub repo work for all five | Platform | none | 26 Dec – 27 Dec |
| S3 | Check that all services run together in OSBDET | Platform | none | 26 Dec – 27 Dec |
| S6 | Connect the virtual machine to ClickHouse | Platform | S3 | 28 Dec |
| B0 | Design the ClickHouse tables and what Spark or ClickHouse computes | Platform | S3, S6 | 29 Dec |
| B2 | First write from Spark to ClickHouse | Platform | C0, B0 | 30 Dec |
| A1 | NiFi flow: live data every minute, one message per ride, to Kafka | Data | C0 | 28 Dec – 30 Dec |
| A2 | NiFi flow: history and opening hours into MinIO | Data | C0 | 28 Dec – 30 Dec |
| D1 | Nearby rides graph and park zones (fills the `zone` column) | Dashboard and story | C0 | 28 Dec – 30 Dec |
| F1 | Freeze the training data | Data | S2 | 3 Jan |
| C1 | Turn history into one row per ride per minute (opening hours only) | Forecast | C0 | 28 Dec – 3 Jan |
| B1 | Replay tool: send a recorded day into Kafka at a chosen speed | Data | C0, A1 | 3 Jan – 4 Jan |
| S4 | Write the setup guide | Platform | S3, B2 | 3 Jan – 4 Jan |
| B3 | Streaming job: one clean row per ride and minute, written to ClickHouse | Streaming | C0, B0, D1 | 28 Dec – 4 Jan |
| C2 | Normal level per ride and hour (90th percentile) | Forecast | C0, B0, C1 | 4 Jan – 5 Jan |
| C3 | Simple-guess baseline error (wait in 30 min = wait now) | Forecast | C0, C1 | 4 Jan – 5 Jan |
| D3 | Grafana dashboard: one panel per business question | Dashboard and story | C0, B0, D1 | 3 Jan – 6 Jan |
| C4 | Train and save the 30-minute forecast model (add neighbours' average wait once D1 is merged) | Forecast | C0, C1, C3 | 6 Jan – 7 Jan |
| D2 | Downtime context: neighbours' waits before and during a ride's downtime | Data | C0, B0, C1, D1 | 4 Jan – 7 Jan |
| B4 | Check and tune the flags in ClickHouse: congestion, spikes and downtime | Streaming | C0, B0, B3, C2 | 6 Jan – 7 Jan |
| C5 | Use the saved model in the streaming job | Streaming | B0, B3, C4 | 7 Jan – 8 Jan |
| D4 | Grafana alerts for spikes and downtime | Dashboard and story | C0, B0, D3 | 7 Jan – 8 Jan |
| V1 | 3D opening for the team video | Dashboard and story | R0 | 6 Jan – 8 Jan |
| F2 | Freeze the demo day, 8 January | Data | S1 | 9 Jan |
| E1 | Full park day end to end, measure dashboard delay | Platform | B3, B4, C5, D3 | 9 Jan – 10 Jan |
| E2 | Stop and restart the streaming job, check it recovers | Streaming | B3 | 9 Jan – 10 Jan |
| R4 | Final notebook | Forecast | R0, E1 | 10 Jan – 11 Jan |
| E3 | Demo: replay the demo day and publish the expected results | Platform | B1, E1, F2 | 11 Jan |
| E4 | Run everything on your own laptop and compare | Everyone | E3, R4, S4 | 12 Jan |
| R1 | Slide deck (PDF) | Dashboard and story | R0 | 3 Jan – 12 Jan |
| R5 | One-page roles PDF | Platform | none | 12 Jan |
| R2 | Team video, 10 minutes maximum, all cameras on | Dashboard and story | R1, V1, E4 | 13 Jan |
| R3 | Individual videos | Everyone | E4 | 12 Jan – 13 Jan |

## Five steps for every ticket

1. **Do it** on sample or frozen data.
2. **Keep proof:** the screenshot or output the ticket asks for.
3. **Document it** the same day in the [runbook](runbook.md).
4. **Write one script card** while you remember it ([template](recording-script.md#script-card)).
5. **Get it checked** by a teammate who repeats it.

## If we fall behind

Cut in this order: tree model (keep linear regression), neighbours' wait in the model, downtime context (D2). Zones stay: the dashboard needs them.
