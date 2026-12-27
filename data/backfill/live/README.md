# Live recordings (ticket S1)

Raw `/live` answers from the ThemeParks.wiki API, one gzipped file per park and minute: `<park>/<YYYY-MM-DD>/<HHmmss>.json.gz`. Days and times are UTC. They are copies of `raw/live/` in MinIO, recorded with [nifi/themepark_live.json](../../../nifi/themepark_live.json).

| Recording (UTC) | Parks | Files per park | Missing minutes |
| --- | --- | --- | --- |
| 26 Dec 2026 23:07 to 27 Dec 00:19 | closed | 73 | none |
| 27 Dec 2026 16:04 to 17:15 | open | 72 | none |

The first recording crosses midnight UTC, so its last 20 files per park are in the `2026-12-27` folder.

**Size:** 290 files, 12.3 MB of JSON, 1.3 MB gzipped.
