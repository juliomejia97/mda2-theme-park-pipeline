# Runbook

What we did and how to repeat it. Add an entry the same day you finish a ticket, under your role.

```
### Ticket ID and name
What I did (one sentence):
How to repeat it:
Problem and solution:
Evidence:
```

## Data

### S1 Live recording

**What I did (one sentence):** Recorded the live data of both parks in MinIO, one file per park every minute.

**How to repeat it:** Follow "Live data to Kafka" in step 4 of the README. The files are saved in `raw/live/`.

**Problem and solution:** The Mac sleeps after one minute without use, and this could stop the recording. Run `caffeinate -dims` in a terminal and leave it open.

**Evidence:** `data/live/` has the recordings of 26 and 27 December. No minute is missing inside them.

### S2 30 days of history

**What I did (one sentence):** Downloaded 29 full days of history for both parks, plus the opening hours of November and December.

**How to repeat it:** In `ThemePark Daily History`, open `Backfill 30 Days History` and write one line per park and day (`park_slug,park_id,YYYY-MM-DD`). Enable it, use **Run Once** and disable it again.

**Problem and solution:** The 30 days of the free key include today, which is not finished. The team downloaded the 29 full days.

**Evidence:** list of days and file sizes in `data/backfill/README.md`.

### A1 Live data to Kafka

**What I did (one sentence):** Built a NiFi flow that sends one message per ride to Kafka every minute.

**How to repeat it:** Follow "Live data to Kafka" in step 4 of the README.

**Problem and solution:** Sometimes the browser shows "Unable to communicate with NiFi", but NiFi is still running. Reload the page. If the error comes back, run `ssh -N -L 39090:localhost:9090 -p 2222 osbdet@localhost` on the Mac and open `http://localhost:39090/nifi`.

**Evidence:** `nifi/themepark_live.json` and the screenshots in #33.

### A2 Daily history to MinIO

**What I did (one sentence):** Built a NiFi flow that saves yesterday's history and the opening hours of the month, once a day.

**How to repeat it:** Follow "History and opening hours" in step 4 of the README.

**Problem and solution:** `/schedule` does not return past days, and the history needs their opening hours. The flow now calls `/schedule/<YYYY>/<MM>` and saves one file per month. The contract changed in #32.

**Evidence:** `nifi/themepark_daily_history.json` and the screenshots in #31.

## Streaming

_No entries yet._

## Forecast

_No entries yet._

## Dashboard and story

### D1 Graph and zones

**What I did (one sentence):** Built a graph of nearby rides and gave each of the 51 rides its official park zone.

**How to repeat it:** In OSBDET, open `notebooks/D1-graph-zones.ipynb` and choose **Restart & Run All**. Check: 242 edges, 0 rides without a zone and 15 of 51 rides corrected by hand. Then run `git diff --stat fixtures/rides_zones.csv`. It should print nothing.

**Problem and solution:** Changing the distance from 120 m to 130 m changed the groups, and three rides got the wrong zone. The notebook now corrects them by hand with the park map.

**Evidence:** `docs/img/d1-graph-zones.png` and `fixtures/rides_zones.csv`.

### D3 Dashboard

**What I did (one sentence):** Built the Grafana dashboard "Where to act now", with one table per business question, three summary cards and an overview of all rides.

**How to repeat it:** Follow [grafana/README.md](../grafana/README.md). Check: with the sample rows, the three cards show a 1.

**Problem and solution:** Bars with several color limits in Gradient mode showed all the colors at once, so a ride with 100% availability looked red. Those bars now use Basic mode, which shows one color for the value.

**Evidence:** `docs/img/d3-dashboard.png`. It uses the sample rows; the real data comes with B3, C2 and C5.

## Platform

### B0 ClickHouse tables

**What I did (one sentence):** Designed the ClickHouse tables, so that Spark writes one clean row per ride and minute and ClickHouse calculates the rest.

**How to repeat it:** Follow steps 1 to 5 of [setup-osbdet.md](setup-osbdet.md). Check: 11 names in the list, and the sample rows show Big Thunder Mountain as congested.

**Problem and solution:** When the same batch arrived twice, the averages counted it twice, although the first table had removed the copy. The 5-minute table now has the same protection, and the user `pipeline` has the setting that activates it.

**Evidence:** output in the pull request.
