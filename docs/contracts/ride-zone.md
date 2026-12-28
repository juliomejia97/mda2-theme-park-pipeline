# Contract: ride map

Owner: Dashboard and story (ticket D1). Readers: streaming (zone view), forecast and downtime context.

File: [fixtures/rides_zones.csv](../../fixtures/rides_zones.csv), copied to MinIO `reference/rides_zones.csv`.

| Column | Type | Meaning |
| --- | --- | --- |
| `park_id` | string | park UUID from the API |
| `park_slug` | string | `disneyland-park` or `adventure-world` |
| `ride_id` | string | ride UUID from the API |
| `ride_name` | string | name from the API |
| `zone` | string | group of nearby rides found by the graph (label propagation), named by hand from the park map (for example `Fantasyland`) |
| `latitude` | double | from the API `/children` |
| `longitude` | double | from the API `/children` |

The file already lists all 51 rides of both parks with coordinates. The `zone` column is empty until ticket D1 fills it.
