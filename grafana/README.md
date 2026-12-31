# Grafana

Dashboard and alert exports (JSON). Tickets D3, D4.

## Where to act now (D3)

File: [`where-to-act-now.json`](where-to-act-now.json). Built with Grafana 12.3.1 and the ClickHouse plugin 4.26.0.

**Before you import it:** finish steps 1 to 6 of the [setup guide](../docs/setup-osbdet.md).

1. In Grafana, open **Dashboards**, then **New**, then **Import**.
2. Upload `where-to-act-now.json`.
3. In **ClickHouse themepark**, choose your ClickHouse data source.
4. Click **Import**.

**Expected with the sample rows:** three yellow cards with a 1, Big Thunder Mountain congested (60 / 45) and Buzz Lightyear out of service.

| Panel | Reads | Question |
| --- | --- | --- |
| Congested now, Which rides need help now? | `ride_now` | 1 |
| Where should we send staff? | `zone_now` | 1 |
| Down now, What is out of service? | `downtimes` | 2 |
| In 30 minutes, What will be congested next? | `forecast_now` | 3 |
| Ride availability today, Data as of | `ride_readings` | context |
| Queues now: all rides | `ride_now` | context |

**Colors**

- **Cards:** gray is 0 rides, yellow is 1, orange is 2, red is 3 or more.
- **Bars:** red is above normal now, orange is the forecast, blue is the size of the queue.
- **Provisional limits:** the color limits of the cards, of the minutes down (15 and 30) and of the availability (90% and 97%). We review them with a full day of real data.

If you change the dashboard, export it again with the option to share it externally and replace the file.
