# Lab 16 · Restore a deleted Azure SQL database

**Passed on 13 December 2026.** The recovered marker matched all four fields. [Evidence](evidence.md) · [Timing](../timing.md)

## Repeat the test

Run [the marker script](scripts/01-marker.sql) only on the disposable Lab 15 copy. Verify a restore point and a subsequent retained log backup before deletion. Keep the logical server and original e-commerce database. Review the cost of the new database before submitting the restore. Replace the GUID and timestamp in [the validator](scripts/02-validate.sql) with the saved values for each new run.

## Observations in UTC

1. On the disposable copy, save the marker GUID and creation time outside the database. The commit was confirmed by 16:02:44.434. A retained log backup finished at 16:03:47.

   ![Save the GUID and creation time before deleting the test copy](screenshots/16-02-marker.png)

   *Figure 1. Save the GUID and creation time before deleting the test copy.*
2. Delete only the disposable copy. The server listed it under Deleted databases at 16:06 minute precision. The selected restore point was 16:06:31.

   ![The deleted database appears under its original name at 16:06 UTC](screenshots/16-05-deleted-database.png)

   *Figure 2. The deleted database appears under its original name at 16:06 UTC.*
3. Recover on the same logical server as sqldb-lab16-recovered. The review screenshot shows an earlier proposed name. The SQL result confirms the actual name.
4. Check the database identity and compare the marker with the saved values. The recorded query passed for ID 1, GUID, description and creation timestamp. [Repeat the check](scripts/02-validate.sql) with an additional single-row assertion. A new run needs its own expected values.

   ![The comparison returned PASS for the recovered marker](screenshots/16-09-validation.png)

   *Figure 3. The comparison returned PASS for the recovered marker.*
5. Compare capacity before returning traffic. The source overview showed 2 maximum vCores. The recovered objective GP_S_Gen5_1 allows 1 maximum vCore. The reason for the difference is unknown.

   ![The target is online with service objective GP_S_Gen5_1](screenshots/16-08-properties.png)

   *Figure 4. The target is online with service objective GP_S_Gen5_1.*
6. After capturing evidence, remove only the temporary recovered database if no longer needed. Cleanup remains unconfirmed.

The marker predates the last observed log backup. Its recovery cannot demonstrate that a later write would have survived or prove zero data loss across the database.
