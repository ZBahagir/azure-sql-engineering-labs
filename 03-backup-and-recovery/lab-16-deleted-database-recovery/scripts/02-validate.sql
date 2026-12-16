IF DB_NAME() <> N'sqldb-lab16-recovered'
    THROW 50001, 'Check target database', 1;
SELECT DB_NAME() AS DatabaseName, SYSUTCDATETIME() AS CheckedUTC,
 DATABASEPROPERTYEX(DB_NAME(),'ServiceObjective') AS ServiceObjective,
 CASE WHEN COUNT_BIG(*) = 1 AND MAX(CASE WHEN ID = 1
 AND RecoveryToken = '060620F9-3B80-485A-A271-BDA06DB276B7'
 AND CreatedUTC = '2026-12-13T16:02:44.429'
 AND Description = N'Experiment 16 - Deleted Database Recovery'
 THEN 1 ELSE 0 END) = 1 THEN 'PASS' ELSE 'FAIL' END AS MarkerCheck
FROM dbo.DeletedDatabaseRecoveryTest;
