# Script cards: Platform

Cards for the videos, written with the [template](../recording-script.md#script-card).

## B0

- **Ticket:** B0, ClickHouse tables
- **Why the business cares:** The manager needs one answer for each question: what is congested, what is down and what comes next.
- **I say:** Spark cleans each reading and adds the zone of the ride. ClickHouse then calculates the average wait in blocks of five minutes, and compares it with the normal level for that hour. Grafana only reads the result, so the manager never sees repeated rows.
- **I show:** the list of tables, then the `ride_now` result
- **I run:** the commands in steps 3 and 4 of `docs/setup-osbdet.md`
- **Expected result:** 11 names. Big Thunder Mountain appears as congested and Buzz Lightyear as down
- **Seconds:** 30
- **If it fails, I show:** the output in pull request #48
