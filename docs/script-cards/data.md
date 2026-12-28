# Script cards: Data

Cards for the videos, written with the [template](../recording-script.md#script-card). A1 and A2 are the main ones.

## S1

- **Ticket:** S1, live recording
- **Why the business cares:** The demo needs real data from a day with the parks open.
- **I say:** Every minute, NiFi saves the live data of both parks in MinIO, one file per park. The team will use these files to replay a day in the demo. The flow only runs when the laptop is on, so the other hours come from the daily history.
- **I show:** `raw/live/` in MinIO
- **I run:** nothing, the files are already there
- **Expected result:** one file per minute in each park folder
- **Seconds:** 25
- **If it fails, I show:** the files in `data/live/`

## S2

- **Ticket:** S2, 30 days of history
- **Why the business cares:** The team needs past days to find the normal wait of each ride.
- **I say:** The API only gives the last 30 days, so every night one day is lost. The team downloaded 29 full days for each park. The flow reads a list of dates and saves one file per park and day.
- **I show:** the table of days in `data/backfill/README.md`
- **I run:** nothing, the files are already there
- **Expected result:** 29 days for each park, 58 files
- **Seconds:** 25
- **If it fails, I show:** the files in `data/backfill/history/`

## A1

- **Ticket:** A1, live data to Kafka
- **Why the business cares:** With data from the last minute, a manager can send staff to a ride before the queue gets worse.
- **I say:** Every minute, NiFi gets the live data of both parks. It saves the full answer in MinIO and sends one message per ride to Kafka. Closed rides usually have no waiting time. The flow sends null for them, because zero means there is no queue.
- **I show:** the `ThemePark Live` flow running, then the messages in Kafka
- **I run:** Start on `ThemePark Live`, then in a terminal:
  ```
  /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic themepark.live
  ```
- **Expected result:** about 50 new messages every minute, one per ride
- **Seconds:** 30
- **If it fails, I show:** the screenshots in pull request #33

## A2

- **Ticket:** A2, daily history to MinIO
- **Why the business cares:** A 40-minute queue is normal for some rides and a problem for others. The history shows the difference.
- **I say:** Once a day, NiFi saves yesterday's data for both parks and the opening hours of the month. The opening hours are needed because a ride that is closed at night is not a problem. The flow asks for the full month, so past days are included too.
- **I show:** the `ThemePark Daily History` flow, then `raw/history/` and `raw/schedule/` in MinIO
- **I run:** Start on `ThemePark Daily History`
- **Expected result:** yesterday's history file for each park, and this month's opening hours updated
- **Seconds:** 30
- **If it fails, I show:** the screenshots in pull request #31
