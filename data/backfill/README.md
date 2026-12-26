# Backfill (ticket S2)

## Opening hours

Raw `/schedule` answers, one gzipped file per park and month: `schedule/<park>/<YYYY-MM>.json.gz`. November and December 2026 for both parks, which covers every day of the history below. `OPERATING` is the normal opening time; `EXTRA_HOURS` is the early access before it.

## History

Raw `/history` answers from the ThemeParks.wiki API, one gzipped file per park and day: `history/<park>/<YYYY-MM-DD>.json.gz`.

- **Days:** 2026-11-27 to 2026-12-25, 29 days for each park, 58 files. No missing days.
- **Size:** 70.3 MB of JSON, 1.8 MB gzipped.
- **Changes** counts the rows of all rides (attractions) that day: 38 rides in Disneyland Park, 13 in Disney Adventure World.

| Day | Disneyland Park: changes | JSON (KB) | gzip (KB) | Adventure World: changes | JSON (KB) | gzip (KB) |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-11-27 | 1592 | 1143 | 31 | 1249 | 930 | 25 |
| 2026-11-28 | 1999 | 1422 | 37 | 1414 | 1050 | 27 |
| 2026-11-29 | 1977 | 1414 | 37 | 1492 | 1103 | 28 |
| 2026-11-30 | 1941 | 1401 | 36 | 1435 | 1076 | 27 |
| 2026-12-01 | 1915 | 1358 | 35 | 1378 | 1035 | 26 |
| 2026-12-02 | 1885 | 1365 | 36 | 1374 | 1014 | 26 |
| 2026-12-03 | 1937 | 1386 | 36 | 1364 | 1024 | 26 |
| 2026-12-04 | 1823 | 1295 | 34 | 1321 | 957 | 25 |
| 2026-12-05 | 1972 | 1400 | 36 | 1444 | 1065 | 27 |
| 2026-12-06 | 2037 | 1444 | 37 | 1450 | 1089 | 28 |
| 2026-12-07 | 1879 | 1355 | 35 | 1216 | 944 | 24 |
| 2026-12-08 | 1892 | 1326 | 35 | 1177 | 921 | 24 |
| 2026-12-09 | 1837 | 1313 | 35 | 1349 | 1011 | 26 |
| 2026-12-10 | 1930 | 1397 | 36 | 1320 | 1010 | 26 |
| 2026-12-11 | 1857 | 1325 | 34 | 1413 | 1027 | 26 |
| 2026-12-12 | 2070 | 1460 | 37 | 1452 | 1075 | 27 |
| 2026-12-13 | 1987 | 1411 | 35 | 1480 | 1084 | 27 |
| 2026-12-14 | 1970 | 1402 | 35 | 1413 | 1047 | 26 |
| 2026-12-15 | 1990 | 1418 | 35 | 1421 | 1053 | 26 |
| 2026-12-16 | 1919 | 1363 | 34 | 1404 | 1032 | 25 |
| 2026-12-17 | 1989 | 1421 | 35 | 1416 | 1042 | 26 |
| 2026-12-18 | 1889 | 1340 | 35 | 1425 | 1030 | 26 |
| 2026-12-19 | 1980 | 1410 | 36 | 1434 | 1051 | 27 |
| 2026-12-20 | 2045 | 1449 | 36 | 1462 | 1074 | 26 |
| 2026-12-21 | 2061 | 1462 | 36 | 1541 | 1110 | 28 |
| 2026-12-22 | 2029 | 1448 | 36 | 1517 | 1100 | 28 |
| 2026-12-23 | 2060 | 1461 | 36 | 1454 | 1073 | 27 |
| 2026-12-24 | 1939 | 1385 | 35 | 1330 | 1040 | 26 |
| 2026-12-25 | 1974 | 1417 | 35 | 1422 | 1095 | 27 |
