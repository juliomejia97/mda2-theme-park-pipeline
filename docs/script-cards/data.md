# Script cards: Data

Cards for the videos, written with the [template](../recording-script.md#script-card). A1 and A2 are the main ones.

## S1

- **Ticket:** S1, live recording
- **Why the business cares:** The team can show how the manager would use the dashboard, even when the parks are closed.
- **I say:** The live flow saves every API answer in MinIO, one file per park and minute. The flow only runs when the laptop is on. The daily history covers the rest of the time.
- **I show:** `raw/live/` in MinIO
- **I run:** nothing, the files are already there
- **Expected result:** one file per minute in each park folder
- **Seconds:** 25
- **If it fails, I show:** the files in `data/live/`

## S2

- **Ticket:** S2, 30 days of history
- **Why the business cares:** One day is not enough to know if a queue is normal.
- **I say:** The free API key only goes back 30 days, and the oldest day is lost every night. So the team downloaded all the full days at the start of the project. A separate part of the daily flow reads a list of dates and saves one file per park and day.
- **I show:** the table of days in `data/backfill/README.md`
- **I run:** nothing, the files are already there
- **Expected result:** 29 days for each park, 58 files
- **Seconds:** 30
- **If it fails, I show:** the files in `data/backfill/history/`

## A1

- **Ticket:** A1, live data to Kafka
- **Why the business cares:** The manager needs to see a queue while it is growing.
- **I say:** Every minute, NiFi asks the API for both parks, saves the full answer in MinIO and sends one message per ride to Kafka. If a ride has no waiting time, the flow sends null, because zero would mean there is no queue. MinIO and Kafka use the same API call, so the recording and the live data match.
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
- **Why the business cares:** The manager can only call a wait too long after knowing what is normal for that ride.
- **I say:** Once a day, NiFi saves yesterday's history for both parks and updates the opening hours of the month. With the opening hours, a ride that is closed at night is not counted as a problem. The flow asks for the whole month because the basic API call does not return past days.
- **I show:** the `ThemePark Daily History` flow, then `raw/history/` and `raw/schedule/` in MinIO
- **I run:** Start on `ThemePark Daily History`
- **Expected result:** a history file of yesterday for each park, and this month's opening hours updated
- **Seconds:** 30
- **If it fails, I show:** the screenshots in pull request #31
