# Lab 15 · Recover a deleted order without losing later changes

**Passed on 13 December 2026.** [Recorded results](evidence.md) · [Timings](../timing.md)

The seed commit was confirmed by 13:24:18.527 UTC. We restored to 13:25:00 UTC, before the incident recorded at 13:27:05.430. The dry run left €49 and the committed repair preserved both later writes, bringing the total to €91.50. We reused the temporary copy in [Lab 16](../lab-16-deleted-database-recovery/README.md).

## What changed on the source?

![Order 102 is missing](screenshots/15-02-incident.png)

*Figure 1. Order 102 is missing. Orders 101 and 103 include changes made after the restore point.*

![The restored copy supplied order 102 and its original creation time](screenshots/15-07-extracted.png)

*Figure 2. The restored copy supplied order 102 and its original creation time.*

![The upper grid previews three rows](screenshots/15-08-dry-run.png)

*Figure 3. The upper grid previews three rows. After rollback the lower grid reports two rows and €49.*

![The commit restored €42](screenshots/15-09-committed.png)

*Figure 4. The commit restored €42.50 and preserved both later writes. The final total is €91.50.*

## Reproduction

 Only the dedicated synthetic table dbo.Lab15Recovery is modified. Use fresh SSMS sessions with autocommit. The Azure restore creates a separate paid database. Check pricing before submitting. Keep the free offer on the source.

| Stage | 101 | 102 | 103 |
|---|---:|---:|---:|
| Seed and expected restore | €25 | €42.50 | Absent |
| After incident | €30 | Absent | €19 |
| After selective repair | €30 | €42.50 | €19 |

1. Run [01 seed](scripts/01-seed.sql) once on the source. Save RestoreTargetUTC, the first whole UTC minute after commit. This run creates persistent test rows.
2. In [02 simulate](scripts/02-simulate.sql), replace NULL with that quoted ISO timestamp. Wait until at least 30 seconds after the target, then execute on the source. The script commits deletion of only the synthetic row 102 and commits two later changes. Verify the incident row above. Keep the connection open until the incident is complete.
3. In the source database Overview choose Restore and point-in-time recovery. Select the saved UTC minute, correcting for the time zone displayed. If unavailable, wait for the recovery window to advance. Choose the same logical server and name the separate target sqldb-lab15-restore. Review the lowest compatible compute, storage and estimated price. Stop if unexpected. Record UTC submission time only when ready to incur target charges.
4. After the restore completes, open a separate connection to the target. Run [03 extract](scripts/03-extract.sql) to verify the pre-incident state and copy the original timestamp. Record the time of the first successful query.
5. On the source, paste the timestamp into [04 repair](scripts/04-repair.sql). This small fixture uses verified constant values for the other columns. With @Apply=0 preview all three rows, then verify the rollback leaves two rows totaling €49. With @Apply=1 run again to retain three rows totaling €91.50. Record completion time. The later edit and insert must survive.
6. Save sanitized results. Verify the target name and remove only the temporary restored database when finished to stop its ongoing charges. Leave the source and logical server intact. Record elapsed time to database access separately from elapsed time to validated repair.

[Azure restore documentation](https://learn.microsoft.com/en-us/azure/azure-sql/database/recovery-using-backups) · [Backup evidence](../lab-14-automated-backups/README.md)
