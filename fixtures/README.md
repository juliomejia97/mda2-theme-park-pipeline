# Sample data

Real data from the ThemeParks.wiki API, for building and testing tickets before the previous component exists. Only public API data; no keys, no personal data.

| File | What | Contract |
| --- | --- | --- |
| [kafka/live_messages_sample.jsonl](kafka/live_messages_sample.jsonl) | 38 Kafka messages: Disneyland Park at 14:00 UTC on 21 Dec 2026 (33 rides operating), rebuilt from history | [kafka-live-message.md](../docs/contracts/kafka-live-message.md) |
| [live/](live/) | Raw `/live` answers for both parks, taken at 22:29 UTC on 23 Dec 2026 (parks closed: shows the CLOSED case) | [minio-layout.md](../docs/contracts/minio-layout.md) |
| [*_schedule.json](.) | Raw `/schedule` answers (opening hours, next 30 days) | [minio-layout.md](../docs/contracts/minio-layout.md) |
| [rides_zones.csv](rides_zones.csv) | 51 rides of both parks with coordinates; `zone` to fill in ticket A3 | [ride-zone.md](../docs/contracts/ride-zone.md) |
| [../data/backfill/history/](../data/backfill/history/) | Raw `/history` answers, one gzipped file per park per day, from 18 Dec 2026 | [minio-layout.md](../docs/contracts/minio-layout.md) |

History is a log of changes, not one row per minute: each ride lists only the moments its status or wait changed. Ticket C1 turns it into one row per minute.

Daytime raw `/live` samples will come from the recorder (ticket S1).
