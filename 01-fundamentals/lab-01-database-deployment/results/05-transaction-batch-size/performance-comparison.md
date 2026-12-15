# How much did batching help after file growth stopped?

**20 commits finished first in all three rounds.** In the two rounds where all files stayed the same size, 10,000 rows per transaction took 4.23% less time than a single transaction and 5.03% less than 200 transactions. The 59.14% difference in the first round overstates the advantage seen on repeat runs.

## Nine trials on Azure SQL Database

Each cell in the first three columns is elapsed time in milliseconds. The changing execution order was ABC, BCA, CAB. All nine trials passed. The 10,000-row preflight is excluded.

| Mode | R1 | R2 | R3 | Mean ms | Median ms | Range ms | Sample SD ms | Mean rows/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| A · 1 commit | 4322 | 1781 | 1790 | 2631.0 | 1790 | 1781–4322 | 1464.5 | 90,101 |
| B · 20 commits | 1766 | 1676 | 1744 | 1728.7 | 1744 | 1676–1766 | 46.9 | 115,754 |
| C · 200 commits | 4012 | 1795 | 1806 | 2537.7 | 1806 | 1795–4012 | 1276.8 | 90,671 |

![Mean rows per second for one, twenty and two hundred commits](throughput.svg)

*Figure 1. Mode B led across the three rounds. The average includes the file growth in round 1.*

Run `python3 summarize.py` from this folder to reproduce the summaries. Throughput is the arithmetic mean of per-run rates. The sample standard deviations describe just three observations per mode.

## Compare matched rounds

Round 1 included growth in A and C. I excluded the whole round from this second view so every mode contributes the same two rounds. B alone also had a growth-free run in round 1.

| Mode | Mean ms, R2–3 | Mean rows/s | Mean net log change, MB |
|---|---:|---:|---:|
| A | 1785.5 | 112,014 | 24.756 |
| B | 1710.0 | 117,005 | 24.803 |
| C | 1800.5 | 111,081 | 25.035 |

**Decision.** For a restartable order-header import, test 10,000 rows per commit first. A failed transaction then requires replaying at most 10,000 rows if checkpoints reliably identify committed work. When partial imports are unacceptable, retain atomicity or use staging and a final atomic publish. The measured 75.5 ms mean saving over A alone would not justify exposing partial orders.

This benchmark uses one session, a clustered key and synthetic headers. It cannot predict the best batch size with concurrent writers, foreign keys or secondary indexes. Only two balanced rounds had stable allocation. To test repeatability, add a growth-free ABC round to balance execution positions, then repeat the rotation before making a production decision.

## Round 3 evidence

[CSV](round-03.csv) · [Initial log](../../screenshots/24-round-03-log-before.png) · [C](../../screenshots/25-round-03-mode-c.png) · [A](../../screenshots/26-round-03-mode-a.png) · [B](../../screenshots/27-round-03-mode-b.png) · [Monitoring](../../screenshots/28-round-03-resources.png)

The initial log check showed 76.41 MB available. File allocation stayed at 48 MB data and 88 MB log. Used log fell from 61.504 MB after A to 7.691 MB before B. This is consistent with reuse. These snapshots cannot establish the exact time or reason.

| Mode | Used log MB | Net MB | Sample end UTC | CPU | Log write |
|---|---:|---:|---|---:|---:|
| C | 11.609 → 36.645 | 25.035 | Outside visible samples | — | — |
| A | 36.746 → 61.504 | 24.758 | 12:53:20.340 | 4.56% | 17.28% |
| B | 7.691 → 32.492 | 24.801 | 12:55:05.537 | 4.37% | 17.30% |

The 132-sample summary spans all three rounds. Its 17.34% peak cannot be assigned to C from this screenshot. Interval averages include activity outside the short inserts. Neither log flush counts nor throttling were measured.

## Earlier observations

**Round 1 · 13 December 2026 · Azure SQL Database, General Purpose serverless**

Mode B finished in 1.766 seconds. It inherited larger files from A and was the only run with no observed growth. The next test should separate the effect of commit frequency from file allocation.

[Method and script](README.md) · [Preflight CSV](preflight.csv) · [Round 1 CSV](round-01.csv)

## 1. Check the workload

