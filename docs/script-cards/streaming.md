# Script cards: Streaming

## B3

- **Ticket:** B3, streaming job
- **Why the business cares:** The operations manager needs correct numbers to decide where to act.
- **I say:** The live feed includes shows and restaurants, and some waits are empty. Spark keeps only rides with a valid status, adds the zone and whether the park is open, and never turns an empty wait into zero. This way, ClickHouse calculates averages from data we can trust.
- **I show:** the notebook and the rows in `themepark.ride_readings`
- **I run:** the ClickHouse query on `ride_readings`
- **Expected result:** the row count grows every minute
- **Seconds:** 30
- **If it fails, I show:** the screenshots in the pull request
