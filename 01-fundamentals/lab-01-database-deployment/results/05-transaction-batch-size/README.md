# 05 · How often should an order import commit?

[All results](../README.md) · [Previous · Pilot rollback](../04-pilot-load-rollback/README.md)

**All nine trials passed · 13 December 2026 · [Read the comparison](performance-comparison.md)**

An order import has to balance throughput with recovery after a failure. One transaction can undo the entire import. Smaller commits can preserve completed work, but require a restart strategy that avoids duplicate orders. Here I test the cost of changing commit frequency.

## 1. Hold the statement size constant

Each run inserts the same synthetic order headers in 1,000-row statements. A clustered primary key enforces unique order IDs. The benchmark excludes foreign keys, order lines, payments and application traffic. It measures the header insert path only. The earlier 209 ms checkout pilot included rollback and a different mix of tables, so it is not a comparable timing.

| Mode | Rows per transaction | INSERT statements | Commits | Expected ID sum |
|---|---:|---:|---:|---:|
| A | 200,000 | 200 | 1 | 20,000,100,000 |
| B | 10,000 | 200 | 20 | 20,000,100,000 |
| C | 1,000 | 200 | 200 | 20,000,100,000 |

A larger transaction may reduce commit overhead. It can also keep more log space in use. Neither outcome is assumed in advance.

## 2. Run the preflight

1. Record the free allowance and confirm overage billing remains disabled. The test consumes compute and can grow files. Stop if your allowance is low.
2. In a fresh SSMS window, select sqldb-ecommerce-dev-001. Use autocommit, no unrelated writers and a login allowed to create a table in dbo and read the log DMV.
3. Review [script 17](../../scripts/17-transaction-batch-size.sql). It refuses to overwrite an existing benchmark object. A normal user database table keeps the writes in the database under test. A local temporary table would exercise tempdb.
4. Execute the whole script with its defaults. Expect 10,000 rows, 10 statements, one commit, ID sum 50,005,000, zero open transactions and PASS. Keep both grids. Exclude this preflight from the benchmark.

## 3. Measure three modes

Set @Rows to 200000. Set @Mode to A, B or C using the quoted letter in the script. Execute one full batch per run. Save both grids with headers. Keep the same database, SSMS connection, service configuration and statement size.

| Round | First | Second | Third |
|---|---|---|---|
| 1 | A | B | C |
| 2 | B | C | A |
| 3 | C | A | B |

Start with round 1 and review consumption before repeating. Rotation helps distribute warm-up and growth effects. Flag runs with file growth. Do not shrink files between tests. Save exports here as `round-01-A-timing.csv` and `round-01-A-storage.csv`, changing the round and mode for each run.

## 4. Interpret the results

- The timer covers the insert loop and commits. Setup, validation, cleanup and client rendering fall outside it. Report median elapsed time and range by mode after repeated runs.
- Data and log allocations are database-wide. Used log before and after measures occupancy. Their difference cannot establish peak usage or total log generated.
- Use [script 16](../../scripts/16-pilot-window.sql) with each run's UTC bounds. Multiple runs in a shared resource interval cannot be separated from that sample. Space runs apart if you need separate intervals. Do not infer throttling from a single average.
- A successful run drops only its own scratch table. The shop tables remain unchanged. After a failure or cancellation, close the dedicated connection and inspect dbo.Lab01_OrderBatch05 before removing any leftover test rows or table. Earlier commits may remain. Disconnect when finished.

## 5. How file growth affected the comparison

Mode B led every round. See the [final analysis](performance-comparison.md) and [recalculate the statistics](summarize.py). A fast import is only suitable if its transaction boundaries meet the business requirement for atomicity.

![17 round 01 mode a](../../screenshots/17-round-01-mode-a.png)

*Figure 1. A single commit took 4,322 ms while the log grew from 8 to 56 MB.*

![23 round 02 mode a](../../screenshots/23-round-02-mode-a.png)

*Figure 2. The same mode took 1,781 ms with stable file sizes. The first run alone cannot isolate the cost of committing.*
