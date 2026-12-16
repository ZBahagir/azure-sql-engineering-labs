-- Disposable Lab 15 copy only. Save the output before deletion.
IF DB_NAME() <> N'sqldb-lab15-restore' OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51600, 'Check target and use a fresh autocommit session.', 1;
SET XACT_ABORT ON;
IF OBJECT_ID(N'dbo.DeletedDatabaseRecoveryTest') IS NOT NULL
    THROW 51601, 'Marker already exists.', 1;
BEGIN TRANSACTION;
CREATE TABLE dbo.DeletedDatabaseRecoveryTest (
 ID int PRIMARY KEY, RecoveryToken uniqueidentifier NOT NULL,
 Description nvarchar(200) NOT NULL, CreatedUTC datetime2(3) NOT NULL
);
INSERT dbo.DeletedDatabaseRecoveryTest (ID, RecoveryToken, Description, CreatedUTC)
VALUES (1, NEWID(), N'Experiment 16 - Deleted Database Recovery', SYSUTCDATETIME());
COMMIT TRANSACTION;
SELECT DB_NAME() AS DatabaseName, *, SYSUTCDATETIME() AS CommittedByUTC
FROM dbo.DeletedDatabaseRecoveryTest;
GO
-- Repeat this query until a log backup starts after CommittedByUTC.
SELECT TOP (10) backup_start_date, backup_finish_date, backup_type, in_retention
FROM sys.dm_database_backups WHERE backup_type='L' AND in_retention=1
ORDER BY backup_finish_date DESC;
