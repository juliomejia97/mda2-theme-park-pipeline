Cards for the videos, written with the [template](../recording-script.md#script-card).

## D1

- **Ticket:** D1, graph and zones
- **Why the business cares:** A manager sends staff to a zone, not to a row in a table.
- **I say:** The data tells us where each ride is, but not which zone it belongs to. We used a graph to connect rides closer than 130 metres. The graph suggested the groups, and we checked them with the park map. We corrected 15 of the 51 rides, because being close is not the same as being in the same zone. When a ride stops, the graph also shows which nearby queues to watch.
- **I show:** the graph image, `docs/img/d1-graph-zones.png`, then the zones table in the notebook
- **I run:** nothing, the notebook already has the results
- **Expected result:** 51 rides in 10 zones, 121 pairs of nearby rides
- **Seconds:** 35
- **If it fails, I show:** `docs/img/d1-graph-zones.png`

## D3

- **Ticket:** D3, dashboard
- **Why the business cares:** A manager has seconds, not minutes, to decide where to send people.
- **I say:** This is what the manager sees. The cards at the top say how big the problem is: how many rides are congested, how many are down, and how many will be congested in 30 minutes. Below, each table answers one question. We do not show the longest queue first. We show the ride that is furthest above its own normal level, because 35 minutes can be a problem for one ride and a normal day for another. Then the zones say where to send staff.
- **I show:** the dashboard "Where to act now", from top to bottom
- **I run:** nothing, the dashboard refreshes every minute
- **Expected result:** to complete with the demo day
- **Seconds:** 45
- **If it fails, I show:** `docs/img/d3-dashboard.png`
