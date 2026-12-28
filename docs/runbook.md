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

**What I did (one sentence):** Recorded the live answers of both parks in MinIO, one file per park and minute.

**How to repeat it:** Follow "Live data to Kafka" in step 4 of the [README](../README.md#how-to-run-the-project). The files appear in `raw/live/`.

**Problem and solution:** The Mac went to sleep after one minute without use. Running `caffeinate -dims` in a terminal keeps it awake during a recording. The flow only runs when the laptop is on, so the daily history (A2) covers the other hours.

**Evidence:** [data/live/](../data/live/README.md) has two recordings, 26 and 27 December, with no missing minutes inside them.

### S2 30 days of history

**What I did (one sentence):** Downloaded 29 full days of history for both parks, and the opening hours of November and December.

**How to repeat it:** In the `ThemePark Daily History` flow, write the days in `Backfill 30 Days History`, one line per park and day (`park_slug,park_id,YYYY-MM-DD`). Enable it, use **Run Once** and disable it again.

**Problem and solution:** The free key covers 30 days including today, so only 29 full days were available. The repo already had 10 of these files. They were downloaded again, so all 58 come from the same download.

**Evidence:** list of days and file sizes in [data/backfill/README.md](../data/backfill/README.md).

### A1 Live data to Kafka

**What I did (one sentence):** Built a NiFi flow that sends one message per ride to the Kafka topic `themepark.live` every minute.

**How to repeat it:** Follow "Live data to Kafka" in step 4 of the [README](../README.md#how-to-run-the-project).

**Problem and solution:** NiFi sometimes shows "Unable to communicate with NiFi" when opened from the Mac, because the port of the virtual machine drops connections. NiFi is still running. Reload the page, or open a tunnel with `ssh -N -L 39090:localhost:9090 -p 2222 osbdet@localhost` and go to `http://localhost:39090/nifi`.

**Evidence:** [nifi/themepark_live.json](../nifi/themepark_live.json) and the screenshots in #33. In the test of 27 December, all 3,600 messages matched the files in MinIO.

### A2 Daily history to MinIO

**What I did (one sentence):** Built a NiFi flow that saves yesterday's history and the opening hours of the month, once a day, for both parks.

**How to repeat it:** Follow "History and opening hours" in step 4 of the [README](../README.md#how-to-run-the-project).

**Problem and solution:** `/schedule` only returns today and the next days, but the history needs the opening hours of past days. The flow uses `/schedule/<YYYY>/<MM>` and saves one file per month. The contract was updated in #32.

**Evidence:** [nifi/themepark_daily_history.json](../nifi/themepark_daily_history.json) and the screenshots in #31.

## Streaming

_No entries yet._

## Forecast

_No entries yet._

## Dashboard and story

_No entries yet._

## Platform

_No entries yet._
