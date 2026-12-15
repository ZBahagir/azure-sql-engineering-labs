# Lab 14 · Can backup history explain changes in log usage?

**13 December 2026 · Azure SQL Database · General Purpose serverless · France Central**

Two drops in log occupancy during the [batch-size benchmark](../../01-fundamentals/lab-01-database-deployment/results/05-transaction-batch-size/performance-comparison.md) coincided with completed log backups. This supports a log reuse explanation. It cannot establish how many bytes each backup made reusable.

## 1. Capture the history

Connect to the user database in SSMS and run [01-backup-history.sql](scripts/01-backup-history.sql). The revised script reads the DMV once into a temporary table. It calculates durations in milliseconds and averages decimal values. The original screenshots came from separate queries. Their displayed durations reflect timestamp precision and integer averaging.

| Type | Count at summary | First start UTC | Last finish UTC |
|---|---:|---|---|
| Full | 1 | Dec 12 21:53:20 | Dec 12 21:53:21 |
| Differential | 1 | Dec 13 11:49:52 | Dec 13 11:49:53 |
| Log | 29 | Dec 12 21:53:50 | Dec 13 12:59:31 |

![The first inventory contained one full, one differential and 29 log backups](screenshots/02-summary.png)

*Figure 1. The first inventory contained one full, one differential and 29 log backups.*

[History](screenshots/01-history.png) · [Summary](screenshots/02-summary.png) · [Summary CSV](results/01-summary.csv) · [Intervals](screenshots/03-intervals.png)

The interval query captured another log backup at 13:09:30, 599 seconds after the last summary row. Several adjacent finishes were 300 seconds apart. The longest visible gap ran from 23:44:15 to 08:50:55 (9 h 06 min 40 s). It spans the previously observed overnight pause. A gap between recorded completions does not measure data loss. Verify recovery with a known committed row.

## 2. Compare the backup and workload clocks

Times below are UTC on 13 December. The script sampled space immediately outside the timed insert loop. The times identify the surrounding runs.

| Round | Earlier run ended | Log backup finished | Next run started | Used log MB |
|---|---|---|---|---|
| 2, C to A | 12:44:23.592 | 12:44:31 | 12:46:12.379 | 58.438 → 4.598 |
| 3, A to B | 12:53:20.019 | 12:54:31 | 12:54:59.078 | 61.504 → 7.691 |

The log file remained at 88 MB during these comparisons. In round 1, the 12:30:31 log backup finished after the last timed load. The backup history alone cannot prove the cause of growth or quantify its latency.

## 3. Inspect the recovery window

Open the logical server, then Data management → Backups. Select Active and record the earliest PITR time. Open Retention policies and inspect the database row.

- Earliest restore point displayed at capture was 12 December 2026 at 21:54 UTC. It moves over time.
- PITR retention was seven days. The portal also showed seven days of default PITR immutability.
- Differential frequency was configured for 12 hours. One observed differential cannot establish a recurring interval.
- No LTR backups or weekly, monthly or yearly LTR policies appeared. The selected free offer uses locally redundant backup storage.
- Azure manages the backup files. The source database can be used for a point-in-time restore to a separate billable database. No restore was executed in Lab 14.

![The portal shows seven days of PITR retention and a 12-hour differential schedule](screenshots/06-retention.png)

*Figure 2. The portal shows seven days of PITR retention and a 12-hour differential schedule.*

[Server page](screenshots/04-backups.png) · [Restore point](screenshots/05-pitr.png) · [Retention](screenshots/06-retention.png)

[Next · selective recovery](../lab-15-point-in-time-recovery/README.md) · [Backup DMV](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-objects/sys-dm-database-backups-azure-sql-database) · [Free-tier FAQ](https://learn.microsoft.com/en-us/azure/azure-sql/database/free-tier-faq)
