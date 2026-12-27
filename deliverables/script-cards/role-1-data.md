# Script cards, Role 1

A1 and A2 are the main cards for the video.

## A1: Live data to Kafka

Park managers need to see a queue while it is growing. This flow collects the waiting times of both parks every minute.

NiFi calls the API once per park and adds the time it got the answer. The full answer is saved in MinIO. The flow then takes out shows and restaurants, splits the rest into one message per ride, and sends the messages to the Kafka topic `themepark.live`. If a step fails, the file stops in a Funnel, where the team can check it.

Some rides have no waiting time, for example when they are closed. The flow sends `null` in this case, because 0 would mean there is no queue.

MinIO and Kafka get their data from the same API call. The team compared 3,600 messages from 27 December with the saved files, and they were all the same.

**On screen:** the flow running in NiFi, then the messages in Kafka.

## A2: Daily history to MinIO

A 40-minute wait can be normal for one ride and long for another. The team uses past data to find what is normal for each ride and to train the forecast.

Once a day, NiFi downloads yesterday's history for both parks and saves one file per park. It also updates the opening hours of the month, so a ride that is closed at night is not counted as a problem.

The flow saves opening hours by month because the basic API call only returns today and the next days. The monthly call also returns past days, and the history needs them.

**On screen:** the flow in NiFi, then the history and schedule folders in MinIO.

## S1: Live recording

The parks are closed at night, so the team needs recorded data for tests and for the demo. The A1 flow saves one file per park every minute.

The flow only runs when the laptop is on, and the daily history covers the rest of the time.

**On screen:** the live folder in MinIO.

## S2: 30 days of history

The free API key only gives the last 30 days, so the team downloaded them at the start of the project. A separate part of the A2 flow reads a list of dates and downloads one file per park and day.

The result was 58 files, 29 full days for each park. The team also downloaded the opening hours of November and December.

**On screen:** the list of days in the backfill README.
