# Contract: nearby rides graph

Owner: workstream D (ticket D1).

- **Nodes (vertices):** one per ride, from [ride-zone.md](ride-zone.md). Columns: `id` (= `ride_id`), `ride_name`, `park_slug`, `zone`, `latitude`, `longitude`.
- **Edges:** one per pair of rides in the same park closer than `MAX_DISTANCE_M`, stored in both directions. Columns: `src`, `dst`, `distance_m` (straight-line distance from coordinates).
- **`MAX_DISTANCE_M`:** starts at 150 m; ticket D1 picks the final value so that most rides have 2 to 5 neighbours, and writes it here.
- **Output:** table `themepark.ride_spillover` in [clickhouse-tables.sql](clickhouse-tables.sql): for each downtime of a ride, the average wait of each neighbour in the 30 minutes before and during the downtime.
