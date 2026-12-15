# 04 · A rehearsal before the full order load

[All results](../README.md) · [Previous · Checkout integrity](../03-checkout-integrity/README.md) · [Next · Transaction batch size](../05-transaction-batch-size/README.md)

**PASS · Azure SQL Database · 13 December 2026** Start with 2,000 orders, one percent of the final order target. The pilot also includes all 50 categories and 10 warehouses. It is an integrity test, not a production workload simulation.

1. Connect to the lab database in a fresh SSMS window with no concurrent writers. Verify that script 14 passed. Record the free allowance and run scripts 03 and 09 for file and log measurements.
2. Run [15-pilot.sql](../../scripts/15-pilot.sql) as a single batch with the default setting of zero. It refuses to load nonempty tables. The inserts generate log activity and consume compute even though they roll back.
3. Check the returned counts. Expect 500 customers, 750 addresses, 50 categories, 100 products, 10 warehouses, 300 stock rows, 2,000 orders, 6,000 lines, 2,000 payments and 1,500 shipments. Total 13,210 rows.
4. Every order has three lines with quantities 1, 2 and 3. Each line position cycles evenly through 100 products priced from €5.25 to €30. The expected payment sum is 2,000 × 6 × €17.625 = €211,500. Payments and lines are aggregated separately to detect discrepancies.
5. Expect PASS, zero bad orders, zero open transactions and zero retained orders. Save the result. Run scripts 03, 06 and 09 again. Use the UTC window to identify overlapping resource samples. Short bursts can disappear in interval averages. File growth can survive rollback.
6. Keep the tables empty for the next load. Changing the flag to 1 persists the sample and prevents a repeat run. Disconnect when finished.

## What changed after rollback?

The batch generated and validated **13,210 rows in 209 ms**, including the rollback. It started at 11:54:18.971 UTC and ended at 11:54:19.180 UTC. All 2,000 orders reconciled with 6,000 order lines and €211,500 in synthetic payments. The script reported zero bad orders, zero retained orders and zero open transactions.

![SSMS result showing a successful rollback](../../screenshots/13-pilot-pass.png)

*Figure 1. All 2,000 orders passed validation. The rollback left zero test orders.*

### File size and log occupancy

| Measure | Before | After | Change |
|---|---:|---:|---:|
| Allocated data file | 32 MB | 32 MB | 0 MB |
| Allocated log file | 8 MB | 8 MB | 0 MB |
| Used log space | 1.54 MB | 4.08 MB | +2.54 MB |
| Available log space | 6.45 MB | 3.91 MB | −2.54 MB |
| Log utilization | 19.31% | 51.08% | +31.77 percentage points |
| Log since last backup | 0.27 MB | 2.47 MB | +2.20 MB |
| Log reuse wait | NOTHING | NOTHING | No reported blocker |

Rollback undid the order inserts. Log records can still occupy space until it becomes reusable. The file snapshots show unchanged allocation, so this run cannot establish what happens after an actual growth event. The 2.54 MB difference measures net database-wide occupancy across two snapshots. Other activity and log reuse can affect it. Neither delta measures this transaction's exact log generation.

### Which resource samples cover the test?

The two summaries began at 11:41:18.257 UTC. The later one included the earlier 39 samples in its 57 samples. Comparing their averages (0.46% and 0.34%) would obscure the short workload. The 4.58% CPU peak already existed before the load.

| End time UTC | CPU | Data IO | Log write | Relation to batch |
|---|---:|---:|---:|---|
| 11:54:04.510 | 0.00% | 0.00% | 0.00% | Before |
| 11:54:19.530 | 0.92% | 0.07% | 0.00% | Contains the entire batch |
| 11:54:34.550 | 0.00% | 0.00% | 1.45% | Following interval |

The next interval's log-write activity cannot be attributed to this batch alone. Each roughly 15-second average includes other activity and cannot reveal the instantaneous peak of a 209 ms operation. No before-and-after compute allowance was recorded.

### Follow-up log sample

On 13 December 2026 at 11:59:40.924 UTC, 5 minutes 21.744 seconds after the batch ended, the usable log still measured 7.99 MB. The measured occupancy fell by 1.84 MB from the first post-rollback snapshot and remained 0.70 MB above baseline.

| Snapshot | Used MB | Used % | MB since last log backup |
|---|---:|---:|---:|
| Before | 1.54 | 19.31 | 0.27 |
| After rollback | 4.08 | 51.08 | 2.47 |
| Follow-up | 2.24 | 28.01 | 0.08 |

The lower counter is consistent with an intervening log backup. These snapshots do not establish its exact time or the cause of every change in occupancy. The allocated file size and the amount of log space in use are separate measurements.

![Log occupancy at 11:59 UTC](../../screenshots/15-log-follow-up.png)

*Figure 2. Used log space fell to 2.24 MB while the file stayed near 8 MB.*

### Reproduce and inspect

For a repeat run, use [script 16](../../scripts/16-pilot-window.sql) with fresh UTC bounds after the following sample is available. The original measurements below remain useful after the live DMV history expires.

[Files before](../../screenshots/10-files-before.png) · [Resources before](../../screenshots/11-resources-before.png) · [Log before](../../screenshots/12-log-before.png) · [After rollback](../../screenshots/14-after-rollback.png)

[Resource statistics reference](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-db-resource-stats-azure-sql-database) · [Log space reference](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-db-log-space-usage-transact-sql) · [Back to Lab 01](../../README.md)
