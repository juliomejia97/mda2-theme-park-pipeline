# Contract: ride map

Owner: workstream D (ticket A3). Readers: streaming (zone view) and graph.

File: [fixtures/rides_zones.csv](../../fixtures/rides_zones.csv), copied to MinIO `reference/rides_zones.csv`.

| Column | Type | Meaning |
| --- | --- | --- |
| `park_id` | string | park UUID from the API |
| `park_slug` | string | `disneyland-park` or `adventure-world` |
| `ride_id` | string | ride UUID from the API |
| `ride_name` | string | name from the API |
| `zone` | string | land of the park (for example `Fantasyland`), filled by hand from the official park map |
| `latitude` | double | from the API `/children` |
| `longitude` | double | from the API `/children` |

The file already lists all 51 rides of both parks with coordinates. The `zone` column is empty until ticket A3 fills it.
