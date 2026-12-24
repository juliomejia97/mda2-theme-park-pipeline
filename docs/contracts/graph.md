# Contract: nearby rides graph

Owner: workstream D (tickets D1, D2). Uses only data from the API: ride coordinates.

- **Nodes (vertices):** one per ride, from [ride-zone.md](ride-zone.md). Columns: `id` (= `ride_id`), `ride_name`, `park_slug`, `latitude`, `longitude`.
- **Edges:** one per pair of rides in the same park closer than `MAX_DISTANCE_M`, stored in both directions. Columns: `src`, `dst`, `distance_m` (straight-line distance from coordinates).
- **`MAX_DISTANCE_M`:** between 120 and 150 m. Ticket D1 picks the final value so that the groups look like the park's lands on the official map, and writes it here.
- **Zones (D1):** `labelPropagation(maxIter=5)` (lab 3.1) gives one group per zone. D1 names each group from the park map, merges or splits a group by hand where it clearly differs from the map, and writes the result to the `zone` column of [rides_zones.csv](../../fixtures/rides_zones.csv).
- **Why not `connectedComponents()`:** the lands touch each other, so at 150 m all 38 rides of Disneyland Park form one single component.
- **Quick check done on 23 Dec 2026** (plain Python, same rule as GraphFrames label propagation, 150 m): Disneyland Park splits into 5 groups. Discoveryland (8 rides) and Main Street (4) come out as on the map; Frontierland splits in two; Fantasyland and Adventureland come out together (20 rides) and need a manual split or a lower distance.
- **Neighbours' wait (C4):** for each ride and minute, the average standby wait of its neighbours (rides joined by an edge).
- **Downtime context (D2):** table `themepark.ride_spillover` in [clickhouse-tables.sql](clickhouse-tables.sql): for each downtime of a ride, the average wait of each neighbour in the 30 minutes before and during the downtime.
