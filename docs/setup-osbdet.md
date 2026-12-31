# ClickHouse, Grafana and MinIO inside OSBDET

Follow these steps to run ClickHouse, Grafana and MinIO inside OSBDET, with no Docker. All commands go in the Jupyter terminal (**New → Terminal**). What each table holds: [ClickHouse contract](contracts/clickhouse.md).

## Status

Tested on 30 and 31 December 2026 on one Windows laptop, with OSBDET in VirtualBox and ClickHouse 25.12.1.

- [x] Start ClickHouse on a port that does not clash with MinIO
- [x] Create the tables and views
- [x] Load the sample rows inside OSBDET
- [x] Create the `pipeline` user
- [x] Connect Grafana to ClickHouse
- [x] Run every service together (gate G2)
- [x] Create the MinIO bucket and copy the zones
- [ ] A teammate repeats this guide on another laptop

## Set up once

### 1. Check that ClickHouse and Grafana are installed

```bash
systemctl list-unit-files | grep -iE "grafana|clickhouse|minio|kafka"
```

**Expected:** `clickhouse-server.service`, `grafana-server.service`, `minio.service` and `kafka.service` are in the list. If ClickHouse is missing, tell the team before you continue.

### 2. Move ClickHouse to port 9002

ClickHouse and MinIO both use port 9000, so they cannot run together. We move ClickHouse, because the NiFi flows already use MinIO.

```bash
echo '<clickhouse><tcp_port>9002</tcp_port></clickhouse>' | sudo tee /etc/clickhouse-server/config.d/themepark-port.xml
sudo systemctl restart clickhouse-server
sudo systemctl start minio
sleep 10
systemctl is-active clickhouse-server minio
clickhouse-client --port 9002 -q "SELECT version()"
```

**Expected:** `active` twice, then the version. The tables were first tested on version 25.8, so use that one or newer.

### 3. Create the tables and views

```bash
URL=https://raw.githubusercontent.com/juliomejia97/mda2-theme-park-pipeline/main/sql
curl -sfL $URL/01_tables.sql | clickhouse-client --port 9002 --multiquery
curl -sfL $URL/02_views.sql | clickhouse-client --port 9002 --multiquery
clickhouse-client --port 9002 -q "SHOW TABLES FROM themepark"
```

**Expected:** 11 names, from `downtime_context` to `zone_now`.

### 4. Load the sample rows (optional, only once)

```bash
curl -sfL $URL/03_sample_rows.sql | clickhouse-client --port 9002 --multiquery --format PrettyCompact
```

**Expected:** Big Thunder Mountain is congested (60 minutes, normal level 45) and Buzz Lightyear is down. Some of these rows are invented, so never load them on top of real results.

### 5. Create the user for Spark and Grafana

Choose a password with only letters and numbers. The command asks for it and shows nothing while you type.

```bash
read -s -p "Password: " CH_PASS && echo && clickhouse-client --port 9002 --multiquery -q "CREATE USER pipeline IDENTIFIED BY '$CH_PASS' SETTINGS deduplicate_blocks_in_dependent_materialized_views = 1; GRANT SELECT, INSERT ON themepark.* TO pipeline;"
```

**Expected:** no message. Keep the password in your password manager and never in the repo.

### 6. Connect Grafana

Start Grafana and check that it has the ClickHouse plugin:

```bash
sudo systemctl start grafana-server
sudo ls /var/lib/grafana/plugins
```

**Expected:** `grafana-clickhouse-datasource` is in the list.

Open `http://localhost:3000/connections/datasources/new`, choose **ClickHouse** and fill in:

| Field | Value |
| --- | --- |
| Name | `ClickHouse themepark` |
| Server address | `localhost` |
| Server port | `8123` |
| Protocol | HTTP (it starts on Native) |
| Secure Connection and TLS | off |
| Username | `pipeline` |
| Password | the one from step 5 |

Click **Save & test**. **Expected:** "Data source is working".

### 7. Create the MinIO bucket and copy the zones

Every OSBDET has its own MinIO, so each teammate does this once. No code is needed.

**The file:** `fixtures/rides_zones.csv`, from the `main` branch of our repo. It has the 51 rides with their zone.

1. Open [the file on GitHub](https://github.com/juliomejia97/mda2-theme-park-pipeline/blob/main/fixtures/rides_zones.csv) and click **Download raw file**. Do not open and save it in Excel, because that can change the format.
2. Start MinIO if it is off: `sudo systemctl start minio`.
3. Open `http://localhost:9001` and sign in with your MinIO user and password.
4. Click **Create Bucket**, write `themepark` and create it.
5. Open the bucket, click **Create new path** and write `reference`.
6. Inside `reference`, click **Upload**, then **Upload File**, and choose `rides_zones.csv`.

**Expected:** the bucket shows `themepark/reference/rides_zones.csv`, with a size of 7.7 KiB. The names must be exactly these, because the other tickets read the file from there.

If `rides_zones.csv` changes in the repo, upload it again.

### 8. Import the dashboard

Follow the steps in [grafana/README.md](../grafana/README.md).

**Expected:** the dashboard "Where to act now" shows three cards with a 1.

## Every time you turn on OSBDET

These services do not start by themselves. The tables and the port change stay saved.

```bash
sudo systemctl start clickhouse-server minio grafana-server kafka
/opt/nifi/bin/nifi.sh start
sleep 90
systemctl is-active clickhouse-server minio grafana-server kafka
/opt/nifi/bin/nifi.sh status | grep Status
free -h
```

**Expected:** `active` four times and `Status: UP`. To work only on the dashboard, `clickhouse-server` and `grafana-server` are enough.

**Memory:** on a virtual machine with 7.8 GB, 3.3 GB were available with these five services on, and 2.9 GB after starting Spark in a notebook. This was without live data, so the full pipeline still needs a test.

## Start again from zero

This deletes all the tables and their data. Then repeat steps 3 to 5.

```bash
clickhouse-client --port 9002 --multiquery -q "DROP DATABASE IF EXISTS themepark SYNC; DROP USER IF EXISTS pipeline;"
```

## Problems we solved

| Problem | Solution |
| --- | --- |
| ClickHouse and MinIO use the same port, 9000 | Move ClickHouse to 9002 (step 2) |
| `clickhouse-client` does not connect after the change | Add `--port 9002` to the command |
| Which port does Grafana use? | 8123, which did not change |
