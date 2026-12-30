# Contract: live message in Kafka

Owner: Data. Reader: Streaming.

- **Topic:** `themepark.live`
- **Message key:** `ride_id`
- **Value:** one JSON object per ride per poll, only for `entityType = ATTRACTION`.
- **Frequency:** one poll per park per minute.

| Field | Type | Example | Source in the API `/v1/entity/{parkId}/live` |
| --- | --- | --- | --- |
| `park_id` | string (UUID) | `dae968d5-630d-4719-8b06-3d107e944401` | `parkId` |
| `park_slug` | string | `disneyland-park` | fixed per park: `disneyland-park`, `adventure-world` |
| `ride_id` | string (UUID) | `252b9b03-f770-4979-b3b2-f4ffecc3894d` | `id` |
| `ride_name` | string | `Alice's Curious Labyrinth` | `name` |
| `status` | string | `OPERATING` | `status`: `OPERATING`, `DOWN`, `CLOSED`, `REFURBISHMENT` |
| `standby_wait_min` | integer or null | `5` | `queue.STANDBY.waitTime` (null when missing) |
| `source_updated_at` | string, ISO 8601 UTC | `2026-12-21T07:44:10Z` | `lastUpdated` |
| `ingested_at` | string, ISO 8601 UTC | `2026-12-21T14:00:05Z` | time NiFi received the response |

Example: [fixtures/kafka/live_messages_sample.jsonl](../../fixtures/kafka/live_messages_sample.jsonl) holds 38 messages: Disneyland Park at 14:00 UTC on 21 December, rebuilt from history.

Rules:

- `ingested_at` is the event time. ClickHouse uses it to group readings in 5-minute blocks. Spark needs no window or watermark.
- A ride with no `queue.STANDBY` sends `standby_wait_min: null`. Never send 0 for a missing value.