The 10,000-row preflight passed in 41 ms and is excluded from the ranking. Each full run issued 200 inserts of 1,000 order headers, verified 200,000 rows with an ID sum of 20,000,100,000 and ended with zero open transactions. Timing covers inserts and commits. It excludes setup, validation and table removal.

| Mode | Rows per commit | Commits | Elapsed | Rows/s | Data file MB | Log file MB |
|---|---:|---:|---:|---:|---:|---:|
| A | 200,000 | 1 | 4.322 s | 46,274.9 | 32 → 48 | 8 → 56 |
| B | 10,000 | 20 | 1.766 s | 113,250.3 | 48 → 48 | 56 → 56 |
| C | 1,000 | 200 | 4.012 s | 49,850.4 | 48 → 48 | 56 → 88 |

B took 59.1% less time than A and 56.0% less than C. These are single observations. The file snapshots cannot quantify the time spent growing files.

## 2. Compare starting conditions

| Mode | Used log before (MB) | Used log after (MB) | Net change (MB) |
|---|---:|---:|---:|
| A | 2.668 | 27.500 | +24.832 |
| B | 27.586 | 52.363 | +24.777 |
| C | 52.434 | 77.477 | +25.043 |

C began with approximately 3.57 MB of nominal headroom (56 minus 52.434). Despite the smallest transactions it had little room for new log records. The similar net changes measure database-wide occupancy between samples. They do not measure total log generated, peak active log or flush counts.

## 3. Align telemetry in UTC

| Run | Start–finish UTC | Sample ending UTC | CPU | Data IO | Log write |
|---|---|---|---:|---:|---:|
| A | 12:27:03.339–12:27:07.660 | Outside screenshot | — | — | — |
| B | 12:28:38.353–12:28:40.119 | 12:28:47.670 | 4.44% | 0.00% | 17.30% |
| C | 12:29:56.298–12:30:00.311 | 12:30:02.823 | 4.02% | 0.00% | 17.30% |

The screenshot starts at 12:28:17.620 UTC. The equal log-write percentages are interval averages. They do not establish equal peak rates, wait times or throttling.

## 4. Repeat under stable allocation

Record starting file sizes and used log space with scripts 03 and 09. If little log space is free, wait for reuse and check again. Leave the grown files intact. Run B, C, A in round 2 and C, A, B in round 3. Save both grids and the resource samples covering all three runs. Flag growth each time and report it separately from stable runs. If there are too few growth-free observations, collect more before recommending a batch size. A single transaction still offers whole-import atomicity. A restartable batch design needs a way to identify committed work.

## Round 1 evidence

[Preflight](../../screenshots/16-transaction-preflight.png) · [A](../../screenshots/17-round-01-mode-a.png) · [B](../../screenshots/18-round-01-mode-b.png) · [C](../../screenshots/19-round-01-mode-c.png) · [Resource samples](../../screenshots/20-round-01-resources.png)

## 5. Round 2 · 13 December 2026

[CSV](round-02.csv) · [B](../../screenshots/21-round-02-mode-b.png) · [C](../../screenshots/22-round-02-mode-c.png) · [A](../../screenshots/23-round-02-mode-a.png)

All three runs passed with 200,000 rows, 200 statements, an ID sum of 20,000,100,000 and no open transactions. The data and log files remained at 48 MB and 88 MB respectively. Results are in execution order.

| Mode | Commits | Round 1 ms | Round 2 ms | Time reduction | Round 2 rows/s | Used log before → after (MB) |
|---|---:|---:|---:|---:|---:|---:|
| B | 20 | 1,766 | 1,676 | 5.1% | 119,331.7 | 8.523 → 33.328 |
| C | 200 | 4,012 | 1,795 | 55.3% | 111,420.6 | 33.402 → 58.438 |
| A | 1 | 4,322 | 1,781 | 58.8% | 112,296.5 | 4.598 → 29.352 |

The two modes with first-round growth improved the most. Execution order also changed. The results are consistent with a growth penalty but cannot quantify it. Mode B took 5.9% less time than A and 6.6% less than C in round 2. A and C differed by only 14 ms.

Used log space fell by 53.84 MB between C's final snapshot and A's initial snapshot. The file stayed at 88 MB. This is consistent with log reuse between runs. The snapshots cannot identify the exact mechanism or timing. No resource samples were supplied for this round.
