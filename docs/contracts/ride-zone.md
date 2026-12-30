# Contract: ride map

Owner: Dashboard and story (ticket D1). Readers: streaming (zone view), forecast and downtime context.

File: [fixtures/rides_zones.csv](../../fixtures/rides_zones.csv), copied to MinIO `reference/rides_zones.csv`.

| Column | Type | Meaning |
| --- | --- | --- |
| `park_id` | string | park UUID from the API |
| `park_slug` | string | `disneyland-park` or `adventure-world` |
| `ride_id` | string | ride UUID from the API |
| `ride_name` | string | name from the API |
| `zone` | string | official land of the ride (for example `Fantasyland`): suggested by the graph (label propagation), then checked against the park map; 15 of 51 rides corrected by hand |
| `latitude` | double | from the API `/children` |
| `longitude` | double | from the API `/children` |

The file already lists all 51 rides of both parks with coordinates. Ticket D1 filled the `zone` column for all 51 rides. A new ride needs its zone added by hand.
